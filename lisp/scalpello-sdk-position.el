;;; scalpello-sdk-position.el --- compiled by bottega from position.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit position.rkt and compile it again with
;;   racket -l bottega/elisp -- position.rkt scalpello-sdk-position
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   ≤?-reflexive : (Π ((n Nat)) (So (≤? n n)))
;;   ≤?-total : (Π ((a Nat)) (Π ((b Nat)) (→ (So (not (≤? a b))) (So (≤? b a)))))
;;   within-if : (Π ((c Bool)) (Π ((o Nat)) (Π ((n Nat)) (→ (→ (So c) (So (≤? o n))) (So (≤? (if c o n) n))))))
;;   recomposes : (Π ((n Nat)) (Π ((r (Region n))) (≡ (+ (Pos.offset (Region.from r)) (width n r)) (Pos.offset (Region.to r)))))
;;   beyond : (≡ (Pos.offset (within 10 11)) 10)
;;   inside : (≡ (Pos.offset (within 10 4)) 4)
;;   Pos.inside : (∀ ((n Nat)) (Π ((%r (Pos n))) (So (≤? (Pos.offset %r) n))))
;;   Region.order : (∀ ((n Nat)) (Π ((%r (Region n))) (So (≤? (Pos.offset (Region.from %r)) (Pos.offset (Region.to %r))))))

;;; Code:

(defun scalpello-sdk-position-decide (a_1 a_2 a_3)
  (cond
    (a_1 (let* ((s_5 a_2)) (funcall s_5 (list 'tt))))
    ((not a_1) (let* ((s_9 a_3)) (funcall s_9 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-sdk-position-at-start (a_10)
  (let* ((s_11 a_10)) (list 'pos s_11 0 (list 'tt))))

(defun scalpello-sdk-position-at-end (a_12)
  (let* ((s_13 a_12)) (list 'pos s_13 s_13 (list 'tt))))

(defun scalpello-sdk-position-within (a_14 a_15)
  (let* ((s_16 a_14) (s_17 a_15))
    (list 'pos s_16 (if (scalpello-sdk-position--≤? s_17 s_16) s_17 s_16) (list 'tt))))

(defun scalpello-sdk-position-backward (a_18 a_19 a_20)
  (let* ((s_21 a_18) (s_22 a_19) (s_23 a_20))
    (scalpello-sdk-position-within
      s_21
      (scalpello-sdk-position--∸ (scalpello-sdk-position-Pos.offset s_21 s_23) s_22))))

(defun scalpello-sdk-position-forward (a_24 a_25 a_26)
  (let* ((s_27 a_24) (s_28 a_25) (s_29 a_26))
    (scalpello-sdk-position-within
      s_27
      (scalpello-sdk-position--+ (scalpello-sdk-position-Pos.offset s_27 s_29) s_28))))

(defun scalpello-sdk-position-region-between (a_30 a_31 a_32)
  (let* ((s_33 a_30) (s_34 a_31) (s_35 a_32))
    (scalpello-sdk-position-decide
      (scalpello-sdk-position--≤?
        (scalpello-sdk-position-Pos.offset s_33 s_34)
        (scalpello-sdk-position-Pos.offset s_33 s_35))
      (lambda (o_36) (list 'region s_33 s_34 s_35 o_36))
      (lambda (_no_37) (list 'region s_33 s_35 s_34 (list 'tt))))))

(defun scalpello-sdk-position-width (a_38 a_39)
  (let* ((s_40 a_38) (s_41 a_39))
    (scalpello-sdk-position--∸
      (scalpello-sdk-position-Pos.offset s_40 (scalpello-sdk-position-Region.to s_40 s_41))
      (scalpello-sdk-position-Pos.offset s_40 (scalpello-sdk-position-Region.from s_40 s_41)))))

(defun scalpello-sdk-position-Pos.offset (_a_42 a_43)
  (cond
    ((and (consp a_43) (eq (car a_43) 'pos)) (let* ((s_45 (nth 2 a_43))) s_45))
    (t (error "bottega: Pos.offset has no case for these arguments"))))

(defun scalpello-sdk-position-Region.from (_a_47 a_48)
  (cond
    ((and (consp a_48) (eq (car a_48) 'region)) (let* ((s_50 (nth 2 a_48))) s_50))
    (t (error "bottega: Region.from has no case for these arguments"))))

(defun scalpello-sdk-position-Region.to (_a_53 a_54)
  (cond
    ((and (consp a_54) (eq (car a_54) 'region)) (let* ((s_57 (nth 3 a_54))) s_57))
    (t (error "bottega: Region.to has no case for these arguments"))))

(defun scalpello-sdk-position--≤? (a_59 a_60) (<= a_59 a_60))

(defun scalpello-sdk-position--∸ (a_61 a_62) (max 0 (- a_61 a_62)))

(defun scalpello-sdk-position--+ (a_63 a_64) (+ a_63 a_64))

(provide 'scalpello-sdk-position)
;;; scalpello-sdk-position.el ends here
