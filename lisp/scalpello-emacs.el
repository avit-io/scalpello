;;; scalpello-emacs.el --- Il guscio dell'SDK: Emacs visto da bottega  -*- lexical-binding: t; -*-

;;; Commentary:
;; In emacs/ Emacs è modellato in bottega: posizioni e regioni con la
;; prova di stare nel testo, il buffer, i tasti e le mappe coerenti, le
;; azioni che portano un buffer da una taglia a un'altra.  Quei moduli
;; sono compilati in scalpello-emacs-posizione.el, -buffer.el, -tasti.el,
;; -azione.el.  Questo file è il guscio: fa le due cose che il cuore non
;; può fare, perché toccano il mondo.
;;
;; - Osservare: `scalpello-emacs-osserva' legge dal buffer vero i numeri
;;   (taglia, punto, segno…) e li passa al cuore, che li accetta solo se
;;   tornano.  Al confine si controlla, dentro si dimostra.
;; - Eseguire: `scalpello-emacs-esegui' riceve dal cuore una lista di
;;   azioni grezze, (vai 3), (scrivi "ciao"), (togli 0 4)…, e le fa.
;;
;; Un comando scritto in bottega diventa così un comando di Emacs:
;; `scalpello-emacs-comando' osserva, chiede al cuore, esegue.
;;
;; Per chi comincia — che cosa si impara leggendo questo file:
;;
;; - `pcase' con il backquote riconosce la forma di una lista e ne lega i
;;   pezzi: `(vai ,o) vale per (vai 3) e lega o a 3.  È il `match' di
;;   bottega, dal lato di Emacs.
;; - I valori che arrivano da bottega sono liste di Emacs: un Maybe è nil
;;   o una lista di un elemento, per questo `car'.
;; - `save-excursion' non serve qui: il piano dice anche dove lasciare il
;;   punto, e il guscio obbedisce.

;;; Code:

(require 'scalpello-emacs-buffer)
(require 'scalpello-emacs-azione)

(defun scalpello-emacs-osserva (&optional buffer)
  "BUFFER (o quello corrente) come lo vede bottega: un Buffer, o nil.
Le posizioni partono da `point-min', quindi un buffer ristretto con
`narrow-to-region' è visto per la sola parte visibile."
  (with-current-buffer (or buffer (current-buffer))
    (let ((da-uno (lambda (p) (- p (point-min) -1))))     ; Emacs conta da 1
      (car (scalpello-emacs-buffer-osserva
            (buffer-name)
            (- (point-max) (point-min))
            (funcall da-uno (point))
            (and (mark t) (list (funcall da-uno (mark t))))
            (symbol-name major-mode)
            (and buffer-file-name (list buffer-file-name))
            (and (buffer-modified-p) t))))))

(defun scalpello-emacs-esegui (grezze)
  "Esegue in ordine le azioni GREZZE che il cuore ha deciso."
  (dolist (g grezze)
    (pcase g
      (`(vai ,o)         (goto-char (+ (point-min) o)))
      (`(segno-a ,o)     (push-mark (+ (point-min) o) t))
      (`(scrivi ,s)      (insert s))
      (`(togli ,da ,a)   (delete-region (+ (point-min) da) (+ (point-min) a)))
      (`(apri-file ,f)   (find-file f))
      (`(messaggio ,s)   (message "%s" s))
      (_ (error "Azione che il guscio non conosce: %S" g)))))

(defun scalpello-emacs-comando (comando)
  "Esegue COMANDO, una funzione compilata da bottega, sul buffer corrente.
COMANDO riceve il Buffer osservato e restituisce un Esito."
  (let ((b (or (scalpello-emacs-osserva)
               (error "Il buffer non torna con il modello di bottega"))))
    (scalpello-emacs-esegui (scalpello-emacs-azione-esegui comando b))))

;;;; I comandi scritti in bottega (emacs/azione.rkt)

;;;###autoload
(defun scalpello-emacs-intesta (riga)
  "Scrive RIGA in testa al buffer."
  (interactive "sRiga in testa: ")
  (scalpello-emacs-comando
   (lambda (b) (scalpello-emacs-azione-intesta riga b))))

;;;###autoload
(defun scalpello-emacs-cancella-regione ()
  "Cancella la regione fra il segno e il punto, se c'è il segno."
  (interactive)
  (scalpello-emacs-comando #'scalpello-emacs-azione-cancella-regione))

(provide 'scalpello-emacs)
;;; scalpello-emacs.el ends here
