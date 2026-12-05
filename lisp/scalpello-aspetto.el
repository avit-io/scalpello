;;; scalpello-aspetto.el --- Interfaccia essenziale  -*- lexical-binding: t; -*-

;;; Commentary:
;; Pensato per il terminale dentro tmux: niente barre, i colori di Ocra,
;; una mode line che dice solo ciò che serve.
;;
;; Per chi comincia: la «mode line» è la riga in fondo a ogni finestra.
;; Il suo contenuto è un dato, la lista `mode-line-format': stringhe che
;; si stampano così come sono, variabili che si stampano col loro valore,
;; e forme (:eval ESPRESSIONE) che Emacs valuta ogni volta che ridisegna.
;; Cambiare la lista cambia la riga.

;;; Code:

(require 'scalpello-ocra)

(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(blink-cursor-mode -1)

;; I colori di avit-io, in Emacs.  C-z o alterna chiara e scura.
;; Se qualcosa va storto si ripiega su un tema incluso in Emacs:
;; `condition-case' è il try/catch di Lisp.
(condition-case errore
    (scalpello-ocra-attiva 'scura)
  (error
   (message "Ocra non disponibile (%s): uso modus-vivendi"
            (error-message-string errore))
   (load-theme 'modus-vivendi t)))

;; Bordo verticale continuo tra le finestre nel terminale.
(unless standard-display-table
  (setq standard-display-table (make-display-table)))
(set-display-table-slot standard-display-table 'vertical-border ?│)

;; Numeri relativi e colonna 80 solo dove si scrive codice: `prog-mode-hook'
;; gira in ogni buffer di un linguaggio di programmazione.
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)
(column-number-mode 1)

;;;; Mode line corta

(defun scalpello-aspetto--segmento-arpione ()
  "Posto del buffer nell'arpione, se il modulo è caricato."
  (when (fboundp 'scalpello-arpione-indicatore)
    (let ((s (scalpello-arpione-indicatore)))
      (and s (concat " " s)))))

(setq-default mode-line-format
              '("%e "
                mode-line-modified                ; ** se il buffer è cambiato
                " "
                mode-line-buffer-identification   ; il nome del buffer
                (:eval (scalpello-aspetto--segmento-arpione))
                "  %l:%c  "                       ; riga:colonna
                mode-name                         ; il modo: Racket, Go…
                (vc-mode vc-mode)                 ; il ramo git, se c'è
                mode-line-misc-info))

(provide 'scalpello-aspetto)
;;; scalpello-aspetto.el ends here
