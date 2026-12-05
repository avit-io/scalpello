;;; scalpello-sdk-request.el --- compiled by bottega from request.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit request.rkt and compile it again with
;;   racket -l bottega/elisp -- request.rkt scalpello-sdk-request
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-sdk-request-ran-from (a_1)
  (cond
    ((and (consp a_1) (eq (car a_1) 'cell) (consp (nth 1 a_1)) (eq (car (nth 1 a_1)) 'number) (consp (nth 2 a_1)) (eq (car (nth 2 a_1)) 'cell) (consp (nth 1 (nth 2 a_1))) (eq (car (nth 1 (nth 2 a_1))) 'text) (consp (nth 2 (nth 2 a_1))) (eq (car (nth 2 (nth 2 a_1))) 'none))
      (let* ((s_2 (nth 1 (nth 1 a_1))) (s_3 (nth 1 (nth 1 (nth 2 a_1)))))
        (list (list 'ran s_2 s_3))))
    (t nil)))

(defun scalpello-sdk-request-texts-of (a_5)
  (cond
    ((and (consp a_5) (eq (car a_5) 'none)) (list nil))
    ((and (consp a_5) (eq (car a_5) 'cell) (consp (nth 1 a_5)) (eq (car (nth 1 a_5)) 'text))
      (let* ((s_6 (nth 1 (nth 1 a_5))) (s_7 (nth 2 a_5)))
        (scalpello-sdk-request--texts-of/match1168
          s_6
          s_7
          (list 'cell (list 'text s_6) s_7)
          (scalpello-sdk-request-texts-of s_7))))
    (t nil)))

(defun scalpello-sdk-request-parsed-with (a_9 a_10 a_11 a_12 a_13 a_14 a_15)
  (cond
    ((null a_10) nil)
    ((consp a_10)
      (let* ((s_22 a_9) (s_23 (car a_10)) (s_24 a_11) (s_25 a_12) (s_26 a_13) (s_27 a_14) (s_28 a_15))
        (list (list 'parsed s_22 s_23 s_24 s_25 s_26 s_27 s_28))))
    (t (error "bottega: parsed-with has no case for these arguments"))))

(defun scalpello-sdk-request-parsed-from (a_29)
  (cond
    ((and (consp a_29) (eq (car a_29) 'cell) (consp (nth 1 a_29)) (eq (car (nth 1 a_29)) 'text) (consp (nth 2 a_29)) (eq (car (nth 2 a_29)) 'cell) (consp (nth 2 (nth 2 a_29))) (eq (car (nth 2 (nth 2 a_29))) 'cell) (consp (nth 1 (nth 2 (nth 2 a_29)))) (eq (car (nth 1 (nth 2 (nth 2 a_29)))) 'text) (consp (nth 2 (nth 2 (nth 2 a_29)))) (eq (car (nth 2 (nth 2 (nth 2 a_29)))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 a_29))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 a_29))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_29))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_29))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_29)))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_29)))))) 'number) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29)))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29)))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29))))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29)))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29)))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29)))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29)))))))) 'none))
      (let* ((s_30 (nth 1 (nth 1 a_29))) (s_31 (nth 1 (nth 2 a_29))) (s_32 (nth 1 (nth 1 (nth 2 (nth 2 a_29))))) (s_33 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 a_29)))))) (s_34 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_29))))))) (s_35 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29)))))))) (s_36 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_29))))))))))
        (scalpello-sdk-request-parsed-with
          s_30
          (scalpello-sdk-request-texts-of s_31)
          s_32
          s_33
          s_34
          s_35
          s_36)))
    (t nil)))

(defun scalpello-sdk-request-text-of (a_38)
  (cond
    ((and (consp a_38) (eq (car a_38) 'text)) (let* ((s_39 (nth 1 a_38))) (list s_39)))
    (t nil)))

(defun scalpello-sdk-request-done-of (a_41) (let* ((s_42 a_41)) (list s_42)))

(defun scalpello-sdk-request-Parsed.body (a_43)
  (cond
    ((and (consp a_43) (eq (car a_43) 'parsed)) (let* ((s_50 (nth 7 a_43))) s_50))
    (t (error "bottega: Parsed.body has no case for these arguments"))))

(defun scalpello-sdk-request-Parsed.date (a_51)
  (cond
    ((and (consp a_51) (eq (car a_51) 'parsed)) (let* ((s_55 (nth 4 a_51))) s_55))
    (t (error "bottega: Parsed.date has no case for these arguments"))))

(defun scalpello-sdk-request-Parsed.from (a_59)
  (cond
    ((and (consp a_59) (eq (car a_59) 'parsed)) (let* ((s_60 (nth 1 a_59))) s_60))
    (t (error "bottega: Parsed.from has no case for these arguments"))))

(defun scalpello-sdk-request-Parsed.message-id (a_67)
  (cond
    ((and (consp a_67) (eq (car a_67) 'parsed)) (let* ((s_73 (nth 6 a_67))) s_73))
    (t (error "bottega: Parsed.message-id has no case for these arguments"))))

(defun scalpello-sdk-request-Parsed.subject (a_75)
  (cond
    ((and (consp a_75) (eq (car a_75) 'parsed)) (let* ((s_78 (nth 3 a_75))) s_78))
    (t (error "bottega: Parsed.subject has no case for these arguments"))))

(defun scalpello-sdk-request-Parsed.time (a_83)
  (cond
    ((and (consp a_83) (eq (car a_83) 'parsed)) (let* ((s_88 (nth 5 a_83))) s_88))
    (t (error "bottega: Parsed.time has no case for these arguments"))))

(defun scalpello-sdk-request-Parsed.to (a_91)
  (cond
    ((and (consp a_91) (eq (car a_91) 'parsed)) (let* ((s_93 (nth 2 a_91))) s_93))
    (t (error "bottega: Parsed.to has no case for these arguments"))))

(defun scalpello-sdk-request-Place.root (a_99)
  (cond
    ((and (consp a_99) (eq (car a_99) 'place)) (let* ((s_100 (nth 1 a_99))) s_100))
    (t (error "bottega: Place.root has no case for these arguments"))))

(defun scalpello-sdk-request-Place.steps (a_102)
  (cond
    ((and (consp a_102) (eq (car a_102) 'place)) (let* ((s_104 (nth 2 a_102))) s_104))
    (t (error "bottega: Place.steps has no case for these arguments"))))

(defun scalpello-sdk-request-Ran.code (a_105)
  (cond
    ((and (consp a_105) (eq (car a_105) 'ran)) (let* ((s_106 (nth 1 a_105))) s_106))
    (t (error "bottega: Ran.code has no case for these arguments"))))

(defun scalpello-sdk-request-Ran.output (a_108)
  (cond
    ((and (consp a_108) (eq (car a_108) 'ran)) (let* ((s_110 (nth 2 a_108))) s_110))
    (t (error "bottega: Ran.output has no case for these arguments"))))

(defun scalpello-sdk-request--texts-of/match1168 (a_111 _a_112 _a_113 a_114)
  (cond
    ((null a_114) nil)
    ((consp a_114) (let* ((s_118 a_111) (s_121 (car a_114))) (list (cons s_118 s_121))))
    (t (error "bottega: texts-of/match1168 has no case for these arguments"))))

(provide 'scalpello-sdk-request)
;;; scalpello-sdk-request.el ends here
