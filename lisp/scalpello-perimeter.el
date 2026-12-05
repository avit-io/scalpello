;;; scalpello-perimeter.el --- The watch: every service from its edge, from Prometheus  -*- lexical-binding: t; -*-

;;; Commentary:
;; The application is in core/perimeter.rkt, in bottega: the three
;; signals of RED (rate, errors, duration), the objective, what it means
;; to suffer, the page with the worst first.  Here is what touches the
;; world: the one service the application calls, "perimeter/read", which
;; asks Prometheus.
;;
;; Behind the service stand the probes.  A probe is data: a name, the
;; label that tells one service from another, and up to three PromQL
;; queries, each answering an instant vector with that label.
;;
;;   :rate      requests per second
;;   :errors    failed requests per second
;;   :duration  the 95th percentile, in seconds
;;
;; The first probe is Traefik, the ingress of a cluster: what it sees is
;; what the users see.  Another guard at the edge (another ingress, a
;; mesh, a blackbox prober) is another entry in `scalpello-perimeter-probes';
;; a probe that leaves a query out simply does not measure that signal,
;; and the page says "not measured" instead of pretending.
;;
;; The shell turns Prometheus's fractions into the whole numbers the core
;; reasons with: requests per minute, errors out of a thousand,
;; milliseconds.  Nothing else is decided here.
;;
;; For beginners -- what reading this file teaches:
;;
;; - `url-retrieve-synchronously' fetches a URL and returns a buffer with
;;   the answer, headers included; the body starts after the first empty
;;   line.  Emacs already speaks HTTP: no curl needed.
;; - `condition-case' with `error' catches whatever went wrong and lets
;;   us answer with the reason instead of leaving the page half-drawn.
;; - Prometheus writes every value as a string, and for a percentile
;;   with no traffic the string is "NaN": it is recognized as text,
;;   before it can pass for a number.
;;
;; A library: loading it only defines; the key is in scalpello-keys.el.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'url)
(require 'url-util)
(require 'scalpello-app)
(require 'scalpello-perimeter-core)

(defgroup scalpello-perimeter nil
  "Every service from its edge: rate, errors, duration."
  :group 'tools
  :prefix "scalpello-perimeter-")

(defcustom scalpello-perimeter-prometheus "http://localhost:9090"
  "Where Prometheus answers."
  :type 'string)

(defcustom scalpello-perimeter-window "5m"
  "The span of time each signal is computed over; replaces %w in the queries."
  :type 'string)

(defcustom scalpello-perimeter-max-errors 10
  "The objective: at most this many failed requests out of a thousand."
  :type 'natnum)

(defcustom scalpello-perimeter-max-duration 500
  "The objective: a 95th percentile of at most this many milliseconds."
  :type 'natnum)

(defcustom scalpello-perimeter-probes
  '((:name "traefik"
     :label "service"
     :rate "sum by (service) (rate(traefik_service_requests_total[%w]))"
     :errors "sum by (service) (rate(traefik_service_requests_total{code=~\"5..\"}[%w]))"
     :duration "histogram_quantile(0.95, sum by (service, le) (rate(traefik_service_request_duration_seconds_bucket[%w])))"))
  "The probes: who guards the edge, and how to ask Prometheus about it.
Each entry is a plist (:name NAME :label LABEL :rate Q :errors Q
:duration Q).  Each query answers an instant vector with LABEL; %w
becomes `scalpello-perimeter-window'.  A query left out is a signal the
probe does not measure."
  :type '(repeat plist))

(defvar scalpello-perimeter-query-function #'scalpello-perimeter--query
  "Function (QUERY) → the result vector of an instant query.
Tests replace it.")

;;;; Asking Prometheus

(defun scalpello-perimeter--parse (text)
  "The result vector in TEXT, the JSON answer to an instant query."
  (let ((answer (json-parse-string text :object-type 'hash-table :array-type 'array)))
    (unless (equal (gethash "status" answer) "success")
      (error "Prometheus: %s" (or (gethash "error" answer) "the query failed")))
    (gethash "result" (gethash "data" answer))))

(defun scalpello-perimeter--query (query)
  "Ask Prometheus the instant QUERY; return its result vector."
  (let* ((url (format "%s/api/v1/query?query=%s"
                      (string-remove-suffix "/" scalpello-perimeter-prometheus)
                      (url-hexify-string query)))
         (buffer (or (ignore-errors (url-retrieve-synchronously url t t 10))
                     (error "Prometheus does not answer at %s" scalpello-perimeter-prometheus))))
    (unwind-protect
        (with-current-buffer buffer
          (goto-char (point-min))
          (unless (re-search-forward "\n\r?\n" nil t)
            (error "Prometheus does not answer at %s" scalpello-perimeter-prometheus))
          (scalpello-perimeter--parse
           (decode-coding-string (buffer-substring-no-properties (point) (point-max)) 'utf-8)))
      (kill-buffer buffer))))

(defun scalpello-perimeter--series (probe signal)
  "What PROBE measures for SIGNAL: alist SERVICE → number, or nil if it does not.
NaN and infinities are left out."
  (when-let ((template (plist-get probe signal)))
    (let ((query (string-replace "%w" scalpello-perimeter-window template))
          (label (plist-get probe :label)))
      (cl-loop for sample across (funcall scalpello-perimeter-query-function query)
               for service = (gethash label (gethash "metric" sample))
               for written = (aref (gethash "value" sample) 1)
               ;; Prometheus writes "NaN" and "+Inf" too, and those are not measures
               when (and service (string-match-p "\\`[-+]?[0-9.]" written))
               collect (cons service (string-to-number written))))))

;;;; From fractions to whole numbers

(defun scalpello-perimeter--readings (probe)
  "The readings of PROBE: a list of (SERVICE PER-MINUTE PER-THOUSAND MILLISECONDS).
A signal that was not measured is nil."
  (let ((rates (scalpello-perimeter--series probe :rate))
        (errors (scalpello-perimeter--series probe :errors))
        (durations (scalpello-perimeter--series probe :duration)))
    (mapcar
     (lambda (service)
       (let ((rate (cdr (assoc service rates)))
             (failed (cdr (assoc service errors)))
             (seconds (cdr (assoc service durations))))
         (list service
               ;; rounded up: one request an hour is not silence
               (and rate (ceiling (* 60 rate)))
               ;; no failed series among requests that do arrive means none failed
               (and (plist-get probe :errors) rate (> rate 0)
                    (round (/ (* 1000.0 (or failed 0)) rate)))
               (and seconds (round (* 1000 seconds))))))
     (delete-dups (mapcar #'car (append rates errors durations))))))

(defun scalpello-perimeter-read-all ()
  "The readings of every probe, in order of service name."
  ;; ponytail: a service two probes see is read from the first; say whose, when it matters.
  (sort (cl-remove-duplicates
         (mapcan #'scalpello-perimeter--readings scalpello-perimeter-probes)
         :key #'car :test #'equal :from-end t)
        (lambda (a b) (string< (car a) (car b)))))

(defun scalpello-perimeter--read (_arguments reply)
  "The service \"perimeter/read\": give REPLY the readings.
If they cannot be read, give it the reason instead, as a string."
  ;; ponytail: it waits for Prometheus; `url-retrieve' when the wait is felt.
  (funcall reply
           (condition-case err
               (scalpello-perimeter-read-all)
             (error (error-message-string err)))))

;;;###autoload
(defun scalpello-perimeter ()
  "Open the watch: is everything well, and if not, where does it hurt."
  (interactive)
  (scalpello-app-start "*perimeter*"
                       (scalpello-perimeter-core-perimeter scalpello-perimeter-max-errors
                                                           scalpello-perimeter-max-duration)
                       '(("perimeter/read" . scalpello-perimeter--read))))

(provide 'scalpello-perimeter)
;;; scalpello-perimeter.el ends here
