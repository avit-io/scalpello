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

(defun scalpello-mestica-emacs-fetched (a_41 a_42)
  (let* ((s_43 a_41) (s_44 a_42))
    (scalpello-mestica-emacs--read-as
      (lambda (a_45) (scalpello-mestica-emacs--text-of a_45))
      "a body"
      (list 'ask (list 'get-url s_43 s_44)))))

(defun scalpello-mestica-emacs-number-of (a_46)
  (cond
    ((and (consp a_46) (eq (car a_46) 'number)) (let* ((s_47 (nth 1 a_46))) (list s_47)))
    (t nil)))

(defun scalpello-mestica-emacs-now-seconds ()
  (scalpello-mestica-emacs--read-as
    (lambda (a_49) (scalpello-mestica-emacs-number-of a_49))
    "a time"
    (list 'ask (list 'clock))))

(defun scalpello-mestica-emacs-json-in (a_50)
  (let* ((s_51 a_50)) (list 'ask (list 'parse-json s_51))))

(defun scalpello-mestica-emacs-matched (a_52 a_53)
  (let* ((s_54 a_52) (s_55 a_53))
    (scalpello-mestica-emacs--as
      (lambda (a_56) (scalpello-mestica-emacs--text-of a_56))
      (list 'ask (list 'match-regexp s_54 s_55)))))

(defun scalpello-mestica-emacs-sorted (a_57)
  (let* ((s_58 a_57))
    (scalpello-mestica-emacs--read-as
      (lambda (a_59) (scalpello-mestica-emacs--texts-of a_59))
      "a list of texts"
      (list 'ask (list 'sort-texts s_58)))))

(defun scalpello-mestica-emacs--texts-of (a_60)
  (cond
    ((and (consp a_60) (eq (car a_60) 'none)) (list nil))
    ((and (consp a_60) (eq (car a_60) 'cell) (consp (nth 1 a_60)) (eq (car (nth 1 a_60)) 'text))
      (let* ((s_61 (nth 1 (nth 1 a_60))) (s_62 (nth 2 a_60)))
        (scalpello-mestica-emacs--texts-of/match1173
          s_61
          s_62
          (list 'cell (list 'text s_61) s_62)
          (scalpello-mestica-emacs--texts-of s_62))))
    (t nil)))

(defun scalpello-mestica-emacs--read-as (a_64 a_65 a_66)
  (let* ((s_68 a_64) (s_69 a_65) (s_70 a_66))
    (list
      'bind
      s_70
      (lambda (d_71)
        (scalpello-mestica-emacs--read-as/match1488 s_68 s_69 s_70 d_71 (funcall s_68 d_71))))))

(defun scalpello-mestica-emacs--text-of (a_72)
  (cond
    ((and (consp a_72) (eq (car a_72) 'text)) (let* ((s_73 (nth 1 a_72))) (list s_73)))
    (t nil)))

(defun scalpello-mestica-emacs--ran-from (a_75)
  (cond
    ((and (consp a_75) (eq (car a_75) 'cell) (consp (nth 1 a_75)) (eq (car (nth 1 a_75)) 'number) (consp (nth 2 a_75)) (eq (car (nth 2 a_75)) 'cell) (consp (nth 1 (nth 2 a_75))) (eq (car (nth 1 (nth 2 a_75))) 'text) (consp (nth 2 (nth 2 a_75))) (eq (car (nth 2 (nth 2 a_75))) 'none))
      (let* ((s_76 (nth 1 (nth 1 a_75))) (s_77 (nth 1 (nth 1 (nth 2 a_75)))))
        (list (list 'ran s_76 s_77))))
    (t nil)))

(defun scalpello-mestica-emacs--parsed-from (a_79)
  (cond
    ((and (consp a_79) (eq (car a_79) 'cell) (consp (nth 1 a_79)) (eq (car (nth 1 a_79)) 'text) (consp (nth 2 a_79)) (eq (car (nth 2 a_79)) 'cell) (consp (nth 2 (nth 2 a_79))) (eq (car (nth 2 (nth 2 a_79))) 'cell) (consp (nth 1 (nth 2 (nth 2 a_79)))) (eq (car (nth 1 (nth 2 (nth 2 a_79)))) 'text) (consp (nth 2 (nth 2 (nth 2 a_79)))) (eq (car (nth 2 (nth 2 (nth 2 a_79)))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 a_79))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 a_79))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_79))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_79))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_79)))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_79)))))) 'number) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79)))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79)))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79))))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79)))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79)))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79)))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79)))))))) 'none))
      (let* ((s_80 (nth 1 (nth 1 a_79))) (s_81 (nth 1 (nth 2 a_79))) (s_82 (nth 1 (nth 1 (nth 2 (nth 2 a_79))))) (s_83 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 a_79)))))) (s_84 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_79))))))) (s_85 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79)))))))) (s_86 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_79))))))))))
        (scalpello-mestica-emacs--parsed-with
          s_80
          (scalpello-mestica-emacs--texts-of s_81)
          s_82
          s_83
          s_84
          s_85
          s_86)))
    (t nil)))

(defun scalpello-mestica-emacs--as (a_88 a_89)
  (let* ((s_92 a_88) (s_93 a_89))
    (list 'bind s_93 (lambda (a_94) (list 'ret (funcall s_92 a_94))))))

(defun scalpello-mestica-emacs--texts-of/match1173 (a_95 _a_96 _a_97 a_98)
  (cond
    ((null a_98) nil)
    ((consp a_98) (let* ((s_102 a_95) (s_105 (car a_98))) (list (cons s_102 s_105))))
    (t (error "bottega: texts-of/match1173 has no case for these arguments"))))

(defun scalpello-mestica-emacs--read-as/match1488 (_a_106 a_107 _a_108 _a_109 a_110)
  (cond
    ((null a_110)
      (let* ((s_113 a_107))
        (list 'fail (scalpello-mestica-emacs--concat "the answer is not " s_113))))
    ((consp a_110) (let* ((s_121 (car a_110))) (list 'ret s_121)))
    (t (error "bottega: read-as/match1488 has no case for these arguments"))))

(defun scalpello-mestica-emacs--parsed-with (a_122 a_123 a_124 a_125 a_126 a_127 a_128)
  (cond
    ((null a_123) nil)
    ((consp a_123)
      (let* ((s_135 a_122) (s_136 (car a_123)) (s_137 a_124) (s_138 a_125) (s_139 a_126) (s_140 a_127) (s_141 a_128))
        (list (list 'parsed s_135 s_136 s_137 s_138 s_139 s_140 s_141))))
    (t (error "bottega: parsed-with has no case for these arguments"))))

(defun scalpello-mestica-emacs--concat (a b) (concat a b))

(provide 'scalpello-mestica-emacs)
;;; scalpello-mestica-emacs.el ends here
