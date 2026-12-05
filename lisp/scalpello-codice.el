;;; scalpello-codice.el --- Linguaggi, LSP, tree-sitter, git  -*- lexical-binding: t; -*-

;;; Commentary:
;; Strumenti grandi e maturi: si usano, non si riscrivono.
;;
;; Racket ha un posto speciale, perché è la lingua di garzoncello e di
;; bottega: racket-mode porta con sé un vero prompt (REPL) e
;; `racket-xp-mode', che controlla il file mentre scrivi.  Per un modulo
;; `#lang bottega', controllare vuol dire compilare, e compilare vuol dire
;; verificare i tipi: gli errori di bottega compaiono nel buffer.
;;
;; Gli strumenti dei progetti (server LSP, Racket con le collezioni giuste)
;; arrivano dal devShell del progetto: envrc li legge da direnv per ogni
;; buffer, così Emacs vede lo stesso ambiente di `nix develop'.
;;
;; Per chi comincia: un «major mode» è il modo principale di un buffer, uno
;; solo per volta (racket-mode, go-ts-mode…); decide colori, rientri e
;; tasti locali.  `auto-mode-alist' è la tabella che dal nome del file
;; sceglie il major mode: una lista di coppie (ESPRESSIONE-REGOLARE . MODO).
;; In \\.go\\' il primo \\. è un punto vero e \\' vuol dire «fine del nome».

;;; Code:

(require 'subr-x)

;;;; L'ambiente del progetto: direnv per buffer

;; envrc va acceso per ultimo, dopo gli altri hook: per questo
;; lo agganciamo alla fine dell'avvio (`after-init-hook').
(use-package envrc
  :hook (after-init . envrc-global-mode))

;;;; Racket: garzoncello e bottega

(use-package racket-mode
  :mode ("\\.rkt\\'" . racket-mode)
  ;; I file Scribble (#lang scribble/manual) si colorano con il lettore del
  ;; loro #lang: è ciò che fa `racket-hash-lang-mode'.
  :mode ("\\.scrbl\\'" . racket-hash-lang-mode)
  :hook (racket-mode . racket-xp-mode)
  :custom
  ;; Il REPL di racket-mode si apre sotto, come un terminale.
  (racket-repl-buffer-name-function #'racket-repl-buffer-name-project))

;;;; LSP: eglot, incluso in Emacs

(use-package eglot
  :ensure nil
  :defer t
  :hook ((go-ts-mode haskell-mode nix-mode gleam-ts-mode) . eglot-ensure)
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect nil)
  :config
  (add-to-list 'eglot-server-programs '(gleam-ts-mode . ("gleam" "lsp"))))

;;;; Tree-sitter
;; Con il flake le grammatiche sono già nel pacchetto; senza, treesit-auto
;; chiede il permesso di compilarle.

(use-package treesit-auto
  :custom (treesit-auto-install 'prompt)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode 1))

;;;; Gli altri linguaggi

(use-package go-ts-mode
  :ensure nil
  :mode ("\\.go\\'" . go-ts-mode)
  :mode ("/go\\.mod\\'" . go-mod-ts-mode))

(use-package haskell-mode :defer t)
(use-package nix-mode :mode "\\.nix\\'")
(use-package gleam-ts-mode :mode "\\.gleam\\'")

;; Agda porta la sua modalità insieme al compilatore: la carichiamo solo
;; quando serve, chiedendo ad `agda-mode locate' dove si trova.
(defun scalpello-agda ()
  "Carica agda2-mode dall'installazione di Agda e attivalo."
  (interactive)
  (unless (fboundp 'agda2-mode)
    (let ((percorso (and (executable-find "agda-mode")
                         (string-trim
                          (let ((coding-system-for-read 'utf-8))
                            (shell-command-to-string "agda-mode locate"))))))
      (if (and percorso (file-exists-p percorso))
          (load-file percorso)
        (user-error "Agda non trovato: serve `agda-mode' nel PATH"))))
  (agda2-mode))

(add-to-list 'auto-mode-alist '("\\.l?agda\\'" . scalpello-agda))
(add-to-list 'auto-mode-alist '("\\.lagda\\.md\\'" . scalpello-agda))

;;;; Git e storia

(use-package magit
  :defer t
  :custom (magit-display-buffer-function
           #'magit-display-buffer-same-window-except-diff-v1))

;; vundo mostra la storia degli annullamenti come un albero (undotree).
(use-package vundo
  :defer t
  :config (setq vundo-glyph-alist vundo-unicode-symbols))

;; Il buffer di compilazione (le ricette del banco) segue l'output e
;; colora le sequenze ANSI dei comandi.
(use-package compile
  :ensure nil
  :custom
  (compilation-scroll-output 'first-error)
  (compilation-ask-about-save nil)
  :hook (compilation-filter . ansi-color-compilation-filter))

(provide 'scalpello-codice)
;;; scalpello-codice.el ends here
