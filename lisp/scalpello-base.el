;;; scalpello-base.el --- Basic settings and packages  -*- lexical-binding: t; -*-

;;; Commentary:
;; The base depends on no external package.  It decides where packages
;; come from and sets the editing habits: the same ones Primeagen keeps
;; in his set.lua (scrolloff 8, relative numbers, no swap files around).
;;
;; For beginners -- what reading this file teaches:
;;
;; - A "buffer-local" variable can have a different value in each buffer.
;;   `setq-default' sets its default value; `setq' in a buffer would
;;   change that buffer only.  `indent-tabs-mode' is one of these.
;; - A "minor mode" is an ability that is turned on and off:
;;   (savehist-mode 1).  It is called like a function, with 1 or -1.
;; - A "hook" is a list of functions Emacs calls at a given moment.
;;   `add-hook' adds one: here, at the end of startup.
;; - The backquote ` builds a list as the quote does, but a comma inside
;;   (,expression) inserts a computed value.  The lists of directories
;;   below need it.

;;; Code:

(require 'package)

;; Defined in early-init.el.  `defvar' does not overwrite it if it is
;; already there: this is only a safety net for loading this file alone.
(defvar scalpello-state-dir
  (file-name-as-directory
   (expand-file-name "scalpello" (or (getenv "XDG_STATE_HOME") "~/.local/state")))
  "Where Scalpello writes its state (see early-init.el).")

(defun scalpello-state (name)
  "Path of NAME inside `scalpello-state-dir'."
  (expand-file-name name scalpello-state-dir))

;;;; Packages: Nix if it already put them on `load-path', else package.el

;; `locate-library' looks for a module without loading it.  If vertico is
;; already there, the flake put the packages in place.
(defconst scalpello-packages-from-nix
  (and (locate-library "vertico") t)
  "Non-nil if the packages come ready-made (Nix flake).
In that case package.el downloads nothing.")

(setq package-user-dir (scalpello-state "elpa"))

(unless scalpello-packages-from-nix
  (setq package-archives
        '(("gnu"    . "https://elpa.gnu.org/packages/")
          ("nongnu" . "https://elpa.nongnu.org/nongnu/")
          ("melpa"  . "https://melpa.org/packages/")))
  (package-initialize))

;; use-package is a macro: it writes for us the repetitive code needed to
;; install, load and configure a package.  M-x pp-macroexpand-last-sexp
;; after a (use-package ...) form shows what it becomes.
(require 'use-package)
;; No `use-package-expand-minimally': if a package is missing, Emacs must
;; start all the same and say what is missing.
(setq use-package-always-ensure (not scalpello-packages-from-nix))

;;;; bottega: the modules in sdk/, mestica/, affresco/ and core/

;; Those modules are written in bottega.  A file like
;; lisp/scalpello-harpoon-core.el is one line, `bottega-require': it
;; checks the module with bottega's kernel and makes its defines Emacs
;; Lisp functions.  Compiled (the Nix package compiles them) the file
;; loads without bottega; bottega is there all the same, beside lisp/,
;; for editing a module.  In a clone it is a clone of bottega beside this
;; one, or package.el fetches it from git.
(defvar scalpello-dir)                  ; init.el's

(defconst scalpello-bottega-lisp
  (seq-find #'file-directory-p
            (list (expand-file-name "bottega/lisp" scalpello-dir)
                  (expand-file-name "../bottega/lisp" scalpello-dir)))
  "Where bottega's Emacs Lisp is, beside the configuration; nil if not.")

(cond (scalpello-bottega-lisp (add-to-list 'load-path scalpello-bottega-lisp))
      ((or scalpello-packages-from-nix (locate-library "bottega")))
      (t (package-vc-install '(bottega :url "https://github.com/avit-io/bottega"
                                       :branch "toelisp" :lisp-dir "lisp"))))

;; What bottega-require makes of a module not compiled is kept with the
;; state, as the rest: it is checked once.
(defvar bottega-cache-directory (scalpello-state "bottega/"))

;;;; Memory after startup

;; `lambda' makes a function with no name, as in Racket.
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 32 1024 1024)
                  gc-cons-percentage 0.1)))

;;;; State kept out of the configuration

(setq custom-file (scalpello-state "custom.el")
      backup-directory-alist `(("." . ,(scalpello-state "backup/")))
      auto-save-list-file-prefix (scalpello-state "auto-save/session-")
      auto-save-file-name-transforms `((".*" ,(scalpello-state "auto-save/") t))
      savehist-file (scalpello-state "history")
      recentf-save-file (scalpello-state "recent")
      save-place-file (scalpello-state "places")
      project-list-file (scalpello-state "projects")
      transient-history-file (scalpello-state "transient-history.el")
      treesit-extra-load-path (list (scalpello-state "tree-sitter")))
(make-directory (scalpello-state "auto-save/") t)
(when (file-exists-p custom-file)
  (load custom-file nil t))

;;;; Habits

(setq-default indent-tabs-mode nil      ; spaces, not tabs
              tab-width 4
              fill-column 80)

(setq create-lockfiles nil              ; no .#file next to the sources
      make-backup-files t
      backup-by-copying t
      version-control t
      delete-old-versions t
      require-final-newline t
      sentence-end-double-space nil
      ring-bell-function #'ignore       ; #' names a function
      use-short-answers t               ; y/n instead of yes/no
      confirm-kill-processes nil
      scroll-margin 8                   ; scrolloff=8
      scroll-conservatively 101
      scroll-preserve-screen-position t
      display-line-numbers-type 'relative
      auto-revert-verbose nil
      global-auto-revert-non-file-buffers t)

(prefer-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)

(savehist-mode 1)            ; remembers the minibuffer history
(recentf-mode 1)             ; remembers recently opened files
(save-place-mode 1)          ; reopens a file where you left it
(global-auto-revert-mode 1)  ; reloads files changed outside Emacs
(delete-selection-mode 1)    ; typing over a selection replaces it
(electric-pair-mode 1)       ; closes parentheses and quotes by itself
(show-paren-mode 1)          ; lights up the matching parenthesis

(provide 'scalpello-base)
;;; scalpello-base.el ends here
