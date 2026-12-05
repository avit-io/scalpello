;;; scalpello-emacs.el --- Il guscio dell'SDK: osservare ed eseguire  -*- lexical-binding: t; -*-

;;; Commentary:
;; In emacs/ c'è l'SDK, scritto in bottega: con che cosa si scrive un
;; comando (luoghi con un nome, modifiche), e tutto il lavoro per
;; eseguirlo bene (trovare i posti, ordinarli, controllare che le
;; modifiche non si pestino).  Quei moduli sono compilati in
;; scalpello-emacs-*.el.  Questo file è il guscio: fa le due cose che il
;; cuore non può fare, perché toccano il mondo.
;;
;; - Osservare: `scalpello-emacs-osserva' legge dal buffer vero pochi
;;   numeri (taglia, punto, segno, la riga del punto) e ne fa una Vista.
;; - Eseguire: `scalpello-emacs-comando' passa comando e vista al cuore,
;;   che risponde con una lista di ritocchi già in ordine, dal fondo verso
;;   la testa, oppure con la ragione per cui non si può; e li esegue.
;;
;; Il buffer finto con cui bottega prova i comandi (emacs/prova.rkt) usa
;; lo stesso `esegui' del cuore: ciò che lì è dimostrato su un esempio è
;; ciò che qui gira.  I test controllano che i due siano d'accordo.
;;
;; Per chi comincia — che cosa si impara leggendo questo file:
;;
;; - `pcase' con il backquote riconosce la forma di una lista e ne lega i
;;   pezzi: `(ritocca ,da ,a ,testo) vale per (ritocca 0 4 "x").  È il
;;   `match' di bottega, dal lato di Emacs.
;; - `save-excursion' rimette il punto dov'era, anche se intorno il testo
;;   è cambiato: il punto resta attaccato al suo carattere.
;; - `atomic-change-group' fa di più modifiche una sola: C-/ le annulla
;;   tutte insieme, e se una fallisce non ne resta nessuna.
;; - Un valore `Maybe' di bottega arriva come nil o come lista di un
;;   elemento: per questo il segno si passa con `list'.

;;; Code:

(require 'scalpello-emacs-comando)

(defun scalpello-emacs-osserva ()
  "Il buffer corrente come lo vede l'SDK: una Vista.
Gli scarti partono da `point-min', quindi di un buffer ristretto con
`narrow-to-region' si vede solo la parte visibile."
  (let ((scarto (lambda (p) (- p (point-min)))))
    (scalpello-emacs-comando-osserva
     (- (point-max) (point-min))
     (funcall scarto (point))
     (and (mark t) (list (funcall scarto (mark t))))
     (funcall scarto (line-beginning-position))
     (funcall scarto (line-end-position)))))

(defun scalpello-emacs-comando (comando)
  "Esegue sul buffer corrente COMANDO, un comando scritto sull'SDK.
COMANDO è il dato che una funzione compilata da bottega restituisce:
una lista di modifiche."
  (let ((grezze (scalpello-emacs-comando-esegui comando (scalpello-emacs-osserva))))
    (atomic-change-group
      (save-excursion
        (dolist (g grezze)
          (pcase g
            (`(ritocca ,da ,a ,testo)
             (goto-char (+ (point-min) da))
             (delete-region (point) (+ (point-min) a))
             (insert testo))
            (`(messaggio ,s) (user-error "%s" (concat (upcase (substring s 0 1)) (substring s 1))))
            (_ (error "Il guscio non conosce questa azione: %S" g))))))))

(provide 'scalpello-emacs)
;;; scalpello-emacs.el ends here
