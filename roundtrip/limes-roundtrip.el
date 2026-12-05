;;; limes-roundtrip.el --- Limes at a real edge: Traefik, Prometheus, two services  -*- lexical-binding: t; -*-

;;; Commentary:
;; One run of Limes against things that exist (roundtrip/limes.sh sets them
;; up): Traefik with two routes, `good' to a server that answers and `bad'
;; to a door where nobody does, traffic to both, and Prometheus scraping
;; Traefik.  Then, step by step:
;;
;;   - the Traefik probe reads both services, in whole numbers
;;   - the page says that one suffers, and puts it first
;;   - RET on it shows the signal beyond its limit
;;   - if Prometheus stops answering, the page says the reading is stale
;;
;; Nothing here is played by a function: the queries are the ones in
;; `scalpello-limes-probes', asked of a real Prometheus.

;;; Code:

(require 'cl-lib)
(require 'scalpello-limes)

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

(defun limes-roundtrip--readings ()
  "What the probes read now, or nil if Prometheus cannot be asked yet."
  (ignore-errors (scalpello-limes-read-all)))

(defun limes-roundtrip--settled (readings)
  "Non-nil once READINGS has both services with their errors measured."
  (and (nth 2 (assoc "good@file" readings))
       (nth 2 (assoc "bad@file" readings))))

(defun limes-roundtrip--caption (seen row)
  (nth 1 (assoc row (plist-get seen :rows))))

(defun limes-roundtrip-run ()
  "Run Limes at the real edge.  Returns the number of failed steps."
  (setq limes-roundtrip--failures 0)
  (let ((scalpello-limes-prometheus limes-roundtrip-prometheus)
        (scalpello-limes-window "1m")
        (scalpello-limes-max-errors 10)
        (scalpello-limes-max-duration 500)
        (tries 0)
        readings)
    (message "1. the Traefik probe reads the edge")
    (while (and (not (limes-roundtrip--settled (setq readings (limes-roundtrip--readings))))
                (< tries limes-roundtrip-patience))
      (setq tries (1+ tries))
      (sleep-for limes-roundtrip-rest))
    (message "        %S" readings)
    (pcase-let ((`(,_ ,rate ,errors ,duration) (assoc "good@file" readings)))
      (limes-roundtrip--check "good has traffic" (and rate (> rate 0)) rate)
      (limes-roundtrip--check "good fails no request" (eql errors 0) errors)
      (limes-roundtrip--check "good has a p95, in milliseconds"
                              (and duration (< duration 500)) duration))
    (pcase-let ((`(,_ ,rate ,errors ,_) (assoc "bad@file" readings)))
      (limes-roundtrip--check "bad has traffic" (and rate (> rate 0)) rate)
      (limes-roundtrip--check "bad fails every request" (eql errors 1000) errors))

    (message "2. the page: one suffers, and comes first")
    (with-current-buffer (let ((inhibit-message t)) (scalpello-limes))
      (let ((seen (scalpello-app-look)))
        (message "%s" (buffer-substring-no-properties (point-min) (point-max)))
        (limes-roundtrip--check "the title counts one suffering"
                                (string-prefix-p "1 suffering, of " (plist-get seen :title))
                                (plist-get seen :title))
        (limes-roundtrip--check "bad is the first row" (equal (plist-get seen :point) "bad@file")
                                (plist-get seen :point))
        (limes-roundtrip--check "bad suffers of its errors"
                                (string-match-p "suffering +errors 100\\.0%, limit 1\\.0%"
                                                (or (limes-roundtrip--caption seen "bad@file") ""))
                                (limes-roundtrip--caption seen "bad@file"))
        (limes-roundtrip--check "good is fine"
                                (string-match-p " fine +errors 0\\.0%"
                                                (or (limes-roundtrip--caption seen "good@file") ""))
                                (limes-roundtrip--caption seen "good@file")))

      (message "3. RET on the one that suffers")
      (let ((seen (let ((inhibit-message t)) (scalpello-app-press "RET" "bad@file"))))
        (limes-roundtrip--check "its errors are beyond the limit"
                                (string-match-p "errors +100\\.0% +limit 1\\.0% +beyond"
                                                (or (limes-roundtrip--caption seen "bad@file/errors") ""))
                                (limes-roundtrip--caption seen "bad@file/errors")))

      (message "4. Prometheus stops answering")
      (let* ((scalpello-limes-prometheus "http://127.0.0.1:9")
             (seen (let ((inhibit-message t)) (scalpello-app-press "g"))))
        (limes-roundtrip--check "the page keeps the reading, and says it is stale"
                                (string-match-p "\\`1 suffering, of .* (stale: Prometheus does not answer"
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
