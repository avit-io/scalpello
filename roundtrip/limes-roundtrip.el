;;; limes-roundtrip.el --- Limes at a real edge: Traefik, Prometheus, two services  -*- lexical-binding: t; -*-

;;; Commentary:
;; One run of Limes against things that exist (roundtrip/limes.sh sets them
;; up): Traefik with two routes, `good' to a server that answers and `bad'
;; to a door where nobody does, traffic to both, and Prometheus scraping
;; Traefik.  Then, step by step:
;;
;;   - the Traefik probe reads both services, in whole numbers
;;   - the page says which pledge is at risk, that one service suffers, and puts it first
;;   - RET on it shows the signal beyond its limit
;;   - if Prometheus stops answering, the page says the reading is stale
;;
;; Nothing here is played by a function: the queries are the ones in
;; the probes of the tavola (tavole/limes), asked of a real Prometheus.

;;; Code:

(require 'cl-lib)
(require 'scalpello-tavole)
(require 'scalpello-limes-core)
(declare-function scalpello-tavola--limes-traefik nil)          ; defined when the tavola hangs
(declare-function scalpello-tavola--limes-probes-of nil (probes))

(defvar limes-roundtrip-prometheus "http://127.0.0.1:19090"
  "Where the Prometheus of the run answers (a port-forward).")

(defvar limes-roundtrip-patience 60 "How many times to look before giving up on a wait.")
(defvar limes-roundtrip-rest 2 "Seconds between two looks.")

(defvar limes-roundtrip--failures 0)

(defun limes-roundtrip--check (what ok &optional found)
  (if ok
      (message "  ok    %s" what)
    (setq limes-roundtrip--failures (1+ limes-roundtrip--failures))
    (message "  FAIL  %s%s" what (if found (format "  — found: %S" found) ""))))

(defun limes-roundtrip--listen-until (done)
  "Let Emacs hear its connections until DONE answers non-nil, or fifteen seconds pass."
  (let ((deadline (time-add (current-time) 15)))
    (while (and (not (funcall done)) (time-less-p (current-time) deadline))
      (accept-process-output nil 0.1))
    (funcall done)))

(defvar limes-roundtrip--probes nil "The probes of the run, as the setting writes them.")

(defun limes-roundtrip--readings ()
  "What the probes read now, or nil if Prometheus cannot be asked yet.
Limes does not wait for Prometheus; here we do.  It is the plan of the
page, followed here: the same edge the tavola is given."
  (let ((answer 'none)
        (edge (scalpello-limes-core-edge-of
               limes-roundtrip-prometheus "1m"
               (scalpello-tavola--limes-probes-of (scalpello-plan-datum limes-roundtrip--probes)))))
    (scalpello-plan-follow (scalpello-limes-core-edge-data edge)
                           (lambda (r g f) (scalpello-plan-call nil r g f))
                           (lambda (d) (setq answer (scalpello-plan-lisp d)))
                           (lambda (why) (setq answer why)))
    (limes-roundtrip--listen-until (lambda () (not (eq answer 'none))))
    (and (listp answer) answer)))

(defun limes-roundtrip--settled-page ()
  "What is seen in the page, once it no longer says that it is reading."
  (limes-roundtrip--listen-until
   (lambda () (not (equal (plist-get (scalpello-app-look) :title) "Limes: reading..."))))
  (scalpello-app-look))

(defun limes-roundtrip--settled (readings)
  "Non-nil once READINGS has both services with their errors measured."
  (and (nth 2 (assoc "good" readings))
       (nth 2 (assoc "bad" readings))))

(defun limes-roundtrip--caption (seen row)
  (nth 1 (assoc row (plist-get seen :rows))))

(defun limes-roundtrip-run ()
  "Run Limes at the real edge.  Returns the number of failed steps."
  (setq limes-roundtrip--failures 0)
  (scalpello-tavole-hang)
  (setq limes-roundtrip--probes
        ;; Traefik calls them good@file and bad@file; the stacks would call them good and bad
        (mapcar (lambda (probe) (append probe '(":component" "\\`\\(.*\\)@file\\'")))
                (scalpello-plan-lisp (scalpello-tavola--limes-traefik))))
  (let ((scalpello-tavole-settings
         `(("limes" ("prometheus" . ,limes-roundtrip-prometheus) ("window" . "1m")
            ("max-errors" . 10) ("max-duration" . 500) ("probes" . ,limes-roundtrip--probes)
            ("pledges" . (("serve" "good" "bad") ("answer" "good") ("archive" "vault"))))))
        (tries 0)
        readings)
    (message "1. the Traefik probe reads the edge")
    (while (and (not (limes-roundtrip--settled (setq readings (limes-roundtrip--readings))))
                (< tries limes-roundtrip-patience))
      (setq tries (1+ tries))
      (sleep-for limes-roundtrip-rest))
    (message "        %S" readings)
    (pcase-let ((`(,_ ,rate ,errors ,duration) (assoc "good" readings)))
      (limes-roundtrip--check "good has traffic" (and rate (> rate 0)) rate)
      (limes-roundtrip--check "good fails no request" (eql errors 0) errors)
      (limes-roundtrip--check "good has a p95, in milliseconds"
                              (and duration (< duration 500)) duration))
    (pcase-let ((`(,_ ,rate ,errors ,_) (assoc "bad" readings)))
      (limes-roundtrip--check "bad has traffic" (and rate (> rate 0)) rate)
      (limes-roundtrip--check "bad fails every request" (eql errors 1000) errors))

    (message "2. the page: one suffers, and comes first")
    (with-current-buffer (let ((inhibit-message t)) (scalpello-tavola-open "limes"))
      (let ((seen (limes-roundtrip--settled-page)))
        (message "%s" (buffer-substring-no-properties (point-min) (point-max)))
        (limes-roundtrip--check "the title counts what is at stake, then who suffers"
                                (string-prefix-p "1 pledge at risk, 1 pledge unvouched, 1 suffering, of "
                                                 (plist-get seen :title))
                                (plist-get seen :title))
        (limes-roundtrip--check "the pledge that needs bad is at risk; the others are told apart"
                                (equal (seq-take (cdr (split-string (buffer-string) "\n")) 3)
                                       '("«serve» is at risk: bad suffering"
                                         "«archive» cannot be vouched for: vault is not at the edge"
                                         "«answer» holds"))
                                (seq-take (cdr (split-string (buffer-string) "\n")) 3))
        (limes-roundtrip--check "bad is the first row" (equal (plist-get seen :point) "bad")
                                (plist-get seen :point))
        (limes-roundtrip--check "bad suffers of its errors"
                                (string-match-p "suffering +errors 100\\.0%, limit 1\\.0%"
                                                (or (limes-roundtrip--caption seen "bad") ""))
                                (limes-roundtrip--caption seen "bad"))
        (limes-roundtrip--check "good is fine"
                                (string-match-p " fine +errors 0\\.0%"
                                                (or (limes-roundtrip--caption seen "good") ""))
                                (limes-roundtrip--caption seen "good")))

      (message "3. RET on the one that suffers")
      (let ((seen (let ((inhibit-message t)) (scalpello-app-press "RET" "bad"))))
        (limes-roundtrip--check "its errors are beyond the limit"
                                (string-match-p "errors +100\\.0% +limit 1\\.0% +beyond"
                                                (or (limes-roundtrip--caption seen "bad/errors") ""))
                                (limes-roundtrip--caption seen "bad/errors")))

      (message "4. Prometheus stops answering")
      ;; the page knows its Prometheus from when it opened: it is Prometheus that goes away
      (call-process "kubectl" nil nil nil "--context" "kind-limes" "-n" "limes"
                    "scale" "deployment/prometheus" "--replicas=0")
      (let ((seen (let ((tries 0))
                    (while (and (< tries 20)
                                (not (string-match-p "stale" (plist-get (scalpello-app-look) :title))))
                      (let ((inhibit-message t)) (scalpello-app-press "g"))
                      (limes-roundtrip--listen-until
                       (lambda () (string-match-p "stale" (plist-get (scalpello-app-look) :title))))
                      (setq tries (1+ tries)))
                    (scalpello-app-look))))
        (limes-roundtrip--check "the page keeps the reading, and says it is stale"
                                (string-match-p " 1 suffering, of .* (stale: Prometheus does not answer"
                                                (plist-get seen :title))
                                (plist-get seen :title)))))
  (message "%s" (if (zerop limes-roundtrip--failures)
                    "Limes holds."
                  (format "%d steps failed." limes-roundtrip--failures)))
  limes-roundtrip--failures)

(defun limes-roundtrip-run-and-exit ()
  "Run Limes at the real edge, and exit with its outcome."
  (kill-emacs (if (zerop (limes-roundtrip-run)) 0 1)))

(provide 'limes-roundtrip)
;;; limes-roundtrip.el ends here
