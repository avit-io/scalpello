;;; scalpello-nucleo.el --- Impostazioni di base e pacchetti  -*- lexical-binding: t; -*-

;;; Commentary:
;; Il nucleo non dipende da nessun pacchetto esterno.  Decide da dove
;; arrivano i pacchetti e fissa le abitudini di editing: le stesse che
;; Primeagen tiene nel suo set.lua (scrolloff 8, numeri relativi, niente
;; file di swap in giro).
;;
;; Per chi comincia — che cosa si impara leggendo questo file:
;;
;; - Una variabile «buffer-local» può avere un valore diverso in ogni
;;   buffer.  `setq-default' ne fissa il valore predefinito; `setq' in un
;;   buffer cambierebbe solo quel buffer.  `indent-tabs-mode' è così.
;; - Un «minor mode» è un'abilità che si accende e si spegne: (savehist-mode 1).
;;   Si chiama come una funzione, con 1 o -1.
;; - Un «hook» è una lista di funzioni che Emacs chiama in un certo
;;   momento.  `add-hook' ne aggiunge una: qui, alla fine dell'avvio.
;; - Il backquote ` costruisce una lista come l'apostrofo, ma la virgola
;;   dentro (,espressione) inserisce un valore calcolato.  Serve nelle
;;   liste di cartelle qui sotto.

;;; Code:

(require 'package)

;; Definita in early-init.el.  `defvar' non la sovrascrive se c'è già: è
;; solo una rete di sicurezza se questo file viene caricato da solo.
(defvar scalpello-stato-dir
  (file-name-as-directory
   (expand-file-name "scalpello" (or (getenv "XDG_STATE_HOME") "~/.local/state")))
  "Dove Scalpello scrive lo stato (vedi early-init.el).")

(defun scalpello-stato (nome)
  "Percorso di NOME dentro `scalpello-stato-dir'."
  (expand-file-name nome scalpello-stato-dir))

;;;; Pacchetti: Nix se li ha già messi nel `load-path', altrimenti package.el

;; `locate-library' cerca un modulo senza caricarlo.  Se vertico si trova
;; già, i pacchetti li ha messi lì il flake.
(defconst scalpello-pacchetti-da-nix
  (and (locate-library "vertico") t)
  "Non-nil se i pacchetti arrivano già pronti (flake Nix).
In quel caso package.el non scarica nulla.")

(setq package-user-dir (scalpello-stato "elpa"))

(unless scalpello-pacchetti-da-nix
  (setq package-archives
        '(("gnu"    . "https://elpa.gnu.org/packages/")
          ("nongnu" . "https://elpa.nongnu.org/nongnu/")
          ("melpa"  . "https://melpa.org/packages/")))
  (package-initialize))

;; use-package è una macro: scrive per noi il codice ripetitivo che serve
;; a installare, caricare e configurare un pacchetto.  M-x pp-macroexpand-last-sexp
;; dopo una forma (use-package ...) mostra che cosa diventa.
(require 'use-package)
;; Niente `use-package-expand-minimally': se un pacchetto manca, Emacs
;; deve partire lo stesso e dire che cosa manca.
(setq use-package-always-ensure (not scalpello-pacchetti-da-nix))

;;;; Memoria dopo l'avvio

;; `lambda' crea una funzione senza nome, come in Racket.
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 32 1024 1024)
                  gc-cons-percentage 0.1)))

;;;; Stato fuori dalla configurazione

(setq custom-file (scalpello-stato "custom.el")
      backup-directory-alist `(("." . ,(scalpello-stato "backup/")))
      auto-save-list-file-prefix (scalpello-stato "auto-save/sessione-")
      auto-save-file-name-transforms `((".*" ,(scalpello-stato "auto-save/") t))
      savehist-file (scalpello-stato "cronologia")
      recentf-save-file (scalpello-stato "recenti")
      save-place-file (scalpello-stato "posizioni")
      project-list-file (scalpello-stato "progetti")
      transient-history-file (scalpello-stato "transient-cronologia.el")
      treesit-extra-load-path (list (scalpello-stato "tree-sitter")))
(make-directory (scalpello-stato "auto-save/") t)
(when (file-exists-p custom-file)
  (load custom-file nil t))

;;;; Abitudini

(setq-default indent-tabs-mode nil      ; spazi, non tabulazioni
              tab-width 4
              fill-column 80)

(setq create-lockfiles nil              ; niente .#file accanto ai sorgenti
      make-backup-files t
      backup-by-copying t
      version-control t
      delete-old-versions t
      require-final-newline t
      sentence-end-double-space nil
      ring-bell-function #'ignore       ; #' indica una funzione per nome
      use-short-answers t               ; y/n invece di yes/no
      confirm-kill-processes nil
      scroll-margin 8                   ; scrolloff=8
      scroll-conservatively 101
      scroll-preserve-screen-position t
      display-line-numbers-type 'relative
      auto-revert-verbose nil
      global-auto-revert-non-file-buffers t)

(prefer-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)

(savehist-mode 1)            ; ricorda la cronologia del minibuffer
(recentf-mode 1)             ; ricorda i file aperti di recente
(save-place-mode 1)          ; riapre un file dove l'avevi lasciato
(global-auto-revert-mode 1)  ; ricarica i file cambiati fuori da Emacs
(delete-selection-mode 1)    ; scrivere sopra una selezione la sostituisce
(electric-pair-mode 1)       ; chiude da sé parentesi e virgolette
(show-paren-mode 1)          ; illumina la parentesi compagna

(provide 'scalpello-nucleo)
;;; scalpello-nucleo.el ends here
