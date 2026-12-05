;;; scalpello-emacs-posizione.el --- compiled by bottega from posizione.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit posizione.rkt and compile it again with
;;   racket -l bottega/elisp -- posizione.rkt scalpello-emacs-posizione
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   ≤?-riflessivo : (Π ((n Nat)) (So (≤? n n)))
;;   ≤?-totale : (Π ((a Nat)) (Π ((b Nat)) (→ (So (not (≤? a b))) (So (≤? b a)))))
;;   ricompone : (Π ((n Nat)) (Π ((r (Regione n))) (≡ (+ (Pos.scarto (Regione.da r)) (ampiezza n r)) (Pos.scarto (Regione.a r)))))
;;   oltre : (≡ (posizione? 10 11) nothing)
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
  (let* ((s_13 a_12)) (list 'pos s_13 s_13 (scalpello-emacs-posizione--≤?-riflessivo s_13))))

(defun scalpello-emacs-posizione-posizione? (a_14 a_15)
  (let* ((s_16 a_14) (s_17 a_15))
    (scalpello-emacs-posizione-decidi
      (scalpello-emacs-posizione--≤? s_17 s_16)
      (lambda (d_18) (list (list 'pos s_16 s_17 d_18)))
      (lambda (_x_19) nil))))

(defun scalpello-emacs-posizione-regione-fra (a_20 a_21 a_22)
  (let* ((s_23 a_20) (s_24 a_21) (s_25 a_22))
    (scalpello-emacs-posizione-decidi
      (scalpello-emacs-posizione--≤?
        (scalpello-emacs-posizione-Pos.scarto s_23 s_24)
        (scalpello-emacs-posizione-Pos.scarto s_23 s_25))
      (lambda (o_26) (list 'regione s_23 s_24 s_25 o_26))
      (lambda (no_27)
        (list
          'regione
          s_23
          s_25
          s_24
          (scalpello-emacs-posizione--≤?-totale
            (scalpello-emacs-posizione-Pos.scarto s_23 s_24)
            (scalpello-emacs-posizione-Pos.scarto s_23 s_25)
            no_27))))))

(defun scalpello-emacs-posizione-ampiezza (a_28 a_29)
  (let* ((s_30 a_28) (s_31 a_29))
    (scalpello-emacs-posizione--∸
      (scalpello-emacs-posizione-Pos.scarto
        s_30
        (scalpello-emacs-posizione-Regione.a s_30 s_31))
      (scalpello-emacs-posizione-Pos.scarto
        s_30
        (scalpello-emacs-posizione-Regione.da s_30 s_31)))))

(defun scalpello-emacs-posizione-Pos.scarto (_a_32 a_33)
  (cond
    ((and (consp a_33) (eq (car a_33) 'pos)) (let* ((s_35 (nth 2 a_33))) s_35))
    (t (error "bottega: Pos.scarto has no case for these arguments"))))

(defun scalpello-emacs-posizione-Regione.a (_a_37 a_38)
  (cond
    ((and (consp a_38) (eq (car a_38) 'regione)) (let* ((s_41 (nth 3 a_38))) s_41))
    (t (error "bottega: Regione.a has no case for these arguments"))))

(defun scalpello-emacs-posizione-Regione.da (_a_43 a_44)
  (cond
    ((and (consp a_44) (eq (car a_44) 'regione)) (let* ((s_46 (nth 2 a_44))) s_46))
    (t (error "bottega: Regione.da has no case for these arguments"))))

(defun scalpello-emacs-posizione--≤?-riflessivo (a_49)
  (cond
    ((eql a_49 0) (list 'tt))
    ((> a_49 0) (let* ((s_50 (1- a_49))) (scalpello-emacs-posizione--≤?-riflessivo s_50)))
    (t (error "bottega: ≤?-riflessivo has no case for these arguments"))))

(defun scalpello-emacs-posizione--≤? (a_51 a_52) (<= a_51 a_52))

(defun scalpello-emacs-posizione--≤?-totale (a_53 a_54 a_55)
  (cond
    ((and (> a_53 0) (eql a_54 0)) (list 'tt))
    ((and (> a_53 0) (> a_54 0))
      (let* ((s_58 (1- a_53)) (s_59 (1- a_54)) (s_60 a_55))
        (scalpello-emacs-posizione--≤?-totale s_58 s_59 s_60)))
    (t (error "bottega: ≤?-totale has no case for these arguments"))))

(defun scalpello-emacs-posizione--∸ (a_61 a_62) (max 0 (- a_61 a_62)))

(provide 'scalpello-emacs-posizione)
;;; scalpello-emacs-posizione.el ends here
