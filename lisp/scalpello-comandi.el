;;; scalpello-comandi.el --- I comandi scritti sull'SDK, come comandi di Emacs  -*- lexical-binding: t; -*-

;;; Commentary:
;; I comandi veri sono in cuore/comandi.rkt, in bottega, ciascuno con i
;; suoi esempi dimostrati; da lì vengono compilati in
;; scalpello-commands-core.el.  Qui ognuno riceve soltanto il vestito
;; che serve a Emacs: un nome da chiamare con M-x o da legare a un
;; tasto, e il modo di chiedere gli argomenti.
;;
;; Per chi comincia: `interactive' è ciò che fa di una funzione un
;; comando.  Senza argomenti dice soltanto «si può chiamare»; con una
;; stringa dice come chiederli: "s" seguito da una domanda legge una
;; riga dal minibuffer.
;;
;; Libreria: caricarla definisce i comandi e basta; i tasti stanno in
;; scalpello-tasti.el (e, dimostrati coerenti, in emacs/tasti.rkt).

;;; Code:

(require 'scalpello-emacs)
(require 'scalpello-commands-core)

;;;###autoload
(defun scalpello-avvolgi ()
  "Mette la regione fra parentesi."
  (interactive)
  (scalpello-sdk-command (scalpello-commands-core-wrap)))

;;;###autoload
(defun scalpello-commenta-riga ()
  "Commenta la riga del punto, alla maniera di Lisp."
  (interactive)
  (scalpello-sdk-command (scalpello-commands-core-comment-line)))

;;;###autoload
(defun scalpello-intesta (riga)
  "Scrive RIGA in testa al buffer."
  (interactive "sRiga in testa: ")
  (scalpello-sdk-command (scalpello-commands-core-head-with riga)))

;;;###autoload
(defun scalpello-cancella-regione ()
  "Cancella la regione fra il segno e il punto."
  (interactive)
  (scalpello-sdk-command (scalpello-commands-core-delete-region)))

;;;###autoload
(defun scalpello-cancella-indietro ()
  "Cancella il carattere prima del punto."
  (interactive)
  (scalpello-sdk-command (scalpello-commands-core-delete-backward)))

(provide 'scalpello-comandi)
;;; scalpello-comandi.el ends here
