;;; scalpello-keys.el --- Every global key, in one place  -*- lexical-binding: t; -*-

;;; Commentary:
;; Emacs's native keys plus a "leader" map on C-z.
;; C-z normally suspends Emacs: inside tmux that is of no use, and it is
;; one of the few comfortable keys that reach every terminal intact.
;;
;;   Primeagen (Neovim)        Scalpello
;;   <leader>pf  find_files    C-z p f   project-find-file
;;   <leader>ps  grep_string   C-z p s   consult-ripgrep
;;   <leader>pv  netrw         C-z p v   dired-jump
;;   <leader>a   harpoon add   C-z a     scalpello-harpoon-add
;;   C-e         harpoon menu  C-z e     scalpello-harpoon-menu
;;   C-h/t/n/s   harpoon 1-4   M-1...M-4 scalpello-harpoon-go-N
;;   <leader>u   undotree      C-z u     vundo
;;   <leader>gs  fugitive      C-z g     magit-status
;;   C-f         sessionizer   C-z f     scalpello-tmux-sessionizer
;;
;;   and for the world of garzoncello:
;;               recipes       C-z r     scalpello-bench-recipe
;;               notebook      C-z q     scalpello-bench-notebook
;;               light/dark    C-z o     scalpello-ocra-toggle
;;               parenthesize  C-z (     scalpello-wrap
;;               comment line  C-z ;     scalpello-comment-line
;;               the issues    C-z i     scalpello-jira
;;               the watch     C-z w     scalpello-limes
;;               the stacks    C-z k     scalpello-stacks
;;               the mail      C-z m     scalpello-mail
;;
;; This is the only module that touches the global map.  The same map is
;; written, and proved free of clashes, in sdk/keys.bot; a test checks
;; that the two agree.
;;
;; For beginners: a "keymap" is a table from keys to commands.  The
;; global map holds everywhere; each major mode has its own, which takes
;; precedence.  A keymap can contain another keymap: pressing C-z enters
;; `scalpello-leader-map', pressing p next enters `scalpello-project-map'.
;; `defvar-keymap' writes them as pairs "key" command.
;; A command's name is written with #' in front: it is a named function,
;; not a variable.  To learn what a key does: C-h k and then the key.

;;; Code:

(require 'scalpello-tavole)            ; its map, on C-z SPC

(defvar-keymap scalpello-project-map
  :doc "Project: find and search."
  "f" #'project-find-file
  "s" #'consult-ripgrep
  "v" #'dired-jump
  "b" #'consult-project-buffer
  "c" #'project-compile)

(defvar-keymap scalpello-lsp-map
  :doc "Language: eglot actions."
  "a" #'eglot-code-actions
  "r" #'eglot-rename
  "f" #'eglot-format
  "d" #'flymake-show-buffer-diagnostics)

(defvar-keymap scalpello-leader-map
  :doc "Scalpello's leader map, on C-z."
  "p" scalpello-project-map
  "l" scalpello-lsp-map
  ;; harpoon
  "a" #'scalpello-harpoon-add
  "e" #'scalpello-harpoon-menu
  ;; tmux
  "f" #'scalpello-tmux-sessionizer
  "t" #'scalpello-tmux-window
  "s" #'scalpello-tmux-send
  ;; bench
  "r" #'scalpello-bench-recipe
  "R" #'recompile
  "q" #'scalpello-bench-notebook
  ;; commands written on the SDK, in bottega (core/commands.bot)
  "(" #'scalpello-wrap
  ";" #'scalpello-comment-line
  ;; the tavole: applications that are modules of bottega (lisp/scalpello-tavole.el)
  "SPC" scalpello-tavole-map
  ;; applications written on the SDK (core/jira.bot, core/limes.bot)
  "i" #'scalpello-jira
  "w" #'scalpello-limes
  "k" #'scalpello-stacks
  "m" #'scalpello-mail
  ;; look
  "o" #'scalpello-ocra-toggle
  ;; tools
  "u" #'vundo
  "g" #'magit-status
  "b" #'consult-buffer)

(keymap-global-set "C-z" scalpello-leader-map)

;; Harpoon jumps: M-1...M-4 (usually `digit-argument', which stays on C-1...).
(keymap-global-set "M-1" #'scalpello-harpoon-go-1)
(keymap-global-set "M-2" #'scalpello-harpoon-go-2)
(keymap-global-set "M-3" #'scalpello-harpoon-go-3)
(keymap-global-set "M-4" #'scalpello-harpoon-go-4)

;; A few touches to the native keys.
(keymap-global-set "C-x C-b" #'ibuffer)
(keymap-global-set "M-y" #'consult-yank-pop)
(keymap-global-set "C-x b" #'consult-buffer)

;; Discover the leader map without learning it by heart: after C-z, wait
;; half a second and the list appears.
(use-package which-key
  :init (which-key-mode 1)
  :custom (which-key-idle-delay 0.4))

(provide 'scalpello-keys)
;;; scalpello-keys.el ends here
