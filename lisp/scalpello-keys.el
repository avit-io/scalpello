;;; scalpello-keys.el --- The keys Scalpello adds to Intonaco's  -*- lexical-binding: t; -*-

;;; Commentary:
;; Intonaco puts a leader map on C-z (intonaco-keys.el): the project, the
;; language, tmux, the recipes, Ocra, magit.  Scalpello adds its own to the
;; same map, and nothing else:
;;
;;   Primeagen (Neovim)        Scalpello
;;   <leader>a   harpoon add   C-z a     scalpello-harpoon-add
;;   C-e         harpoon menu  C-z e     scalpello-harpoon-menu
;;   C-h/t/n/s   harpoon 1-4   M-1...M-4 scalpello-harpoon-go-N
;;
;;               parenthesize  C-z (     scalpello-wrap
;;               comment line  C-z ;     scalpello-comment-line
;;               the tavole    C-z SPC   issues, mail, watch, stacks, notes, banco, one's own
;;
;; The whole map, Intonaco's keys and these, is written and proved free of
;; clashes in sdk/keys.bot; a test checks that it is the one Emacs uses.

;;; Code:

(require 'intonaco-keys)
(require 'scalpello-harpoon)
(require 'scalpello-commands)
(require 'scalpello-tavole)            ; its map, on C-z SPC

;; harpoon
(keymap-set intonaco-leader-map "a" #'scalpello-harpoon-add)
(keymap-set intonaco-leader-map "e" #'scalpello-harpoon-menu)
;; commands written on the SDK, in bottega (core/commands.bot)
(keymap-set intonaco-leader-map "(" #'scalpello-wrap)
(keymap-set intonaco-leader-map ";" #'scalpello-comment-line)
;; the tavole: applications that are modules of bottega (tavole/), and one's own
(keymap-set intonaco-leader-map "SPC" scalpello-tavole-map)

;; Harpoon jumps: M-1...M-4 (usually `digit-argument', which stays on C-1...).
(keymap-global-set "M-1" #'scalpello-harpoon-go-1)
(keymap-global-set "M-2" #'scalpello-harpoon-go-2)
(keymap-global-set "M-3" #'scalpello-harpoon-go-3)
(keymap-global-set "M-4" #'scalpello-harpoon-go-4)

;; The slot of the buffer in the harpoon, in Intonaco's mode line.
(with-eval-after-load 'intonaco-look
  (add-to-list 'intonaco-look-segments #'scalpello-harpoon-indicator))

(provide 'scalpello-keys)
;;; scalpello-keys.el ends here
