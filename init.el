;;; init.el --- Scalpello: entry point  -*- lexical-binding: t; -*-

;;; Commentary:
;; The init holds no configuration: it lists the modules in the order
;; they must be loaded, and turns on the modes of the house libraries.
;;
;;   configuration (they change Emacs when loaded)
;;     base      basic settings and package management
;;     look      the Ocra theme, mode line, line numbers
;;     search    completion and search in the project
;;     code      LSP, tree-sitter, git, languages
;;     keys      the only place with global keys; it goes last
;;
;;   house libraries (they only define; their tests are in test/)
;;     ocra      the colours of Ocra as a theme
;;     harpoon   a few files, immediate jumps
;;     tmux      a bridge to tmux
;;     bench     recipes and notebooks per project
;;     sdk       the shell of the SDK: it observes the buffer and runs what
;;               the core decides (sdk/*.bot, compiled by bottega-require)
;;     commands  the commands written on the SDK (core/commands.bot)
;;     app       the shell of the applications: a buffer, keys, requests
;;     jira      the issues: the first application (core/jira.bot)
;;     stacks    what runs on the clusters: read, and change what git declares
;;     limes     the watch: every service from its edge, from Prometheus
;;     tavole    applications that are modules of bottega, on C-z SPC
;;
;; The rules between modules are in doc/architettura.scrbl.
;;
;; For beginners: `require' loads a module unless it is already loaded.
;; Emacs looks for it in the directories of `load-path', in a file of the
;; same name; the module, at its end, says `(provide 'name)' so that it
;; can be found.  To explore: C-h f (function), C-h v (variable), C-h k
;; (key).  With the cursor after a closing parenthesis, C-x C-e evaluates
;; that expression: try it below with (+ 1 2).

;;; Code:

(defconst scalpello-dir
  (file-name-directory (file-truename (or load-file-name buffer-file-name)))
  "Directory of the configuration (the repository, or its Nix store path).")

;; `add-to-list' adds at the head of a list, unless already there.
(add-to-list 'load-path (expand-file-name "lisp" scalpello-dir))

(require 'scalpello-base)
(require 'scalpello-look)
(require 'scalpello-search)
(require 'scalpello-code)
(require 'scalpello-harpoon)
(require 'scalpello-tmux)
(require 'scalpello-bench)
(require 'scalpello-commands)   ; the commands written on the SDK, in bottega
(require 'scalpello-jira)       ; an application written on the SDK
(require 'scalpello-stacks)     ; the stacks on every cluster, from git and kubectl
(require 'scalpello-limes)  ; another: is everything well, from Prometheus
(require 'scalpello-mail)   ; the mail, on a Maildir
(require 'scalpello-mcp)    ; the applications, offered to an agent
(require 'scalpello-keys)
;; The tavole: applications that are modules of bottega, each checked as it hangs, on C-z SPC.
(scalpello-tavole-hang)

;; Libraries do nothing when loaded: they are turned on here.
;; An argument of 1 turns a mode on, -1 turns it off.
(scalpello-tmux-clipboard-mode 1)

;;; init.el ends here
