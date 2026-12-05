;;; scalpello-emacs-posizione.el --- compiled by bottega from posizione.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit posizione.rkt and compile it again with
;;   racket -l bottega/elisp -- posizione.rkt scalpello-emacs-posizione
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   ≤?-riflessivo : (Π ((n Nat)) (So (≤? n n)))
;;   ≤?-totale : (Π ((a Nat)) (Π ((b Nat)) (→ (So (not (≤? a b))) (So (≤? b a)))))
;;   entro-se : (Π ((c Bool)) (Π ((o Nat)) (Π ((n Nat)) (→ (→ (So c) (So (≤? o n))) (So (≤? (if c o n) n))))))
;;   ricompone : (Π ((n Nat)) (Π ((r (Regione n))) (≡ (+ (Pos.scarto (Regione.da r)) (ampiezza n r)) (Pos.scarto (Regione.a r)))))
;;   oltre : (≡ (Pos.scarto (entro 10 11)) 10)
;;   dentro : (≡ (Pos.scarto (entro 10 4)) 4)
;;   Pos.dentro : (∀ ((n Nat)) (Π ((%r (Pos n))) (So (≤? (Pos.scarto %r) n))))
;;   Regione.ordine : (∀ ((n Nat)) (Π ((%r (Regione n))) (So (≤? (Pos.scarto (Regione.da %r)) (Pos.scarto (Regione.a %r))))))

;;; Code:

(defun scalpello-emacs-posizione-decidi (a_1 a_2 a_3)
  (cond
    (a_1 (let* ((s_5 a_2)) (funcall s_5 (list 'tt))))
    ((not a_1) (let* ((s_9 a_3)) (funcall s_9 (list 'tt))))
    (t (error "bottega: decidi has no case for these arguments"))))

(defun scalpello-emacs-posizione-inizio (a_10)
  (let* ((s_11 a_10)) (list 'pos s_11 0 (list 'tt))))

(defun scalpello-emacs-posizione-fine (a_12)
  (let* ((s_13 a_12)) (list 'pos s_13 s_13 (list 'tt))))

(defun scalpello-emacs-posizione-entro (a_14 a_15)
  (let* ((s_16 a_14) (s_17 a_15))
    (list 'pos s_16 (if (scalpello-emacs-posizione--≤? s_17 s_16) s_17 s_16) (list 'tt))))

(defun scalpello-emacs-posizione-indietro (a_18 a_19 a_20)
  (let* ((s_21 a_18) (s_22 a_19) (s_23 a_20))
    (scalpello-emacs-posizione-entro
      s_21
      (scalpello-emacs-posizione--∸ (scalpello-emacs-posizione-Pos.scarto s_21 s_23) s_22))))

(defun scalpello-emacs-posizione-avanti (a_24 a_25 a_26)
  (let* ((s_27 a_24) (s_28 a_25) (s_29 a_26))
    (scalpello-emacs-posizione-entro
      s_27
      (scalpello-emacs-posizione--+ (scalpello-emacs-posizione-Pos.scarto s_27 s_29) s_28))))

(defun scalpello-emacs-posizione-regione-fra (a_30 a_31 a_32)
  (let* ((s_33 a_30) (s_34 a_31) (s_35 a_32))
    (scalpello-emacs-posizione-decidi
      (scalpello-emacs-posizione--≤?
        (scalpello-emacs-posizione-Pos.scarto s_33 s_34)
        (scalpello-emacs-posizione-Pos.scarto s_33 s_35))
      (lambda (o_36) (list 'regione s_33 s_34 s_35 o_36))
      (lambda (_no_37) (list 'regione s_33 s_35 s_34 (list 'tt))))))

(defun scalpello-emacs-posizione-ampiezza (a_38 a_39)
  (let* ((s_40 a_38) (s_41 a_39))
    (scalpello-emacs-posizione--∸
      (scalpello-emacs-posizione-Pos.scarto
        s_40
        (scalpello-emacs-posizione-Regione.a s_40 s_41))
      (scalpello-emacs-posizione-Pos.scarto
        s_40
        (scalpello-emacs-posizione-Regione.da s_40 s_41)))))

(defun scalpello-emacs-posizione-Pos.scarto (_a_42 a_43)
  (cond
    ((and (consp a_43) (eq (car a_43) 'pos)) (let* ((s_45 (nth 2 a_43))) s_45))
    (t (error "bottega: Pos.scarto has no case for these arguments"))))

(defun scalpello-emacs-posizione-Regione.a (_a_47 a_48)
  (cond
    ((and (consp a_48) (eq (car a_48) 'regione)) (let* ((s_51 (nth 3 a_48))) s_51))
    (t (error "bottega: Regione.a has no case for these arguments"))))

(defun scalpello-emacs-posizione-Regione.da (_a_53 a_54)
  (cond
    ((and (consp a_54) (eq (car a_54) 'regione)) (let* ((s_56 (nth 2 a_54))) s_56))
    (t (error "bottega: Regione.da has no case for these arguments"))))

(defun scalpello-emacs-posizione--≤? (a_59 a_60) (<= a_59 a_60))

(defun scalpello-emacs-posizione--∸ (a_61 a_62) (max 0 (- a_61 a_62)))

(defun scalpello-emacs-posizione--+ (a_63 a_64) (+ a_63 a_64))

(provide 'scalpello-emacs-posizione)
;;; scalpello-emacs-posizione.el ends here
