;;; scalpello-tasti.el --- Tutti i tasti globali, in un posto solo  -*- lexical-binding: t; -*-

;;; Commentary:
;; Tasti nativi di Emacs più una mappa «leader» su C-z.
;; C-z normalmente sospende Emacs: dentro tmux non serve a nulla, ed è
;; uno dei pochi tasti comodi che arrivano intatti in ogni terminale.
;;
;;   Primeagen (Neovim)        Scalpello
;;   <leader>pf  find_files    C-z p f   project-find-file
;;   <leader>ps  grep_string   C-z p s   consult-ripgrep
;;   <leader>pv  netrw         C-z p v   dired-jump
;;   <leader>a   harpoon add   C-z a     scalpello-arpione-aggiungi
;;   C-e         harpoon menu  C-z e     scalpello-arpione-menu
;;   C-h/t/n/s   harpoon 1-4   M-1…M-4   scalpello-arpione-vai-N
;;   <leader>u   undotree      C-z u     vundo
;;   <leader>gs  fugitive      C-z g     magit-status
;;   C-f         sessionizer   C-z f     scalpello-tmux-sessionizer
;;
;;   e per il mondo di garzoncello:
;;               ricette       C-z r     scalpello-banco-ricetta
;;               quaderno      C-z q     scalpello-banco-quaderno
;;               chiaro/scuro  C-z o     scalpello-ocra-alterna
;;               fra parentesi C-z (     scalpello-avvolgi
;;               commenta riga C-z ;     scalpello-commenta-riga
;;               le issue      C-z i     scalpello-jira
;;
;; Questo è l'unico modulo che tocca la mappa globale.
;;
;; Per chi comincia: una «keymap» è una tabella da tasti a comandi.  La
;; mappa globale vale ovunque; ogni major mode ha la sua, che ha la
;; precedenza.  Una keymap può contenere un'altra keymap: premendo C-z si
;; entra in `scalpello-mappa', premendo poi p in `scalpello-mappa-progetto'.
;; `defvar-keymap' le scrive come coppie "tasto" comando.
;; Il nome di un comando si scrive con #' davanti: è una funzione
;; nominata, non una variabile.  Per sapere che cosa fa un tasto: C-h k
;; e poi il tasto.

;;; Code:

(defvar-keymap scalpello-mappa-progetto
  :doc "Progetto: trovare e cercare."
  "f" #'project-find-file
  "s" #'consult-ripgrep
  "v" #'dired-jump
  "b" #'consult-project-buffer
  "c" #'project-compile)

(defvar-keymap scalpello-mappa-lsp
  :doc "Linguaggio: azioni di eglot."
  "a" #'eglot-code-actions
  "r" #'eglot-rename
  "f" #'eglot-format
  "d" #'flymake-show-buffer-diagnostics)

(defvar-keymap scalpello-mappa
  :doc "La mappa leader di Scalpello, su C-z."
  "p" scalpello-mappa-progetto
  "l" scalpello-mappa-lsp
  ;; arpione
  "a" #'scalpello-arpione-aggiungi
  "e" #'scalpello-arpione-menu
  ;; tmux
  "f" #'scalpello-tmux-sessionizer
  "t" #'scalpello-tmux-finestra
  "s" #'scalpello-tmux-invia
  ;; banco
  "r" #'scalpello-banco-ricetta
  "R" #'recompile
  "q" #'scalpello-banco-quaderno
  ;; comandi scritti sull'SDK, in bottega (cuore/comandi.rkt)
  "(" #'scalpello-avvolgi
  ";" #'scalpello-commenta-riga
  ;; applicazioni scritte sull'SDK (cuore/jira.rkt)
  "i" #'scalpello-jira
  ;; aspetto
  "o" #'scalpello-ocra-alterna
  ;; strumenti
  "u" #'vundo
  "g" #'magit-status
  "b" #'consult-buffer)

(keymap-global-set "C-z" scalpello-mappa)

;; Salti dell'arpione: M-1…M-4 (di solito `digit-argument', che resta su C-1…).
(keymap-global-set "M-1" #'scalpello-arpione-vai-1)
(keymap-global-set "M-2" #'scalpello-arpione-vai-2)
(keymap-global-set "M-3" #'scalpello-arpione-vai-3)
(keymap-global-set "M-4" #'scalpello-arpione-vai-4)

;; Pochi ritocchi ai tasti nativi.
(keymap-global-set "C-x C-b" #'ibuffer)
(keymap-global-set "M-y" #'consult-yank-pop)
(keymap-global-set "C-x b" #'consult-buffer)

;; Scoprire la mappa leader senza impararla a memoria: dopo C-z, aspetta
;; mezzo secondo e compare l'elenco.
(use-package which-key
  :init (which-key-mode 1)
  :custom (which-key-idle-delay 0.4))

(provide 'scalpello-tasti)
;;; scalpello-tasti.el ends here
