;;; scalpello-mestica-plan.el --- compiled by bottega from plan.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit plan.rkt and compile it again with
;;   racket -l bottega/elisp -- plan.rkt scalpello-mestica-plan
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   a-refusal-stops : (∀ ((B Type)) (Π ((r Request)) (Π ((ok? (→ Datum Bool))) (Π ((why String)) (Π ((k (→ Datum (Cmd B)))) (Π ((d Datum)) (Π ((rest (List Reply))) (→ (≡ (ok? d) false) (≡ (run (guard (ask r) ok? why k) (:: (gives d) rest)) (trace #:outcome (stopped why) #:asked (:: r nil) #:left rest))))))))))
;;   a-failure-stops : (∀ ((B Type)) (Π ((r Request)) (Π ((ok? (→ Datum Bool))) (Π ((why String)) (Π ((k (→ Datum (Cmd B)))) (Π ((because String)) (Π ((rest (List Reply))) (≡ (run (guard (ask r) ok? why k) (:: (refuses because) rest)) (trace #:outcome (stopped because) #:asked (:: r nil) #:left rest)))))))))
;;   waits : (≡ (Trace.outcome (run a-request nil)) pending)
;;   recovered : (≡ (Trace.outcome (run (recover (the (Cmd Datum) (fail "no")) (λ (why) (ret (text why)))) nil)) (done (text "no")))

;;; Code:

(defun scalpello-mestica-plan-as (a_1 a_2)
  (let* ((s_5 a_1) (s_6 a_2)) (list 'bind s_6 (lambda (a_7) (list 'ret (funcall s_5 a_7))))))

(defun scalpello-mestica-plan-then (a_8 a_9)
  (let* ((s_12 a_8) (s_13 a_9)) (list 'bind s_12 (lambda (_x_14) s_13))))

(defun scalpello-mestica-plan-worded (a_15)
  (let* ((s_16 a_15))
    (list 'bind s_16 (lambda (d_17) (scalpello-mestica-plan--worded/match994 s_16 d_17 d_17)))))

(defun scalpello-mestica-plan-guard (a_18 a_19 a_20 a_21)
  (let* ((s_24 a_18) (s_25 a_19) (s_26 a_20) (s_27 a_21))
    (list
      'bind
      s_24
      (lambda (a_28) (if (funcall s_25 a_28) (funcall s_27 a_28) (list 'fail s_26))))))

(defun scalpello-mestica-plan-asked-first (a_29 a_30)
  (let* ((s_32 a_29) (s_33 a_30))
    (list
      'trace
      (scalpello-mestica-plan-Trace.outcome s_33)
      (cons s_32 (scalpello-mestica-plan-Trace.asked s_33))
      (scalpello-mestica-plan-Trace.left s_33))))

(defun scalpello-mestica-plan-follow (a_34 a_35 a_36 a_37 a_38)
  (cond
    ((eql a_34 0) (let* ((s_42 a_36)) (list 'trace (list 'pending) nil s_42)))
    ((and (> a_34 0) (consp a_35) (eq (car a_35) 'ret))
      (let* ((s_48 (nth 1 a_35)) (s_49 a_36) (s_50 a_37)) (funcall (funcall s_50 s_48) s_49)))
    ((and (> a_34 0) (consp a_35) (eq (car a_35) 'fail))
      (let* ((s_55 (nth 1 a_35)) (s_56 a_36) (s_58 a_38)) (funcall (funcall s_58 s_55) s_56)))
    ((and (> a_34 0) (consp a_35) (eq (car a_35) 'ask) (null a_36))
      (let* ((s_61 (nth 1 a_35))) (list 'trace (list 'pending) (cons s_61 nil) nil)))
    ((and (> a_34 0) (consp a_35) (eq (car a_35) 'ask) (consp a_36) (consp (car a_36)) (eq (car (car a_36)) 'gives))
      (let* ((s_66 (nth 1 a_35)) (s_67 (nth 1 (car a_36))) (s_68 (cdr a_36)) (s_69 a_37))
        (scalpello-mestica-plan-asked-first s_66 (funcall (funcall s_69 s_67) s_68))))
    ((and (> a_34 0) (consp a_35) (eq (car a_35) 'ask) (consp a_36) (consp (car a_36)) (eq (car (car a_36)) 'refuses))
      (let* ((s_73 (nth 1 a_35)) (s_74 (nth 1 (car a_36))) (s_75 (cdr a_36)) (s_77 a_38))
        (scalpello-mestica-plan-asked-first s_73 (funcall (funcall s_77 s_74) s_75))))
    ((and (> a_34 0) (consp a_35) (eq (car a_35) 'bind))
      (let* ((s_80 (1- a_34)) (s_82 (nth 1 a_35)) (s_83 (nth 2 a_35)) (s_84 a_36) (s_85 a_37) (s_86 a_38))
        (scalpello-mestica-plan-follow
          s_80
          s_82
          s_84
          (lambda (a_87)
            (lambda (more_88)
              (scalpello-mestica-plan-follow s_80 (funcall s_83 a_87) more_88 s_85 s_86)))
          s_86)))
    ((and (> a_34 0) (consp a_35) (eq (car a_35) 'recover))
      (let* ((s_91 (1- a_34)) (s_92 (nth 1 a_35)) (s_93 (nth 2 a_35)) (s_94 a_36) (s_95 a_37) (s_96 a_38))
        (scalpello-mestica-plan-follow
          s_91
          s_92
          s_94
          s_95
          (lambda (why_97)
            (lambda (more_98)
              (scalpello-mestica-plan-follow s_91 (funcall s_93 why_97) more_98 s_95 s_96))))))
    (t (error "bottega: follow has no case for these arguments"))))

(defun scalpello-mestica-plan-finished (a_99 a_100)
  (let* ((s_102 a_99) (s_103 a_100)) (list 'trace (list 'done s_102) nil s_103)))

(defun scalpello-mestica-plan-halted (a_104 a_105)
  (let* ((s_107 a_104) (s_108 a_105)) (list 'trace (list 'stopped s_107) nil s_108)))

(defun scalpello-mestica-plan-run (a_109 a_110)
  (let* ((s_112 a_109) (s_113 a_110))
    (scalpello-mestica-plan-follow
      1000
      s_112
      s_113
      (lambda (a_114) (lambda (a_115) (scalpello-mestica-plan-finished a_114 a_115)))
      (lambda (a_116) (lambda (a_117) (scalpello-mestica-plan-halted a_116 a_117))))))

(defun scalpello-mestica-plan-a-request ()
  (list 'ask (list 'call "files/read" (cons (list 'text "notes") nil))))

(defun scalpello-mestica-plan-Trace.asked (a_118)
  (cond
    ((and (consp a_118) (eq (car a_118) 'trace)) (let* ((s_121 (nth 2 a_118))) s_121))
    (t (error "bottega: Trace.asked has no case for these arguments"))))

(defun scalpello-mestica-plan-Trace.left (a_123)
  (cond
    ((and (consp a_123) (eq (car a_123) 'trace)) (let* ((s_127 (nth 3 a_123))) s_127))
    (t (error "bottega: Trace.left has no case for these arguments"))))

(defun scalpello-mestica-plan-Trace.outcome (a_128)
  (cond
    ((and (consp a_128) (eq (car a_128) 'trace)) (let* ((s_130 (nth 1 a_128))) s_130))
    (t (error "bottega: Trace.outcome has no case for these arguments"))))

(defun scalpello-mestica-plan--worded/match994 (_a_133 _a_134 a_135)
  (cond
    ((and (consp a_135) (eq (car a_135) 'text))
      (let* ((s_138 (nth 1 a_135))) (list 'ret s_138)))
    (t (list 'fail "an answer in words was expected"))))

(provide 'scalpello-mestica-plan)
;;; scalpello-mestica-plan.el ends here
