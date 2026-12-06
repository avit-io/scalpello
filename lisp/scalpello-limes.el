;;; scalpello-limes.el --- The watch: every service from its edge, from Prometheus  -*- lexical-binding: t; -*-

;;; Commentary:
;; The watch (core/limes.bot) is written in bottega, all of it: the
;; three signals of RED, the objective, what it means to suffer, the page
;; with the worst first, and also how Prometheus is asked and read.  The
;; queries are plans on the requests of the SDK (a URL, the clock, JSON),
;; every probe and signal asked at once and of the same instant; the
;; values Prometheus writes as decimals are read exactly, in bottega
;; (mestica/decimal.bot).
;;
;; What is left here is configuration: where Prometheus answers, the
;; window, the objective, the probes, the pledges to look after.  A probe
;; is data: a name, the label that tells one service from another, and up
;; to three PromQL queries, each answering an instant vector with that
;; label.
;;
;;   :rate      requests per second
;;   :errors    failed requests per second
;;   :duration  the 95th percentile, in seconds
;;
;; The first probe is Traefik, the ingress of a cluster.  A probe that
;; leaves a query out simply does not measure that signal, and the page
;; says "not measured" instead of pretending.
;;
;; A library: loading it only defines; the key is in scalpello-keys.el.

;;; Code:

(require 'cl-lib)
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

;;;; The edge, as the core reads it

(defun scalpello-limes--edge ()
  "The edge as core/limes.bot wants it: Prometheus, the window, the probes."
  (scalpello-limes-core-edge-of
   scalpello-limes-prometheus scalpello-limes-window
   (mapcar (lambda (p)
             (scalpello-limes-core-probe-of (plist-get p :name) (plist-get p :label)
                                            (or (plist-get p :rate) "")
                                            (or (plist-get p :errors) "")
                                            (or (plist-get p :duration) "")
                                            (or (plist-get p :component) "")))
           scalpello-limes-probes)))

(defun scalpello-limes-read-all (give refuse)
  "Read the edge, and GIVE the readings.
They are a list of (SERVICE PER-MINUTE PER-THOUSAND MILLISECONDS); a
signal that is not measured is nil.  REFUSE gets the reason if
Prometheus cannot be read.  It is the plan of the page, followed here."
  (scalpello-plan-follow (scalpello-limes-core-edge-data (scalpello-limes--edge))
                         (lambda (r g f) (scalpello-plan-call nil r g f))
                         (lambda (d) (funcall give (scalpello-plan-lisp d)))
                         refuse))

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
                        (scalpello-limes--edge)
                        scalpello-limes-max-errors
                        scalpello-limes-max-duration
                        (mapcar (lambda (p) (scalpello-limes-core-pledge-named (car p) (cdr p)))
                                (scalpello-limes--pledges)))
                       nil))

(provide 'scalpello-limes)
;;; scalpello-limes.el ends here
