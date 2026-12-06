;;; init.el --- Scalpello: entry point  -*- lexical-binding: t; -*-

;;; Commentary:
;; Scalpello is Intonaco with an engine: it loads Intonaco's init.el (the
;; look, the search, the languages, tmux, the recipes, the keys on C-z),
;; and then its own modules.
;;
;;   base      Scalpello's state, and bottega on the load-path
;;   harpoon   a few files, immediate jumps (its core in bottega)
;;   sdk       the shell of the SDK: it observes the buffer and runs what
;;             the core decides (sdk/*.bot, compiled by bottega-require)
;;   commands  the commands written on the SDK (core/commands.bot)
;;   app       the shell of the applications: a buffer, keys, requests
;;   tavole    the applications, on C-z SPC: the issues, the mail, the
;;             watch, the stacks, the notes, banco (tavole/), and one's own
;;   mcp       the applications, offered to an agent
;;   keys      the keys Scalpello adds to Intonaco's map; it goes last
;;
;; The rules between modules are in doc/architettura.scrbl.

;;; Code:

(defconst scalpello-dir
  (file-name-directory (file-truename (or load-file-name buffer-file-name)))
  "Directory of the configuration (the repository, or its Nix store path).")

(defvar scalpello-intonaco-dir)         ; early-init.el's

;; Intonaco first: everything it does stays.
(load (expand-file-name "init.el" scalpello-intonaco-dir) nil t)

(add-to-list 'load-path (expand-file-name "lisp" scalpello-dir))

(require 'scalpello-base)
(require 'scalpello-harpoon)
(require 'scalpello-commands)   ; the commands written on the SDK, in bottega
(require 'scalpello-mcp)        ; the applications, offered to an agent
(require 'scalpello-keys)
;; The tavole: applications that are modules of bottega, each checked as it hangs, on C-z SPC.
(scalpello-tavole-hang)

;;; init.el ends here
