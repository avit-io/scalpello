;;; scalpello-comandi-cuore.el --- compiled by bottega from comandi.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit comandi.rkt and compile it again with
;;   racket -l bottega/elisp -- comandi.rkt scalpello-comandi-cuore
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   avvolge : (≡ (prova avvolgi "ciao |mondo|") "ciao (mondo)")
;;   avvolge-solo-una-regione : (≡ (prova avvolgi "ciao |mondo") "rifiutato: manca il segno: non c'è una regione")
;;   intesta-in-cima : (≡ (prova (intesta "titolo") "uno\nd|ue") "titolo\nuno\ndue")
;;   commenta-la-sua-riga : (≡ (prova commenta-riga "(uno)\n(d|ue)\n(tre)") "(uno)\n;; (due)\n(tre)")
;;   cancella-solo-quella : (≡ (prova cancella-regione "ab|cd|ef") "abef")
;;   cancella-uno : (≡ (prova cancella-indietro "abc|def") "abdef")
;;   in-testa-non-fa-niente : (≡ (prova cancella-indietro "|abc") "abc")

;;; Code:

(defun scalpello-comandi-cuore-avvolgi ()
  (cons
    (list 'inserisci-a (list 'inizio-regione) "(")
    (cons (list 'inserisci-a (list 'fine-regione) ")") nil)))

(defun scalpello-comandi-cuore-intesta (a_1)
  (let* ((s_2 a_1))
    (cons (list 'inserisci-a (list 'in-testa) (scalpello-comandi-cuore--concat s_2 "\n")) nil)))

(defun scalpello-comandi-cuore-commenta-riga ()
  (cons (list 'inserisci-a (list 'inizio-riga) ";; ") nil))

(defun scalpello-comandi-cuore-cancella-regione ()
  (cons (list 'cancella-fra (list 'inizio-regione) (list 'fine-regione)) nil))

(defun scalpello-comandi-cuore-cancella-indietro ()
  (cons (list 'cancella-fra (list 'prima 1 (list 'qui)) (list 'qui)) nil))

(defun scalpello-comandi-cuore--concat (a b) (concat a b))

(provide 'scalpello-comandi-cuore)
;;; scalpello-comandi-cuore.el ends here
