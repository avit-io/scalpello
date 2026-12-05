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
    (list 'bind s_16 (lambda (d_17) (scalpello-mestica-plan--worded/match1457 s_16 d_17 d_17)))))

(defun scalpello-mestica-plan-read-as (a_18 a_19 a_20)
  (let* ((s_22 a_18) (s_23 a_19) (s_24 a_20))
    (list
      'bind
      s_24
      (lambda (d_25)
        (scalpello-mestica-plan--read-as/match1502 s_22 s_23 s_24 d_25 (funcall s_22 d_25))))))

(defun scalpello-mestica-plan-each (a_26)
  (cond
    ((null a_26) (list 'ret nil))
    ((consp a_26)
      (let* ((s_29 (car a_26)) (s_30 (cdr a_26)))
        (list
          'bind
          s_29
          (lambda (a_31)
            (scalpello-mestica-plan-as
              (lambda (more_32) (cons a_31 more_32))
              (scalpello-mestica-plan-each s_30))))))
    (t (error "bottega: each has no case for these arguments"))))

(defun scalpello-mestica-plan-guard (a_33 a_34 a_35 a_36)
  (let* ((s_39 a_33) (s_40 a_34) (s_41 a_35) (s_42 a_36))
    (list
      'bind
      s_39
      (lambda (a_43) (if (funcall s_40 a_43) (funcall s_42 a_43) (list 'fail s_41))))))

(defun scalpello-mestica-plan-asked-first (a_44 a_45)
  (let* ((s_47 a_44) (s_48 a_45))
    (list
      'trace
      (scalpello-mestica-plan-Trace.outcome s_48)
      (cons s_47 (scalpello-mestica-plan-Trace.asked s_48))
      (scalpello-mestica-plan-Trace.left s_48))))

(defun scalpello-mestica-plan-follow (a_49 a_50 a_51 a_52 a_53)
  (cond
    ((eql a_49 0) (let* ((s_57 a_51)) (list 'trace (list 'pending) nil s_57)))
    ((and (> a_49 0) (consp a_50) (eq (car a_50) 'ret))
      (let* ((s_63 (nth 1 a_50)) (s_64 a_51) (s_65 a_52)) (funcall (funcall s_65 s_63) s_64)))
    ((and (> a_49 0) (consp a_50) (eq (car a_50) 'fail))
      (let* ((s_70 (nth 1 a_50)) (s_71 a_51) (s_73 a_53)) (funcall (funcall s_73 s_70) s_71)))
    ((and (> a_49 0) (consp a_50) (eq (car a_50) 'ask) (null a_51))
      (let* ((s_76 (nth 1 a_50))) (list 'trace (list 'pending) (cons s_76 nil) nil)))
    ((and (> a_49 0) (consp a_50) (eq (car a_50) 'ask) (consp a_51) (consp (car a_51)) (eq (car (car a_51)) 'gives))
      (let* ((s_81 (nth 1 a_50)) (s_82 (nth 1 (car a_51))) (s_83 (cdr a_51)) (s_84 a_52))
        (scalpello-mestica-plan-asked-first s_81 (funcall (funcall s_84 s_82) s_83))))
    ((and (> a_49 0) (consp a_50) (eq (car a_50) 'ask) (consp a_51) (consp (car a_51)) (eq (car (car a_51)) 'refuses))
      (let* ((s_88 (nth 1 a_50)) (s_89 (nth 1 (car a_51))) (s_90 (cdr a_51)) (s_92 a_53))
        (scalpello-mestica-plan-asked-first s_88 (funcall (funcall s_92 s_89) s_90))))
    ((and (> a_49 0) (consp a_50) (eq (car a_50) 'bind))
      (let* ((s_95 (1- a_49)) (s_97 (nth 1 a_50)) (s_98 (nth 2 a_50)) (s_99 a_51) (s_100 a_52) (s_101 a_53))
        (scalpello-mestica-plan-follow
          s_95
          s_97
          s_99
          (lambda (a_102)
            (lambda (more_103)
              (scalpello-mestica-plan-follow s_95 (funcall s_98 a_102) more_103 s_100 s_101)))
          s_101)))
    ((and (> a_49 0) (consp a_50) (eq (car a_50) 'recover))
      (let* ((s_106 (1- a_49)) (s_107 (nth 1 a_50)) (s_108 (nth 2 a_50)) (s_109 a_51) (s_110 a_52) (s_111 a_53))
        (scalpello-mestica-plan-follow
          s_106
          s_107
          s_109
          s_110
          (lambda (why_112)
            (lambda (more_113)
              (scalpello-mestica-plan-follow s_106 (funcall s_108 why_112) more_113 s_110 s_111))))))
    ((and (> a_49 0) (consp a_50) (eq (car a_50) 'at-once))
      (let* ((s_115 (1- a_49)) (s_117 (nth 1 a_50)) (s_118 a_51) (s_119 a_52) (s_120 a_53))
        (scalpello-mestica-plan-follow
          s_115
          (scalpello-mestica-plan-each s_117)
          s_118
          s_119
          s_120)))
    (t (error "bottega: follow has no case for these arguments"))))

(defun scalpello-mestica-plan-finished (a_121 a_122)
  (let* ((s_124 a_121) (s_125 a_122)) (list 'trace (list 'done s_124) nil s_125)))

(defun scalpello-mestica-plan-halted (a_126 a_127)
  (let* ((s_129 a_126) (s_130 a_127)) (list 'trace (list 'stopped s_129) nil s_130)))

(defun scalpello-mestica-plan-run (a_131 a_132)
  (let* ((s_134 a_131) (s_135 a_132))
    (scalpello-mestica-plan-follow
      1000
      s_134
      s_135
      (lambda (a_136) (lambda (a_137) (scalpello-mestica-plan-finished a_136 a_137)))
      (lambda (a_138) (lambda (a_139) (scalpello-mestica-plan-halted a_138 a_139))))))

(defun scalpello-mestica-plan-a-request ()
  (list 'ask (list 'call "files/read" (cons (list 'text "notes") nil))))

(defun scalpello-mestica-plan-Trace.asked (a_140)
  (cond
    ((and (consp a_140) (eq (car a_140) 'trace)) (let* ((s_143 (nth 2 a_140))) s_143))
    (t (error "bottega: Trace.asked has no case for these arguments"))))

(defun scalpello-mestica-plan-Trace.left (a_145)
  (cond
    ((and (consp a_145) (eq (car a_145) 'trace)) (let* ((s_149 (nth 3 a_145))) s_149))
    (t (error "bottega: Trace.left has no case for these arguments"))))

(defun scalpello-mestica-plan-Trace.outcome (a_150)
  (cond
    ((and (consp a_150) (eq (car a_150) 'trace)) (let* ((s_152 (nth 1 a_150))) s_152))
    (t (error "bottega: Trace.outcome has no case for these arguments"))))

(defun scalpello-mestica-plan--worded/match1457 (_a_155 _a_156 a_157)
  (cond
    ((and (consp a_157) (eq (car a_157) 'text))
      (let* ((s_160 (nth 1 a_157))) (list 'ret s_160)))
    (t (list 'fail "an answer in words was expected"))))

(defun scalpello-mestica-plan--read-as/match1502 (_a_164 a_165 _a_166 _a_167 a_168)
  (cond
    ((null a_168)
      (let* ((s_171 a_165))
        (list 'fail (scalpello-mestica-plan--concat "the answer is not " s_171))))
    ((consp a_168) (let* ((s_179 (car a_168))) (list 'ret s_179)))
    (t (error "bottega: read-as/match1502 has no case for these arguments"))))

(defun scalpello-mestica-plan--concat (a b) (concat a b))

(provide 'scalpello-mestica-plan)
;;; scalpello-mestica-plan.el ends here
