;;; scalpello-ricerca.el --- Completamento e ricerca nel progetto  -*- lexical-binding: t; -*-

;;; Commentary:
;; Il posto di Telescope.  Pacchetti piccoli che migliorano
;; `completing-read' di Emacs invece di sostituirlo, così ogni comando ne
;; approfitta: M-x, C-x C-f, C-x b, e le nostre ricette del banco.
;;
;; Il progetto è quello di project.el; *cambiare* progetto è compito di
;; tmux e del sessionizer.
;;
;; Per chi comincia — come si legge un `use-package':
;;
;;   (use-package NOME
;;     :init    codice da eseguire subito, prima di caricare il pacchetto
;;     :config  codice da eseguire dopo averlo caricato
;;     :custom  (variabile valore) da impostare
;;     :defer t carica il pacchetto solo quando serve
;;     :ensure nil  è incluso in Emacs, non va scaricato)
;;
;; Il «minibuffer» è la riga in fondo dove Emacs ti fa domande: vertico la
;; trasforma in una lista verticale, orderless ti lascia scrivere pezzi di
;; parole in qualunque ordine, marginalia aggiunge note a margine.

;;; Code:

(use-package vertico
  :init (vertico-mode 1)
  :custom
  (vertico-cycle t)
  (vertico-count 12))

(use-package orderless
  :custom
  ;; Prima orderless; se non trova niente, il completamento classico.
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia
  :init (marginalia-mode 1))

(use-package consult
  :defer t
  :custom
  (consult-narrow-key "<")
  ;; I «vai alla definizione» di eglot usano anche loro consult.
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref))

(use-package project
  :ensure nil
  :custom
  ;; Dentro una sessione si lavora su un solo progetto: niente menu di cambio.
  (project-switch-commands #'project-find-file))

(use-package dired
  :ensure nil
  :custom
  (dired-listing-switches "-alh --group-directories-first")
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-dwim-target t))

(provide 'scalpello-ricerca)
;;; scalpello-ricerca.el ends here
