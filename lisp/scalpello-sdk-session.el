;;; scalpello-sdk-session.el --- compiled by bottega from session.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit session.rkt and compile it again with
;;   racket -l bottega/elisp -- session.rkt scalpello-sdk-session
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-sdk-session-with-answer (a_1 a_2 a_3 a_4)
  (cond
    ((null a_4) (let* ((s_8 a_2)) (list 'turn s_8 nil)))
    ((consp a_4)
      (let* ((s_12 a_1) (s_13 a_2) (s_14 a_3) (s_15 (car a_4)))
        (list
          'turn
          (list
            'run
            (scalpello-sdk-session--Step.model
              (scalpello-sdk-session--app-answer
                s_12
                (scalpello-sdk-session-Run.model s_13)
                s_14
                s_15))
            (scalpello-sdk-session-Run.said s_13))
          (scalpello-sdk-session--Step.requests
            (scalpello-sdk-session--app-answer
              s_12
              (scalpello-sdk-session-Run.model s_13)
              s_14
              s_15)))))
    (t (error "bottega: with-answer has no case for these arguments"))))

(defun scalpello-sdk-session-one-turn (a_16 a_17 a_18 a_19)
  (cond
    ((and (consp a_19) (eq (car a_19) 'say))
      (let* ((s_24 a_18) (s_25 (nth 1 a_19)))
        (list
          'turn
          (list
            'run
            (scalpello-sdk-session-Run.model s_24)
            (cons s_25 (scalpello-sdk-session-Run.said s_24)))
          nil)))
    ((and (consp a_19) (eq (car a_19) 'call))
      (let* ((s_28 a_16) (s_29 a_17) (s_30 a_18) (s_31 (nth 1 a_19)) (s_32 (nth 2 a_19)) (s_33 (nth 3 a_19)))
        (scalpello-sdk-session-with-answer
          s_28
          s_30
          s_31
          (funcall s_29 (list 'call s_31 s_32 s_33)))))
    ((and (consp a_19) (eq (car a_19) 'ask))
      (let* ((s_36 a_16) (s_37 a_17) (s_38 a_18) (s_39 (nth 1 a_19)) (s_40 (nth 2 a_19)) (s_41 (nth 3 a_19)))
        (scalpello-sdk-session-with-answer
          s_36
          s_38
          s_39
          (funcall s_37 (list 'ask s_39 s_40 s_41)))))
    (t (error "bottega: one-turn has no case for these arguments"))))

(defun scalpello-sdk-session-drain (a_42 a_43 a_44 a_45 a_46)
  (cond
    ((eql a_42 0) (let* ((s_51 a_45)) s_51))
    ((and (> a_42 0) (null a_46)) (let* ((s_58 a_45)) s_58))
    ((and (> a_42 0) (consp a_46))
      (let* ((s_61 (1- a_42)) (s_62 a_43) (s_63 a_44) (s_64 a_45) (s_65 (car a_46)) (s_66 (cdr a_46)))
        (scalpello-sdk-session-drain
          s_61
          s_62
          s_63
          (scalpello-sdk-session-Turn.run (scalpello-sdk-session-one-turn s_62 s_63 s_64 s_65))
          (scalpello-sdk-session--++
            s_66
            (scalpello-sdk-session-Turn.fresh
              (scalpello-sdk-session-one-turn s_62 s_63 s_64 s_65))))))
    (t (error "bottega: drain has no case for these arguments"))))

(defun scalpello-sdk-session-after-step (a_67 a_68 a_69 a_70)
  (let* ((s_73 a_67) (s_74 a_68) (s_75 a_69) (s_76 a_70))
    (scalpello-sdk-session-drain
      50
      s_73
      s_74
      (list 'run (scalpello-sdk-session--Step.model s_76) s_75)
      (scalpello-sdk-session--Step.requests s_76))))

(defun scalpello-sdk-session-carry-on (a_77 a_78 a_79 a_80)
  (cond
    ((null a_80) (let* ((s_85 a_79)) s_85))
    ((consp a_80)
      (let* ((s_88 a_77) (s_89 a_78) (s_90 a_79) (s_91 (car a_80)) (s_92 (cdr a_80)))
        (scalpello-sdk-session-carry-on
          s_88
          s_89
          (scalpello-sdk-session-after-step
            s_88
            s_89
            (scalpello-sdk-session-Run.said s_90)
            (scalpello-sdk-session--app-pressed
              s_88
              (scalpello-sdk-session-Run.model s_90)
              s_91))
          s_92)))
    (t (error "bottega: carry-on has no case for these arguments"))))

(defun scalpello-sdk-session-lined-up (a_93)
  (cond
    ((null a_93) "")
    ((consp a_93)
      (let* ((s_94 (car a_93)) (s_95 (cdr a_93)))
        (scalpello-sdk-session--concat
          (scalpello-sdk-session-lined-up s_95)
          (scalpello-sdk-session--concat "\n» " s_94))))
    (t (error "bottega: lined-up has no case for these arguments"))))

(defun scalpello-sdk-session-account (a_96 a_97)
  (let* ((s_100 a_96) (s_101 a_97))
    (scalpello-sdk-session--concat
      (scalpello-sdk-session--page-text
        (scalpello-sdk-session--app-page s_100 (scalpello-sdk-session-Run.model s_101)))
      (scalpello-sdk-session-lined-up (scalpello-sdk-session-Run.said s_101)))))

(defun scalpello-sdk-session-session (a_102 a_103 a_104)
  (let* ((s_107 a_102) (s_108 a_103) (s_109 a_104))
    (scalpello-sdk-session-account
      s_107
      (scalpello-sdk-session-carry-on
        s_107
        s_108
        (scalpello-sdk-session-after-step
          s_107
          s_108
          nil
          (scalpello-sdk-session--app-start s_107))
        s_109))))

(defun scalpello-sdk-session-Run.model (a_110)
  (cond
    ((and (consp a_110) (eq (car a_110) 'run)) (let* ((s_112 (nth 1 a_110))) s_112))
    (t (error "bottega: Run.model has no case for these arguments"))))

(defun scalpello-sdk-session-Run.said (a_114)
  (cond
    ((and (consp a_114) (eq (car a_114) 'run)) (let* ((s_117 (nth 2 a_114))) s_117))
    (t (error "bottega: Run.said has no case for these arguments"))))

(defun scalpello-sdk-session-Turn.fresh (a_118)
  (cond
    ((and (consp a_118) (eq (car a_118) 'turn)) (let* ((s_121 (nth 2 a_118))) s_121))
    (t (error "bottega: Turn.fresh has no case for these arguments"))))

(defun scalpello-sdk-session-Turn.run (a_122)
  (cond
    ((and (consp a_122) (eq (car a_122) 'turn)) (let* ((s_124 (nth 1 a_122))) s_124))
    (t (error "bottega: Turn.run has no case for these arguments"))))

(defun scalpello-sdk-session--app-answer (a_126 a_127 a_128 a_129)
  (let* ((s_132 a_126) (s_133 a_127) (s_134 a_128) (s_135 a_129))
    (funcall
      (funcall (scalpello-sdk-session--App.update s_132) s_133)
      (funcall (funcall (scalpello-sdk-session--App.from-world s_132) s_134) s_135))))

(defun scalpello-sdk-session--Step.model (a_136)
  (cond
    ((and (consp a_136) (eq (car a_136) 'step)) (let* ((s_138 (nth 1 a_136))) s_138))
    (t (error "bottega: Step.model has no case for these arguments"))))

(defun scalpello-sdk-session--Step.requests (a_140)
  (cond
    ((and (consp a_140) (eq (car a_140) 'step)) (let* ((s_143 (nth 2 a_140))) s_143))
    (t (error "bottega: Step.requests has no case for these arguments"))))

(defun scalpello-sdk-session--++ (a_144 a_145)
  (cond
    ((null a_144) (let* ((s_147 a_145)) s_147))
    ((consp a_144)
      (let* ((s_149 (car a_144)) (s_150 (cdr a_144)) (s_151 a_145))
        (cons s_149 (scalpello-sdk-session--++ s_150 s_151))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-sdk-session--app-pressed (a_152 a_153 a_154)
  (let* ((s_157 a_152) (s_158 a_153) (s_159 a_154))
    (funcall (funcall (scalpello-sdk-session--App.update s_157) s_158) s_159)))

(defun scalpello-sdk-session--concat (a b) (concat a b))

(defun scalpello-sdk-session--app-page (a_162 a_163)
  (let* ((s_166 a_162) (s_167 a_163)) (funcall (scalpello-sdk-session--App.render s_166) s_167)))

(defun scalpello-sdk-session--page-text (a_168)
  (let* ((s_170 a_168))
    (scalpello-sdk-session--page-text/match1511 s_170 (scalpello-sdk-session--Page.lines s_170))))

(defun scalpello-sdk-session--app-start (a_171)
  (let* ((s_174 a_171)) (scalpello-sdk-session--App.start s_174)))

(defun scalpello-sdk-session--App.from-world (a_175)
  (cond
    ((and (consp a_175) (eq (car a_175) 'app)) (let* ((s_181 (nth 4 a_175))) s_181))
    (t (error "bottega: App.from-world has no case for these arguments"))))

(defun scalpello-sdk-session--App.update (a_182)
  (cond
    ((and (consp a_182) (eq (car a_182) 'app)) (let* ((s_186 (nth 2 a_182))) s_186))
    (t (error "bottega: App.update has no case for these arguments"))))

(defun scalpello-sdk-session--App.render (a_189)
  (cond
    ((and (consp a_189) (eq (car a_189) 'app)) (let* ((s_194 (nth 3 a_189))) s_194))
    (t (error "bottega: App.render has no case for these arguments"))))

(defun scalpello-sdk-session--Page.lines (a_196)
  (cond
    ((and (consp a_196) (eq (car a_196) 'page)) (let* ((s_198 (nth 1 a_196))) s_198))
    (t (error "bottega: Page.lines has no case for these arguments"))))

(defun scalpello-sdk-session--page-text/match1511 (_a_200 a_201)
  (cond
    ((null a_201) "")
    ((consp a_201)
      (let* ((s_206 (car a_201)) (s_207 (cdr a_201)))
        (scalpello-sdk-session--concat
          (scalpello-sdk-session--spans-text (scalpello-sdk-session--Laid.spans s_206))
          (scalpello-sdk-session--more-lines s_207))))
    (t (error "bottega: page-text/match1511 has no case for these arguments"))))

(defun scalpello-sdk-session--App.start (a_208)
  (cond
    ((and (consp a_208) (eq (car a_208) 'app)) (let* ((s_211 (nth 1 a_208))) s_211))
    (t (error "bottega: App.start has no case for these arguments"))))

(defun scalpello-sdk-session--Laid.spans (a_215)
  (cond
    ((and (consp a_215) (eq (car a_215) 'laid)) (let* ((s_219 (nth 3 a_215))) s_219))
    (t (error "bottega: Laid.spans has no case for these arguments"))))

(defun scalpello-sdk-session--spans-text (a_221)
  (cond
    ((null a_221) "")
    ((consp a_221)
      (let* ((s_222 (car a_221)) (s_223 (cdr a_221)))
        (scalpello-sdk-session--concat
          (scalpello-sdk-session--Span.text s_222)
          (scalpello-sdk-session--spans-text s_223))))
    (t (error "bottega: spans-text has no case for these arguments"))))

(defun scalpello-sdk-session--more-lines (a_224)
  (cond
    ((null a_224) "")
    ((consp a_224)
      (let* ((s_227 (car a_224)) (s_228 (cdr a_224)))
        (scalpello-sdk-session--concat
          "\n"
          (scalpello-sdk-session--concat
            (scalpello-sdk-session--spans-text (scalpello-sdk-session--Laid.spans s_227))
            (scalpello-sdk-session--more-lines s_228)))))
    (t (error "bottega: more-lines has no case for these arguments"))))

(defun scalpello-sdk-session--Span.text (a_229)
  (cond
    ((and (consp a_229) (eq (car a_229) 'span)) (let* ((s_231 (nth 2 a_229))) s_231))
    (t (error "bottega: Span.text has no case for these arguments"))))

(provide 'scalpello-sdk-session)
;;; scalpello-sdk-session.el ends here
