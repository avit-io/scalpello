;;; scalpello-sdk-datum.el --- compiled by bottega from datum.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit datum.rkt and compile it again with
;;   racket -l bottega/elisp -- datum.rkt scalpello-sdk-datum
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-sdk-datum-items-datum (a_1)
  (cond
    ((null a_1) (list 'none))
    ((consp a_1)
      (let* ((s_2 (car a_1)) (s_3 (cdr a_1)))
        (list 'cell s_2 (scalpello-sdk-datum-items-datum s_3))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-sdk-datum-same-datum? (a_4 a_5)
  (cond
    ((and (consp a_4) (eq (car a_4) 'none) (consp a_5) (eq (car a_5) 'none)) t)
    ((and (consp a_4) (eq (car a_4) 'text) (consp a_5) (eq (car a_5) 'text))
      (let* ((s_6 (nth 1 a_4)) (s_7 (nth 1 a_5))) (scalpello-sdk-datum--same? s_6 s_7)))
    ((and (consp a_4) (eq (car a_4) 'number) (consp a_5) (eq (car a_5) 'number))
      (let* ((s_8 (nth 1 a_4)) (s_9 (nth 1 a_5))) (scalpello-sdk-datum--nat=? s_8 s_9)))
    ((and (consp a_4) (eq (car a_4) 'cell) (consp a_5) (eq (car a_5) 'cell))
      (let* ((s_10 (nth 1 a_4)) (s_11 (nth 2 a_4)) (s_12 (nth 1 a_5)) (s_13 (nth 2 a_5)))
        (if (scalpello-sdk-datum-same-datum? s_10 s_12)
          (scalpello-sdk-datum-same-datum? s_11 s_13)
          nil)))
    (t nil)))

(defun scalpello-sdk-datum--same? (a_16 a_17)
  (let* ((s_18 a_16) (s_19 a_17))
    (scalpello-sdk-datum--not (scalpello-sdk-datum--distinct? s_18 s_19))))

(defun scalpello-sdk-datum--nat=? (a_20 a_21) (= a_20 a_21))

(defun scalpello-sdk-datum--distinct? (a b) (not (string= a b)))

(defun scalpello-sdk-datum--not (a_24)
  (cond (a_24 nil) ((not a_24) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-sdk-datum)
;;; scalpello-sdk-datum.el ends here
