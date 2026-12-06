;;; scalpello-mestica-json.el --- compiled by bottega from json.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit json.rkt and compile it again with
;;   racket -l bottega/elisp -- json.rkt scalpello-mestica-json
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   found-by-key : (≡ (field "status" an-answer) (just (text "success")))
;;   an-array : (≡ (path (:: "data" nil) an-answer) (just (cell (text "[") (cell (number 1) (cell (text "x") none)))))
;;   not-an-object : (≡ (field "status" (text "success")) nothing)

;;; Code:

(defun scalpello-mestica-json-member-of (a_1 a_2)
  (cond
    ((and (consp a_2) (eq (car a_2) 'cell) (consp (nth 1 a_2)) (eq (car (nth 1 a_2)) 'cell) (consp (nth 1 (nth 1 a_2))) (eq (car (nth 1 (nth 1 a_2))) 'text))
      (let* ((s_3 a_1) (s_4 (nth 1 (nth 1 (nth 1 a_2)))) (s_5 (nth 2 (nth 1 a_2))) (s_6 (nth 2 a_2)))
        (if (scalpello-mestica-json--same? s_4 s_3)
          (list s_5)
          (scalpello-mestica-json-member-of s_3 s_6))))
    (t nil)))

(defun scalpello-mestica-json-field (a_9 a_10)
  (cond
    ((and (consp a_10) (eq (car a_10) 'cell) (consp (nth 1 a_10)) (eq (car (nth 1 a_10)) 'text))
      (let* ((s_11 a_9) (s_12 (nth 1 (nth 1 a_10))) (s_13 (nth 2 a_10)))
        (if (scalpello-mestica-json--same? s_12 "{")
          (scalpello-mestica-json-member-of s_11 s_13)
          nil)))
    (t nil)))

(defun scalpello-mestica-json-list-of (a_16)
  (cond
    ((and (consp a_16) (eq (car a_16) 'none)) (list nil))
    ((and (consp a_16) (eq (car a_16) 'cell))
      (let* ((s_17 (nth 1 a_16)) (s_18 (nth 2 a_16)))
        (scalpello-mestica-json--list-of/match962
          s_17
          s_18
          (list 'cell s_17 s_18)
          (scalpello-mestica-json-list-of s_18))))
    (t nil)))

(defun scalpello-mestica-json-items (a_20)
  (cond
    ((and (consp a_20) (eq (car a_20) 'cell) (consp (nth 1 a_20)) (eq (car (nth 1 a_20)) 'text))
      (let* ((s_21 (nth 1 (nth 1 a_20))) (s_22 (nth 2 a_20)))
        (if (scalpello-mestica-json--same? s_21 "[") (scalpello-mestica-json-list-of s_22) nil)))
    (t nil)))

(defun scalpello-mestica-json-string-of (a_24)
  (cond
    ((and (consp a_24) (eq (car a_24) 'text)) (let* ((s_25 (nth 1 a_24))) (list s_25)))
    (t nil)))

(defun scalpello-mestica-json-field-of (a_27 a_28)
  (cond
    ((null a_28) nil)
    ((consp a_28)
      (let* ((s_30 a_27) (s_31 (car a_28))) (scalpello-mestica-json-field s_30 s_31)))
    (t (error "bottega: field-of has no case for these arguments"))))

(defun scalpello-mestica-json-path-from (a_32 a_33)
  (cond
    ((null a_32) (let* ((s_34 a_33)) s_34))
    ((consp a_32)
      (let* ((s_35 (car a_32)) (s_36 (cdr a_32)) (s_37 a_33))
        (scalpello-mestica-json-path-from s_36 (scalpello-mestica-json-field-of s_35 s_37))))
    (t (error "bottega: path-from has no case for these arguments"))))

(defun scalpello-mestica-json-path (a_38 a_39)
  (let* ((s_40 a_38) (s_41 a_39)) (scalpello-mestica-json-path-from s_40 (list s_41))))

(defun scalpello-mestica-json-an-answer ()
  (list
    'cell
    (list 'text "{")
    (list
      'cell
      (list 'cell (list 'text "status") (list 'text "success"))
      (list
        'cell
        (list
          'cell
          (list 'text "data")
          (list
            'cell
            (list 'text "[")
            (list 'cell (list 'number 1) (list 'cell (list 'text "x") (list 'none)))))
        (list 'none)))))

(defun scalpello-mestica-json--same? (a_42 a_43)
  (let* ((s_44 a_42) (s_45 a_43))
    (scalpello-mestica-json--not (scalpello-mestica-json--distinct? s_44 s_45))))

(defun scalpello-mestica-json--list-of/match962 (a_46 _a_47 _a_48 a_49)
  (cond
    ((null a_49) nil)
    ((consp a_49) (let* ((s_53 a_46) (s_56 (car a_49))) (list (cons s_53 s_56))))
    (t (error "bottega: list-of/match962 has no case for these arguments"))))

(defun scalpello-mestica-json--distinct? (a b) (not (string= a b)))

(defun scalpello-mestica-json--not (a_59)
  (cond (a_59 nil) ((not a_59) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-mestica-json)
;;; scalpello-mestica-json.el ends here
