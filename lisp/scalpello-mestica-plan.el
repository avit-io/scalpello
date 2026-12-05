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

(defun scalpello-mestica-plan-guard (a_15 a_16 a_17 a_18)
  (let* ((s_21 a_15) (s_22 a_16) (s_23 a_17) (s_24 a_18))
    (list
      'bind
      s_21
      (lambda (a_25) (if (funcall s_22 a_25) (funcall s_24 a_25) (list 'fail s_23))))))

(defun scalpello-mestica-plan-asked-first (a_26 a_27)
  (let* ((s_29 a_26) (s_30 a_27))
    (list
      'trace
      (scalpello-mestica-plan-Trace.outcome s_30)
      (cons s_29 (scalpello-mestica-plan-Trace.asked s_30))
      (scalpello-mestica-plan-Trace.left s_30))))

(defun scalpello-mestica-plan-follow (a_31 a_32 a_33 a_34 a_35)
  (cond
    ((eql a_31 0) (let* ((s_39 a_33)) (list 'trace (list 'pending) nil s_39)))
    ((and (> a_31 0) (consp a_32) (eq (car a_32) 'ret))
      (let* ((s_45 (nth 1 a_32)) (s_46 a_33) (s_47 a_34)) (funcall (funcall s_47 s_45) s_46)))
    ((and (> a_31 0) (consp a_32) (eq (car a_32) 'fail))
      (let* ((s_52 (nth 1 a_32)) (s_53 a_33) (s_55 a_35)) (funcall (funcall s_55 s_52) s_53)))
    ((and (> a_31 0) (consp a_32) (eq (car a_32) 'ask) (null a_33))
      (let* ((s_58 (nth 1 a_32))) (list 'trace (list 'pending) (cons s_58 nil) nil)))
    ((and (> a_31 0) (consp a_32) (eq (car a_32) 'ask) (consp a_33) (consp (car a_33)) (eq (car (car a_33)) 'gives))
      (let* ((s_63 (nth 1 a_32)) (s_64 (nth 1 (car a_33))) (s_65 (cdr a_33)) (s_66 a_34))
        (scalpello-mestica-plan-asked-first s_63 (funcall (funcall s_66 s_64) s_65))))
    ((and (> a_31 0) (consp a_32) (eq (car a_32) 'ask) (consp a_33) (consp (car a_33)) (eq (car (car a_33)) 'refuses))
      (let* ((s_70 (nth 1 a_32)) (s_71 (nth 1 (car a_33))) (s_72 (cdr a_33)) (s_74 a_35))
        (scalpello-mestica-plan-asked-first s_70 (funcall (funcall s_74 s_71) s_72))))
    ((and (> a_31 0) (consp a_32) (eq (car a_32) 'bind))
      (let* ((s_77 (1- a_31)) (s_79 (nth 1 a_32)) (s_80 (nth 2 a_32)) (s_81 a_33) (s_82 a_34) (s_83 a_35))
        (scalpello-mestica-plan-follow
          s_77
          s_79
          s_81
          (lambda (a_84)
            (lambda (more_85)
              (scalpello-mestica-plan-follow s_77 (funcall s_80 a_84) more_85 s_82 s_83)))
          s_83)))
    ((and (> a_31 0) (consp a_32) (eq (car a_32) 'recover))
      (let* ((s_88 (1- a_31)) (s_89 (nth 1 a_32)) (s_90 (nth 2 a_32)) (s_91 a_33) (s_92 a_34) (s_93 a_35))
        (scalpello-mestica-plan-follow
          s_88
          s_89
          s_91
          s_92
          (lambda (why_94)
            (lambda (more_95)
              (scalpello-mestica-plan-follow s_88 (funcall s_90 why_94) more_95 s_92 s_93))))))
    (t (error "bottega: follow has no case for these arguments"))))

(defun scalpello-mestica-plan-finished (a_96 a_97)
  (let* ((s_99 a_96) (s_100 a_97)) (list 'trace (list 'done s_99) nil s_100)))

(defun scalpello-mestica-plan-halted (a_101 a_102)
  (let* ((s_104 a_101) (s_105 a_102)) (list 'trace (list 'stopped s_104) nil s_105)))

(defun scalpello-mestica-plan-run (a_106 a_107)
  (let* ((s_109 a_106) (s_110 a_107))
    (scalpello-mestica-plan-follow
      1000
      s_109
      s_110
      (lambda (a_111) (lambda (a_112) (scalpello-mestica-plan-finished a_111 a_112)))
      (lambda (a_113) (lambda (a_114) (scalpello-mestica-plan-halted a_113 a_114))))))

(defun scalpello-mestica-plan-a-request ()
  (list 'ask (list 'call "files/read" (cons (list 'text "notes") nil))))

(defun scalpello-mestica-plan-Trace.asked (a_115)
  (cond
    ((and (consp a_115) (eq (car a_115) 'trace)) (let* ((s_118 (nth 2 a_115))) s_118))
    (t (error "bottega: Trace.asked has no case for these arguments"))))

(defun scalpello-mestica-plan-Trace.left (a_120)
  (cond
    ((and (consp a_120) (eq (car a_120) 'trace)) (let* ((s_124 (nth 3 a_120))) s_124))
    (t (error "bottega: Trace.left has no case for these arguments"))))

(defun scalpello-mestica-plan-Trace.outcome (a_125)
  (cond
    ((and (consp a_125) (eq (car a_125) 'trace)) (let* ((s_127 (nth 1 a_125))) s_127))
    (t (error "bottega: Trace.outcome has no case for these arguments"))))

(provide 'scalpello-mestica-plan)
;;; scalpello-mestica-plan.el ends here
