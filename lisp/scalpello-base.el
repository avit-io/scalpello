;;; scalpello-base.el --- What Scalpello adds under its engine  -*- lexical-binding: t; -*-

;;; Commentary:
;; Scalpello starts from Intonaco (github.com/avit-io/intonaco): the look,
;; the search, the languages, tmux, the recipes, the keys on C-z.  Its
;; init.el loads Intonaco's first; this module is what Scalpello needs
;; before its own: its state, and bottega.
;;
;; The modules in sdk/, mestica/, affresco/, core/ and tavole/ are written
;; in bottega.  A file like lisp/scalpello-harpoon-core.el is one line,
;; `bottega-require': it checks the module with bottega's kernel and makes
;; its defines Emacs Lisp functions.  Compiled (the Nix package compiles
;; them) the file loads without bottega; bottega is there all the same,
;; beside lisp/, for editing a module.  In a clone it is a clone of bottega
;; beside this one, or package.el fetches it from git.

;;; Code:

(require 'intonaco-base)

;; Scalpello's state is Intonaco's: early-init.el chose the directory.
(defvaralias 'scalpello-state-dir 'intonaco-state-dir)

(defun scalpello-state (name)
  "Path of NAME inside the state directory (`intonaco-state-dir')."
  (intonaco-state name))

;;;; bottega

(defvar scalpello-dir)                  ; init.el's

(defconst scalpello-bottega-lisp
  (seq-find #'file-directory-p
            (list (expand-file-name "bottega/lisp" scalpello-dir)
                  (expand-file-name "../bottega/lisp" scalpello-dir)))
  "Where bottega's Emacs Lisp is, beside the configuration; nil if not.")

(cond (scalpello-bottega-lisp (add-to-list 'load-path scalpello-bottega-lisp))
      ((or intonaco-packages-from-nix (locate-library "bottega")))
      (t (package-vc-install '(bottega :url "https://github.com/avit-io/bottega" :lisp-dir "lisp"))))

;; What bottega-require makes of a module not compiled is kept with the
;; state, as the rest: it is checked once.
(defvar bottega-cache-directory (scalpello-state "bottega/"))

;; bottega's autoloads may not be loaded: these two lines are what they
;; would say.  A .bot file opens in `bottega-mode', which checks the module
;; at every pause and shows errors and TODO goals where they are.
(autoload 'bottega-mode "bottega" "A module of bottega." t)
(add-to-list 'auto-mode-alist '("\\.bot\\'" . bottega-mode))

(provide 'scalpello-base)
;;; scalpello-base.el ends here
