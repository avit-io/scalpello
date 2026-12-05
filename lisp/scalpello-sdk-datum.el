;;; scalpello-sdk-datum.el --- compiled by bottega from datum.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit datum.rkt and compile it again with
;;   racket -l bottega/elisp -- datum.rkt scalpello-sdk-datum
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-sdk-datum-same-datum? (a_1 a_2)
  (cond
    ((and (consp a_1) (eq (car a_1) 'none) (consp a_2) (eq (car a_2) 'none)) t)
    ((and (consp a_1) (eq (car a_1) 'text) (consp a_2) (eq (car a_2) 'text))
      (let* ((s_3 (nth 1 a_1)) (s_4 (nth 1 a_2))) (scalpello-sdk-datum--same? s_3 s_4)))
    ((and (consp a_1) (eq (car a_1) 'number) (consp a_2) (eq (car a_2) 'number))
      (let* ((s_5 (nth 1 a_1)) (s_6 (nth 1 a_2))) (scalpello-sdk-datum--nat=? s_5 s_6)))
    ((and (consp a_1) (eq (car a_1) 'cell) (consp a_2) (eq (car a_2) 'cell))
      (let* ((s_7 (nth 1 a_1)) (s_8 (nth 2 a_1)) (s_9 (nth 1 a_2)) (s_10 (nth 2 a_2)))
        (if (scalpello-sdk-datum-same-datum? s_7 s_9)
          (scalpello-sdk-datum-same-datum? s_8 s_10)
          nil)))
    (t nil)))

(defun scalpello-sdk-datum--same? (a_13 a_14)
  (let* ((s_15 a_13) (s_16 a_14))
    (scalpello-sdk-datum--not (scalpello-sdk-datum--distinct? s_15 s_16))))

(defun scalpello-sdk-datum--nat=? (a_17 a_18) (= a_17 a_18))

(defun scalpello-sdk-datum--distinct? (a b) (not (string= a b)))

(defun scalpello-sdk-datum--not (a_21)
  (cond (a_21 nil) ((not a_21) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-sdk-datum)
;;; scalpello-sdk-datum.el ends here
