;;; scalpello-mestica-emacs.el --- compiled by bottega from emacs.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit emacs.rkt and compile it again with
;;   racket -l bottega/elisp -- emacs.rkt scalpello-mestica-emacs
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-mestica-emacs-names-in (a_1)
  (let* ((s_2 a_1))
    (scalpello-mestica-emacs--read-as
      (lambda (a_3) (scalpello-mestica-emacs--texts-of a_3))
      "a list of names"
      (list 'ask (list 'list-files s_2)))))

(defun scalpello-mestica-emacs-text-in (a_4)
  (let* ((s_5 a_4))
    (scalpello-mestica-emacs--read-as
      (lambda (a_6) (scalpello-mestica-emacs--text-of a_6))
      "a text"
      (list 'ask (list 'read-file s_5)))))

(defun scalpello-mestica-emacs-written (a_7 a_8)
  (let* ((s_9 a_7) (s_10 a_8)) (list 'ask (list 'write-file s_9 s_10))))

(defun scalpello-mestica-emacs-moved (a_11 a_12 a_13)
  (let* ((s_14 a_11) (s_15 a_12) (s_16 a_13)) (list 'ask (list 'move-file s_14 s_15 s_16))))

(defun scalpello-mestica-emacs-edited (a_17)
  (let* ((s_18 a_17)) (list 'ask (list 'edit-file s_18))))

(defun scalpello-mestica-emacs-a-fresh-name ()
  (scalpello-mestica-emacs--read-as
    (lambda (a_19) (scalpello-mestica-emacs--text-of a_19))
    "a name"
    (list 'ask (list 'fresh-name))))

(defun scalpello-mestica-emacs-running (a_20 a_21)
  (let* ((s_22 a_20) (s_23 a_21))
    (scalpello-mestica-emacs--read-as
      (lambda (a_24) (scalpello-mestica-emacs--ran-from a_24))
      "the end of a process"
      (list 'ask (list 'run-process s_22 s_23)))))

(defun scalpello-mestica-emacs-letter-in (a_25)
  (let* ((s_26 a_25))
    (scalpello-mestica-emacs--read-as
      (lambda (a_27) (scalpello-mestica-emacs--parsed-from a_27))
      "a letter"
      (list 'ask (list 'parse-letter s_26)))))

(defun scalpello-mestica-emacs-composed (a_28 a_29 a_30 a_31 a_32)
  (let* ((s_33 a_28) (s_34 a_29) (s_35 a_30) (s_36 a_31) (s_37 a_32))
    (scalpello-mestica-emacs--read-as
      (lambda (a_38) (scalpello-mestica-emacs--text-of a_38))
      "a letter"
      (list 'ask (list 'compose-letter s_33 s_34 s_35 s_36 s_37)))))

(defun scalpello-mestica-emacs-posted (a_39)
  (let* ((s_40 a_39)) (list 'ask (list 'send-letter s_40))))

