;;; scalpello-mestica-boundary.el --- compiled by bottega from boundary.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit boundary.rkt and compile it again with
;;   racket -l bottega/elisp -- boundary.rkt scalpello-mestica-boundary
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   two-texts : (≡ (all-of text-from (cell (text "a") (cell (text "b") none))) (just (:: "a" (:: "b" nil))))
;;   one-wrong : (≡ (all-of text-from (cell (text "a") (cell (number 2) none))) nothing)
;;   missing-is-not-wrong : (≡ (optional number-from none) (just nothing))
;;   wrong-is-not-missing : (≡ (optional number-from (text "many")) nothing)

;;; Code:

(defun scalpello-mestica-boundary-text-from (a_1)
  (cond ((and (consp a_1) (eq (car a_1) 'text)) (let* ((s_2 (nth 1 a_1))) (list s_2))) (t nil)))

(defun scalpello-mestica-boundary-number-from (a_4)
  (cond
    ((and (consp a_4) (eq (car a_4) 'number)) (let* ((s_5 (nth 1 a_4))) (list s_5)))
    (t nil)))

(defun scalpello-mestica-boundary-present (a_7)
  (cond
    ((null a_7) nil)
    ((consp a_7) (let* ((s_10 (car a_7))) (list (list s_10))))
    (t (error "bottega: present has no case for these arguments"))))

(defun scalpello-mestica-boundary-optional (a_11 a_12)
  (cond
    ((and (consp a_12) (eq (car a_12) 'none)) (list nil))
    (t
      (let* ((s_16 a_11) (s_17 a_12)) (scalpello-mestica-boundary-present (funcall s_16 s_17))))))

(defun scalpello-mestica-boundary-together (a_18 a_19)
  (cond
    ((and (consp a_18) (consp a_19))
      (let* ((s_21 (car a_18)) (s_22 (car a_19))) (list (cons s_21 s_22))))
    (t nil)))

(defun scalpello-mestica-boundary-all-of (a_26 a_27)
  (cond
    ((and (consp a_27) (eq (car a_27) 'none)) (list nil))
    ((and (consp a_27) (eq (car a_27) 'cell))
      (let* ((s_31 a_26) (s_32 (nth 1 a_27)) (s_33 (nth 2 a_27)))
        (scalpello-mestica-boundary-together
          (funcall s_31 s_32)
          (scalpello-mestica-boundary-all-of s_31 s_33))))
    (t nil)))

(provide 'scalpello-mestica-boundary)
;;; scalpello-mestica-boundary.el ends here
