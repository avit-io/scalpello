;;; early-init.el --- Before the first frame  -*- lexical-binding: t; -*-

;;; Commentary:
;; Scalpello starts from Intonaco (github.com/avit-io/intonaco), and so
;; does this file: it finds Intonaco, keeps the state where Scalpello has
;; always kept it, and reads Intonaco's early-init.el, which does the rest
;; (memory during startup, a bare interface from the first frame on).
;;
;; Intonaco is beside this configuration: in the Nix package, in
;; intonaco/; in a clone, a clone of Intonaco beside this one.

;;; Code:

(defconst scalpello-intonaco-dir
  (let ((here (file-name-directory (file-truename (or load-file-name buffer-file-name)))))
    (seq-find (lambda (d) (file-exists-p (expand-file-name "early-init.el" d)))
              (list (expand-file-name "intonaco/" here) (expand-file-name "../intonaco/" here))))
  "Where Intonaco's configuration is.")

(unless scalpello-intonaco-dir
  (error "Scalpello: Intonaco is not here; clone github.com/avit-io/intonaco beside this repository"))

;; Scalpello's state stays where it was: $XDG_STATE_HOME/scalpello.
(defvar intonaco-state-dir
  (file-name-as-directory
   (expand-file-name "scalpello" (or (getenv "XDG_STATE_HOME") "~/.local/state"))))

(load (expand-file-name "early-init.el" scalpello-intonaco-dir) nil t)

;;; early-init.el ends here