(defun scalpello-mestica-emacs--texts-of (a_41)
  (cond
    ((and (consp a_41) (eq (car a_41) 'none)) (list nil))
    ((and (consp a_41) (eq (car a_41) 'cell) (consp (nth 1 a_41)) (eq (car (nth 1 a_41)) 'text))
      (let* ((s_42 (nth 1 (nth 1 a_41))) (s_43 (nth 2 a_41)))
        (scalpello-mestica-emacs--texts-of/match1168
          s_42
          s_43
          (list 'cell (list 'text s_42) s_43)
          (scalpello-mestica-emacs--texts-of s_43))))
    (t nil)))

(defun scalpello-mestica-emacs--read-as (a_45 a_46 a_47)
  (let* ((s_49 a_45) (s_50 a_46) (s_51 a_47))
    (list
      'bind
      s_51
      (lambda (d_52)
        (scalpello-mestica-emacs--read-as/match1470 s_49 s_50 s_51 d_52 (funcall s_49 d_52))))))

(defun scalpello-mestica-emacs--text-of (a_53)
  (cond
    ((and (consp a_53) (eq (car a_53) 'text)) (let* ((s_54 (nth 1 a_53))) (list s_54)))
    (t nil)))

(defun scalpello-mestica-emacs--ran-from (a_56)
  (cond
    ((and (consp a_56) (eq (car a_56) 'cell) (consp (nth 1 a_56)) (eq (car (nth 1 a_56)) 'number) (consp (nth 2 a_56)) (eq (car (nth 2 a_56)) 'cell) (consp (nth 1 (nth 2 a_56))) (eq (car (nth 1 (nth 2 a_56))) 'text) (consp (nth 2 (nth 2 a_56))) (eq (car (nth 2 (nth 2 a_56))) 'none))
      (let* ((s_57 (nth 1 (nth 1 a_56))) (s_58 (nth 1 (nth 1 (nth 2 a_56)))))
        (list (list 'ran s_57 s_58))))
    (t nil)))

(defun scalpello-mestica-emacs--parsed-from (a_60)
  (cond
    ((and (consp a_60) (eq (car a_60) 'cell) (consp (nth 1 a_60)) (eq (car (nth 1 a_60)) 'text) (consp (nth 2 a_60)) (eq (car (nth 2 a_60)) 'cell) (consp (nth 2 (nth 2 a_60))) (eq (car (nth 2 (nth 2 a_60))) 'cell) (consp (nth 1 (nth 2 (nth 2 a_60)))) (eq (car (nth 1 (nth 2 (nth 2 a_60)))) 'text) (consp (nth 2 (nth 2 (nth 2 a_60)))) (eq (car (nth 2 (nth 2 (nth 2 a_60)))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 a_60))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 a_60))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_60))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_60))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_60)))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_60)))))) 'number) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60)))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60)))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60))))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60)))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60)))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60)))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60)))))))) 'none))
      (let* ((s_61 (nth 1 (nth 1 a_60))) (s_62 (nth 1 (nth 2 a_60))) (s_63 (nth 1 (nth 1 (nth 2 (nth 2 a_60))))) (s_64 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 a_60)))))) (s_65 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_60))))))) (s_66 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60)))))))) (s_67 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_60))))))))))
        (scalpello-mestica-emacs--parsed-with
          s_61
          (scalpello-mestica-emacs--texts-of s_62)
          s_63
          s_64
          s_65
          s_66
          s_67)))
    (t nil)))

(defun scalpello-mestica-emacs--texts-of/match1168 (a_69 _a_70 _a_71 a_72)
  (cond
    ((null a_72) nil)
    ((consp a_72) (let* ((s_76 a_69) (s_79 (car a_72))) (list (cons s_76 s_79))))
    (t (error "bottega: texts-of/match1168 has no case for these arguments"))))

(defun scalpello-mestica-emacs--read-as/match1470 (_a_80 a_81 _a_82 _a_83 a_84)
  (cond
    ((null a_84)
      (let* ((s_87 a_81))
        (list 'fail (scalpello-mestica-emacs--concat "the answer is not " s_87))))
    ((consp a_84) (let* ((s_95 (car a_84))) (list 'ret s_95)))
    (t (error "bottega: read-as/match1470 has no case for these arguments"))))

(defun scalpello-mestica-emacs--parsed-with (a_96 a_97 a_98 a_99 a_100 a_101 a_102)
  (cond
    ((null a_97) nil)
    ((consp a_97)
      (let* ((s_109 a_96) (s_110 (car a_97)) (s_111 a_98) (s_112 a_99) (s_113 a_100) (s_114 a_101) (s_115 a_102))
        (list (list 'parsed s_109 s_110 s_111 s_112 s_113 s_114 s_115))))
    (t (error "bottega: parsed-with has no case for these arguments"))))

(defun scalpello-mestica-emacs--concat (a b) (concat a b))

(provide 'scalpello-mestica-emacs)
;;; scalpello-mestica-emacs.el ends here
