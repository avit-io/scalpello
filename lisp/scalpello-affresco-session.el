;;; scalpello-affresco-session.el --- compiled by bottega from session.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit session.rkt and compile it again with
;;   racket -l bottega/elisp -- session.rkt scalpello-affresco-session
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-affresco-session-with-answer (a_1 a_2 a_3 a_4)
  (cond
    ((null a_4) (let* ((s_8 a_2)) (list 'turn s_8 nil)))
    ((consp a_4)
      (let* ((s_12 a_1) (s_13 a_2) (s_14 a_3) (s_15 (car a_4)))
        (list
          'turn
          (list
            'run
            (scalpello-affresco-session--Step.model
              (scalpello-affresco-session--app-answer
                s_12
                (scalpello-affresco-session-Run.model s_13)
                s_14
                s_15))
            (scalpello-affresco-session-Run.said s_13))
          (scalpello-affresco-session--Step.requests
            (scalpello-affresco-session--app-answer
              s_12
              (scalpello-affresco-session-Run.model s_13)
              s_14
              s_15)))))
    (t (error "bottega: with-answer has no case for these arguments"))))

(defun scalpello-affresco-session-one-turn (a_16 a_17 a_18 a_19)
  (cond
    ((and (consp a_19) (eq (car a_19) 'say))
      (let* ((s_24 a_18) (s_25 (nth 1 a_19)))
        (list
          'turn
          (list
            'run
            (scalpello-affresco-session-Run.model s_24)
            (cons s_25 (scalpello-affresco-session-Run.said s_24)))
          nil)))
    ((and (consp a_19) (eq (car a_19) 'call))
      (let* ((s_28 a_16) (s_29 a_17) (s_30 a_18) (s_31 (nth 1 a_19)) (s_32 (nth 2 a_19)) (s_33 (nth 3 a_19)))
        (scalpello-affresco-session-with-answer
          s_28
          s_30
          s_31
          (funcall s_29 (list 'call s_31 s_32 s_33)))))
    ((and (consp a_19) (eq (car a_19) 'ask))
      (let* ((s_36 a_16) (s_37 a_17) (s_38 a_18) (s_39 (nth 1 a_19)) (s_40 (nth 2 a_19)) (s_41 (nth 3 a_19)))
        (scalpello-affresco-session-with-answer
          s_36
          s_38
          s_39
          (funcall s_37 (list 'ask s_39 s_40 s_41)))))
    (t (error "bottega: one-turn has no case for these arguments"))))

(defun scalpello-affresco-session-drain (a_42 a_43 a_44 a_45 a_46)
  (cond
    ((eql a_42 0) (let* ((s_51 a_45)) s_51))
    ((and (> a_42 0) (null a_46)) (let* ((s_58 a_45)) s_58))
    ((and (> a_42 0) (consp a_46))
      (let* ((s_61 (1- a_42)) (s_62 a_43) (s_63 a_44) (s_64 a_45) (s_65 (car a_46)) (s_66 (cdr a_46)))
        (scalpello-affresco-session-drain
          s_61
          s_62
          s_63
          (scalpello-affresco-session-Turn.run
            (scalpello-affresco-session-one-turn s_62 s_63 s_64 s_65))
          (scalpello-affresco-session--++
            s_66
            (scalpello-affresco-session-Turn.fresh
              (scalpello-affresco-session-one-turn s_62 s_63 s_64 s_65))))))
    (t (error "bottega: drain has no case for these arguments"))))

(defun scalpello-affresco-session-after-step (a_67 a_68 a_69 a_70)
  (let* ((s_73 a_67) (s_74 a_68) (s_75 a_69) (s_76 a_70))
    (scalpello-affresco-session-drain
      50
      s_73
      s_74
      (list 'run (scalpello-affresco-session--Step.model s_76) s_75)
      (scalpello-affresco-session--Step.requests s_76))))

(defun scalpello-affresco-session-carry-on (a_77 a_78 a_79 a_80)
  (cond
    ((null a_80) (let* ((s_85 a_79)) s_85))
    ((consp a_80)
      (let* ((s_88 a_77) (s_89 a_78) (s_90 a_79) (s_91 (car a_80)) (s_92 (cdr a_80)))
        (scalpello-affresco-session-carry-on
          s_88
          s_89
          (scalpello-affresco-session-after-step
            s_88
            s_89
            (scalpello-affresco-session-Run.said s_90)
            (scalpello-affresco-session--app-pressed
              s_88
              (scalpello-affresco-session-Run.model s_90)
              s_91))
          s_92)))
    (t (error "bottega: carry-on has no case for these arguments"))))

(defun scalpello-affresco-session-lined-up (a_93)
  (cond
    ((null a_93) "")
    ((consp a_93)
      (let* ((s_94 (car a_93)) (s_95 (cdr a_93)))
        (scalpello-affresco-session--concat
          (scalpello-affresco-session-lined-up s_95)
          (scalpello-affresco-session--concat "\n» " s_94))))
    (t (error "bottega: lined-up has no case for these arguments"))))

(defun scalpello-affresco-session-account (a_96 a_97)
  (let* ((s_100 a_96) (s_101 a_97))
    (scalpello-affresco-session--concat
      (scalpello-affresco-session--page-text
        (scalpello-affresco-session--app-page
          s_100
          (scalpello-affresco-session-Run.model s_101)))
      (scalpello-affresco-session-lined-up (scalpello-affresco-session-Run.said s_101)))))

(defun scalpello-affresco-session-session (a_102 a_103 a_104)
  (let* ((s_107 a_102) (s_108 a_103) (s_109 a_104))
    (scalpello-affresco-session-account
      s_107
      (scalpello-affresco-session-carry-on
        s_107
        s_108
        (scalpello-affresco-session-after-step
          s_107
          s_108
          nil
          (scalpello-affresco-session--app-start s_107))
        s_109))))

(defun scalpello-affresco-session-Run.model (a_110)
  (cond
    ((and (consp a_110) (eq (car a_110) 'run)) (let* ((s_112 (nth 1 a_110))) s_112))
    (t (error "bottega: Run.model has no case for these arguments"))))

(defun scalpello-affresco-session-Run.said (a_114)
  (cond
    ((and (consp a_114) (eq (car a_114) 'run)) (let* ((s_117 (nth 2 a_114))) s_117))
    (t (error "bottega: Run.said has no case for these arguments"))))

(defun scalpello-affresco-session-Turn.fresh (a_118)
  (cond
    ((and (consp a_118) (eq (car a_118) 'turn)) (let* ((s_121 (nth 2 a_118))) s_121))
    (t (error "bottega: Turn.fresh has no case for these arguments"))))

(defun scalpello-affresco-session-Turn.run (a_122)
  (cond
    ((and (consp a_122) (eq (car a_122) 'turn)) (let* ((s_124 (nth 1 a_122))) s_124))
    (t (error "bottega: Turn.run has no case for these arguments"))))

(defun scalpello-affresco-session--app-answer (a_126 a_127 a_128 a_129)
  (let* ((s_132 a_126) (s_133 a_127) (s_134 a_128) (s_135 a_129))
    (funcall
      (funcall (scalpello-affresco-session--App.update s_132) s_133)
      (funcall (funcall (scalpello-affresco-session--App.from-world s_132) s_134) s_135))))

(defun scalpello-affresco-session--Step.model (a_136)
  (cond
    ((and (consp a_136) (eq (car a_136) 'step)) (let* ((s_138 (nth 1 a_136))) s_138))
    (t (error "bottega: Step.model has no case for these arguments"))))

(defun scalpello-affresco-session--Step.requests (a_140)
  (cond
    ((and (consp a_140) (eq (car a_140) 'step)) (let* ((s_143 (nth 2 a_140))) s_143))
    (t (error "bottega: Step.requests has no case for these arguments"))))

(defun scalpello-affresco-session--++ (a_144 a_145)
  (cond
    ((null a_144) (let* ((s_147 a_145)) s_147))
    ((consp a_144)
      (let* ((s_149 (car a_144)) (s_150 (cdr a_144)) (s_151 a_145))
        (cons s_149 (scalpello-affresco-session--++ s_150 s_151))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-affresco-session--app-pressed (a_152 a_153 a_154)
  (let* ((s_157 a_152) (s_158 a_153) (s_159 a_154))
    (funcall (funcall (scalpello-affresco-session--App.update s_157) s_158) s_159)))

(defun scalpello-affresco-session--concat (a b) (concat a b))

(defun scalpello-affresco-session--app-page (a_162 a_163)
  (let* ((s_166 a_162) (s_167 a_163))
    (funcall (scalpello-affresco-session--App.render s_166) s_167)))

(defun scalpello-affresco-session--page-text (a_168)
  (let* ((s_170 a_168))
    (scalpello-affresco-session--page-text/match1603
      s_170
      (scalpello-affresco-session--Page.lines s_170))))

(defun scalpello-affresco-session--app-start (a_171)
  (let* ((s_174 a_171)) (scalpello-affresco-session--App.start s_174)))

(defun scalpello-affresco-session--App.from-world (a_175)
  (cond
    ((and (consp a_175) (eq (car a_175) 'app)) (let* ((s_181 (nth 4 a_175))) s_181))
    (t (error "bottega: App.from-world has no case for these arguments"))))

(defun scalpello-affresco-session--App.update (a_183)
  (cond
    ((and (consp a_183) (eq (car a_183) 'app)) (let* ((s_187 (nth 2 a_183))) s_187))
    (t (error "bottega: App.update has no case for these arguments"))))

(defun scalpello-affresco-session--App.render (a_191)
  (cond
    ((and (consp a_191) (eq (car a_191) 'app)) (let* ((s_196 (nth 3 a_191))) s_196))
    (t (error "bottega: App.render has no case for these arguments"))))

(defun scalpello-affresco-session--Page.lines (a_199)
  (cond
    ((and (consp a_199) (eq (car a_199) 'page)) (let* ((s_201 (nth 1 a_199))) s_201))
    (t (error "bottega: Page.lines has no case for these arguments"))))

(defun scalpello-affresco-session--page-text/match1603 (_a_203 a_204)
  (cond
    ((null a_204) "")
    ((consp a_204)
      (let* ((s_209 (car a_204)) (s_210 (cdr a_204)))
        (scalpello-affresco-session--concat
          (scalpello-affresco-session--spans-text
            (scalpello-affresco-session--Laid.spans s_209))
          (scalpello-affresco-session--more-lines s_210))))
    (t (error "bottega: page-text/match1603 has no case for these arguments"))))

(defun scalpello-affresco-session--App.start (a_211)
  (cond
    ((and (consp a_211) (eq (car a_211) 'app)) (let* ((s_214 (nth 1 a_211))) s_214))
    (t (error "bottega: App.start has no case for these arguments"))))

(defun scalpello-affresco-session--Laid.spans (a_219)
  (cond
    ((and (consp a_219) (eq (car a_219) 'laid)) (let* ((s_223 (nth 3 a_219))) s_223))
    (t (error "bottega: Laid.spans has no case for these arguments"))))

(defun scalpello-affresco-session--spans-text (a_225)
  (cond
    ((null a_225) "")
    ((consp a_225)
      (let* ((s_226 (car a_225)) (s_227 (cdr a_225)))
        (scalpello-affresco-session--concat
          (scalpello-affresco-session--Span.text s_226)
          (scalpello-affresco-session--spans-text s_227))))
    (t (error "bottega: spans-text has no case for these arguments"))))

(defun scalpello-affresco-session--more-lines (a_228)
  (cond
    ((null a_228) "")
    ((consp a_228)
      (let* ((s_231 (car a_228)) (s_232 (cdr a_228)))
        (scalpello-affresco-session--concat
          "\n"
          (scalpello-affresco-session--concat
            (scalpello-affresco-session--spans-text
              (scalpello-affresco-session--Laid.spans s_231))
            (scalpello-affresco-session--more-lines s_232)))))
    (t (error "bottega: more-lines has no case for these arguments"))))

(defun scalpello-affresco-session--Span.text (a_233)
  (cond
    ((and (consp a_233) (eq (car a_233) 'span)) (let* ((s_235 (nth 2 a_233))) s_235))
    (t (error "bottega: Span.text has no case for these arguments"))))

(provide 'scalpello-affresco-session)
;;; scalpello-affresco-session.el ends here
