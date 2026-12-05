;;; scalpello-limes.el --- The watch: every service from its edge, from Prometheus  -*- lexical-binding: t; -*-

;;; Commentary:
;; The application is in core/limes.rkt, in bottega: the three
;; signals of RED (rate, errors, duration), the objective, what it means
;; to suffer, the page with the worst first.  Here is what touches the
;; world: the one service the application calls, "limes/read", which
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
;; mesh, a blackbox prober) is another entry in `scalpello-limes-probes';
;; a probe that leaves a query out simply does not measure that signal,
;; and the page says "not measured" instead of pretending.
;;
;; The shell turns Prometheus's fractions into the whole numbers the core
;; reasons with: requests per minute, errors out of a thousand,
;; milliseconds.  Nothing else is decided here.
;;
;; For beginners -- what reading this file teaches:
;;
;; - `url-retrieve' fetches a URL without waiting: it returns at once,
;;   and calls the function it was given when the answer is there, in a
;;   buffer that holds it, headers included; the body starts after the
;;   first empty line.  Emacs already speaks HTTP: no curl needed.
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
(require 'scalpello-limes-core)

(defgroup scalpello-limes nil
  "Every service from its edge: rate, errors, duration."
  :group 'tools
  :prefix "scalpello-limes-")

(defcustom scalpello-limes-prometheus "http://localhost:9090"
  "Where Prometheus answers."
  :type 'string)

(defcustom scalpello-limes-window "5m"
  "The span of time each signal is computed over; replaces %w in the queries."
  :type 'string)

(defcustom scalpello-limes-max-errors 10
  "The objective: at most this many failed requests out of a thousand."
  :type 'natnum)

(defcustom scalpello-limes-max-duration 500
  "The objective: a 95th percentile of at most this many milliseconds."
  :type 'natnum)

(defcustom scalpello-limes-pledges nil
  "The pledges to look after from the edge: a list of (NAME REQUIRED...).
Each says what is undertaken and the services without which it is not
delivered, as the charter of the stacks writes them (stacks.eld).  When
nil, the pledges are read from `scalpello-limes-charter', if set."
  :type '(repeat (repeat string)))

(defcustom scalpello-limes-charter nil
  "The stacks.eld whose pledges Limes looks after, or nil.
It is the charter of the repository that declares the stacks: what is
looked at there from the clusters is looked at here from the edge."
  :type '(choice file (const nil)))

(defcustom scalpello-limes-probes
  '((:name "traefik"
     :label "service"
     :rate "sum by (service) (rate(traefik_service_requests_total[%w]))"
     :errors "sum by (service) (rate(traefik_service_requests_total{code=~\"5..\"}[%w]))"
     :duration "histogram_quantile(0.95, sum by (service, le) (rate(traefik_service_request_duration_seconds_bucket[%w])))"))
  "The probes: who guards the edge, and how to ask Prometheus about it.
Each entry is a plist (:name NAME :label LABEL :rate Q :errors Q
:duration Q :component REGEXP).  Each query answers an instant vector
with LABEL; %w becomes `scalpello-limes-window'.  A query left out is a
signal the probe does not measure.  REGEXP, if given, has one group: it
takes from the value of LABEL the name the stacks know the component by
\(from \"shop-checkout-80@kubernetes\", say, \"checkout\")."
  :type '(repeat plist))

(defvar scalpello-limes-query-function #'scalpello-limes--query
  "Function (QUERY TIME CALLBACK) that asks an instant query, evaluated at TIME.
TIME is in seconds since the epoch.  It does not wait: CALLBACK gets
\(t . RESULT-VECTOR) when the answer is there, or (nil . REASON).
Tests replace it.")

;;;; Asking Prometheus

(defun scalpello-limes--parse (text)
  "The result vector in TEXT, the JSON answer to an instant query."
  (let ((answer (json-parse-string text :object-type 'hash-table :array-type 'array)))
    (unless (equal (gethash "status" answer) "success")
      (error "Prometheus: %s" (or (gethash "error" answer) "the query failed")))
    (gethash "result" (gethash "data" answer))))

(defun scalpello-limes--query (query time callback)
  "Ask Prometheus the instant QUERY, evaluated at TIME; CALLBACK gets the outcome.
Emacs fetches it (`url-retrieve') and goes on: CALLBACK is called when
the answer has arrived, or when it is clear that none will."
  (let* ((where scalpello-limes-prometheus)
         (silence (cons nil (format "Prometheus does not answer at %s" where)))
         (url (format "%s/api/v1/query?query=%s&time=%.3f"
                      (string-remove-suffix "/" where) (url-hexify-string query) time)))
    (condition-case nil
        (url-retrieve
         url
         (lambda (_status)
           (let* ((buffer (current-buffer))
                  (outcome
                   (condition-case err
                       (progn
                         (goto-char (point-min))
                         ;; whatever the status, what Prometheus wrote says it best
                         (if (re-search-forward "\n\r?\n" nil t)
                             (cons t (scalpello-limes--parse
                                      (decode-coding-string
                                       (buffer-substring-no-properties (point) (point-max))
                                       'utf-8)))
                           silence))
                     (json-parse-error silence)
                     (error (cons nil (error-message-string err))))))
             (kill-buffer buffer)
             (funcall callback outcome)))
         nil t t)
      (error (funcall callback silence)))))

(defun scalpello-limes--component (probe name)
  "NAME as the stacks know it, by the :component regexp of PROBE if it has one."
  (let ((regexp (plist-get probe :component)))
    (if (and name regexp (string-match regexp name))
        (match-string 1 name)
      name)))

(defun scalpello-limes--series (probe result)
  "What RESULT, answering a query of PROBE, measures: alist SERVICE → number.
NaN and infinities are left out."
  (let ((label (plist-get probe :label)))
    (cl-loop for sample across result
             for service = (scalpello-limes--component
                            probe (gethash label (gethash "metric" sample)))
             for written = (aref (gethash "value" sample) 1)
             ;; Prometheus writes "NaN" and "+Inf" too, and those are not measures
             when (and service (string-match-p "\\`[-+]?[0-9.]" written))
             collect (cons service (string-to-number written)))))

;;;; From fractions to whole numbers

(defun scalpello-limes--readings (probe rates errors durations)
  "The readings of PROBE: a list of (SERVICE PER-MINUTE PER-THOUSAND MILLISECONDS).
RATES, ERRORS and DURATIONS are what it measured, each an alist SERVICE
→ number.  A signal that was not measured is nil."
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
   (delete-dups (mapcar #'car (append rates errors durations)))))

(defun scalpello-limes--assemble (answers)
  "The readings of every probe, in order of service name.
ANSWERS is an alist ((PROBE . SIGNAL) . RESULT-VECTOR): what was asked,
and what Prometheus answered."
  ;; ponytail: a service two probes see is read from the first; say whose, when it matters.
  (let ((series (lambda (probe signal)
                  (when-let ((answer (cl-assoc (cons probe signal) answers :test #'equal)))
                    (scalpello-limes--series probe (cdr answer))))))
    (sort (cl-remove-duplicates
           (mapcan (lambda (probe)
                     (scalpello-limes--readings probe
                                                (funcall series probe :rate)
                                                (funcall series probe :errors)
                                                (funcall series probe :duration)))
                   scalpello-limes-probes)
           :key #'car :test #'equal :from-end t)
          (lambda (a b) (string< (car a) (car b))))))

(defun scalpello-limes-read-all (give refuse)
  "Ask every probe its signals, and GIVE the readings when all have answered.
Every query is asked at once, of the same instant, and none is waited
for.  One reading is one instant: errors and requests asked a moment
apart do not add up, and a service can then seem to fail more requests
than it received.  If a query fails, REFUSE is called with the reason."
  (let* ((instant (float-time))
         (asks (cl-loop for probe in scalpello-limes-probes
                        append (cl-loop for signal in '(:rate :errors :duration)
                                        when (plist-get probe signal)
                                        collect (cons probe signal))))
         (awaited (length asks))
         answers failure)
    (if (null asks)
        (funcall give nil)
      (dolist (ask asks)
        (funcall scalpello-limes-query-function
                 (string-replace "%w" scalpello-limes-window (plist-get (car ask) (cdr ask)))
                 instant
                 (lambda (outcome)
                   (if (car outcome)
                       (push (cons ask (cdr outcome)) answers)
                     (setq failure (or failure (cdr outcome))))
                   (setq awaited (1- awaited))
                   (when (zerop awaited)
                     (if failure
                         (funcall refuse failure)
                       (condition-case err
                           (funcall give (scalpello-limes--assemble answers))
                         (error (funcall refuse (error-message-string err))))))))))))

(defun scalpello-limes--pledges ()
  "The pledges to look after: those set by hand, or those of the charter."
  (or scalpello-limes-pledges
      (and scalpello-limes-charter
           (with-temp-buffer
             (insert-file-contents scalpello-limes-charter)
             ;; every pledge of every stack: (:stacks ((STACK (NAME REQUIRED...)...)...))
             (mapcan (lambda (stack) (copy-sequence (cdr stack)))
                     (plist-get (read (current-buffer)) :stacks))))))

;;;###autoload
(defun scalpello-limes ()
  "Open the watch: is everything well, and if not, where does it hurt."
  (interactive)
  (scalpello-app-start "*limes*"
                       (scalpello-limes-core-limes
                        scalpello-limes-max-errors
                        scalpello-limes-max-duration
                        (mapcar (lambda (p) (scalpello-limes-core-pledge-named (car p) (cdr p)))
                                (scalpello-limes--pledges)))
                       `(("limes/read" . ,(lambda (_arguments give refuse)
                                            (scalpello-limes-read-all give refuse))))))

(provide 'scalpello-limes)
;;; scalpello-limes.el ends here
