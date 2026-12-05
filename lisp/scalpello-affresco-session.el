;;; scalpello-affresco-session.el --- compiled by bottega from session.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit session.rkt and compile it again with
;;   racket -l bottega/elisp -- session.rkt scalpello-affresco-session
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-affresco-session-given (a_1)
  (cond
    ((null a_1) nil)
    ((consp a_1) (let* ((s_2 (car a_1))) (list (list 'gives s_2))))
    (t (error "bottega: given has no case for these arguments"))))

(defun scalpello-affresco-session-against (a_3 a_4 a_5 a_6 a_7)
  (cond
    ((eql a_3 0) nil)
    ((and (> a_3 0) (consp a_4) (eq (car a_4) 'ret))
      (let* ((s_17 (nth 1 a_4)) (s_19 a_6)) (funcall s_19 s_17)))
    ((and (> a_3 0) (consp a_4) (eq (car a_4) 'fail))
      (let* ((s_24 (nth 1 a_4)) (s_27 a_7)) (funcall s_27 s_24)))
    ((and (> a_3 0) (consp a_4) (eq (car a_4) 'ask))
      (let* ((s_29 (1- a_3)) (s_30 (nth 1 a_4)) (s_31 a_5) (s_32 a_6) (s_33 a_7))
        (scalpello-affresco-session--against/match3229
          s_29
          s_30
          s_31
          s_32
          s_33
          (1+ s_29)
          (list 'ask s_30)
          (funcall s_31 s_30))))
    ((and (> a_3 0) (consp a_4) (eq (car a_4) 'bind))
      (let* ((s_36 (1- a_3)) (s_38 (nth 1 a_4)) (s_39 (nth 2 a_4)) (s_40 a_5) (s_41 a_6) (s_42 a_7))
        (scalpello-affresco-session-against
          s_36
          s_38
          s_40
          (lambda (a_43)
            (scalpello-affresco-session-against s_36 (funcall s_39 a_43) s_40 s_41 s_42))
          s_42)))
    ((and (> a_3 0) (consp a_4) (eq (car a_4) 'recover))
      (let* ((s_46 (1- a_3)) (s_47 (nth 1 a_4)) (s_48 (nth 2 a_4)) (s_49 a_5) (s_50 a_6) (s_51 a_7))
        (scalpello-affresco-session-against
          s_46
          s_47
          s_49
          s_50
          (lambda (why_52)
            (scalpello-affresco-session-against s_46 (funcall s_48 why_52) s_49 s_50 s_51)))))
    ((and (> a_3 0) (consp a_4) (eq (car a_4) 'at-once))
      (let* ((s_54 (1- a_3)) (s_56 (nth 1 a_4)) (s_57 a_5) (s_58 a_6) (s_59 a_7))
        (scalpello-affresco-session-against
          s_54
          (scalpello-affresco-session--each s_56)
          s_57
          s_58
          s_59)))
    (t (error "bottega: against has no case for these arguments"))))

(defun scalpello-affresco-session-outcome-of (a_60 a_61)
  (let* ((s_63 a_60) (s_64 a_61))
    (scalpello-affresco-session-against
      200
      s_63
      s_64
      (lambda (m_65) (list m_65))
      (lambda (_x_66) nil))))

(defun scalpello-affresco-session-with-message (a_67 a_68 a_69)
  (cond
    ((null a_69) (let* ((s_73 a_68)) (list 'turn s_73 nil)))
    ((consp a_69)
      (let* ((s_76 a_67) (s_77 a_68) (s_78 (car a_69)))
        (list
          'turn
          (list
            'moment
            (scalpello-affresco-session--Step.model
              (scalpello-affresco-session--app-pressed
                s_76
                (scalpello-affresco-session-Moment.model s_77)
                s_78))
            (scalpello-affresco-session-Moment.said s_77))
          (scalpello-affresco-session--Step.orders
            (scalpello-affresco-session--app-pressed
              s_76
              (scalpello-affresco-session-Moment.model s_77)
              s_78)))))
    (t (error "bottega: with-message has no case for these arguments"))))

(defun scalpello-affresco-session-one-turn (a_79 a_80 a_81 a_82)
  (cond
    ((and (consp a_82) (eq (car a_82) 'say))
      (let* ((s_87 a_81) (s_88 (nth 1 a_82)))
        (list
          'turn
          (list
            'moment
            (scalpello-affresco-session-Moment.model s_87)
            (cons s_88 (scalpello-affresco-session-Moment.said s_87)))
          nil)))
    ((and (consp a_82) (eq (car a_82) 'perform))
      (let* ((s_91 a_79) (s_92 a_80) (s_93 a_81) (s_94 (nth 1 a_82)))
        (scalpello-affresco-session-with-message
          s_91
          s_93
          (scalpello-affresco-session-outcome-of s_94 s_92))))
    (t (error "bottega: one-turn has no case for these arguments"))))

(defun scalpello-affresco-session-drain (a_95 a_96 a_97 a_98 a_99)
  (cond
    ((eql a_95 0) (let* ((s_104 a_98)) s_104))
    ((and (> a_95 0) (null a_99)) (let* ((s_111 a_98)) s_111))
    ((and (> a_95 0) (consp a_99))
      (let* ((s_114 (1- a_95)) (s_115 a_96) (s_116 a_97) (s_117 a_98) (s_118 (car a_99)) (s_119 (cdr a_99)))
        (scalpello-affresco-session-drain
          s_114
          s_115
          s_116
          (scalpello-affresco-session-Turn.moment
            (scalpello-affresco-session-one-turn s_115 s_116 s_117 s_118))
          (scalpello-affresco-session--++
            s_119
            (scalpello-affresco-session-Turn.fresh
              (scalpello-affresco-session-one-turn s_115 s_116 s_117 s_118))))))
    (t (error "bottega: drain has no case for these arguments"))))

(defun scalpello-affresco-session-after-step (a_120 a_121 a_122 a_123)
  (let* ((s_126 a_120) (s_127 a_121) (s_128 a_122) (s_129 a_123))
    (scalpello-affresco-session-drain
      50
      s_126
      s_127
      (list 'moment (scalpello-affresco-session--Step.model s_129) s_128)
      (scalpello-affresco-session--Step.orders s_129))))

(defun scalpello-affresco-session-carry-on (a_130 a_131 a_132 a_133)
  (cond
    ((null a_133) (let* ((s_138 a_132)) s_138))
    ((consp a_133)
      (let* ((s_141 a_130) (s_142 a_131) (s_143 a_132) (s_144 (car a_133)) (s_145 (cdr a_133)))
        (scalpello-affresco-session-carry-on
          s_141
          s_142
          (scalpello-affresco-session-after-step
            s_141
            s_142
            (scalpello-affresco-session-Moment.said s_143)
            (scalpello-affresco-session--app-pressed
              s_141
              (scalpello-affresco-session-Moment.model s_143)
              s_144))
          s_145)))
    (t (error "bottega: carry-on has no case for these arguments"))))

(defun scalpello-affresco-session-lined-up (a_146)
  (cond
    ((null a_146) "")
    ((consp a_146)
      (let* ((s_147 (car a_146)) (s_148 (cdr a_146)))
        (scalpello-affresco-session--concat
          (scalpello-affresco-session-lined-up s_148)
          (scalpello-affresco-session--concat "\n» " s_147))))
    (t (error "bottega: lined-up has no case for these arguments"))))

(defun scalpello-affresco-session-account (a_149 a_150)
  (let* ((s_153 a_149) (s_154 a_150))
    (scalpello-affresco-session--concat
      (scalpello-affresco-session--page-text
        (scalpello-affresco-session--app-page
          s_153
          (scalpello-affresco-session-Moment.model s_154)))
      (scalpello-affresco-session-lined-up (scalpello-affresco-session-Moment.said s_154)))))

(defun scalpello-affresco-session-session (a_155 a_156 a_157)
  (let* ((s_160 a_155) (s_161 a_156) (s_162 a_157))
    (scalpello-affresco-session-account
      s_160
      (scalpello-affresco-session-carry-on
        s_160
        s_161
        (scalpello-affresco-session-after-step
          s_160
          s_161
          nil
          (scalpello-affresco-session--app-start s_160))
        s_162))))

(defun scalpello-affresco-session-Moment.model (a_163)
  (cond
    ((and (consp a_163) (eq (car a_163) 'moment)) (let* ((s_165 (nth 1 a_163))) s_165))
    (t (error "bottega: Moment.model has no case for these arguments"))))

(defun scalpello-affresco-session-Moment.said (a_167)
  (cond
    ((and (consp a_167) (eq (car a_167) 'moment)) (let* ((s_170 (nth 2 a_167))) s_170))
    (t (error "bottega: Moment.said has no case for these arguments"))))

(defun scalpello-affresco-session-Turn.fresh (a_171)
  (cond
    ((and (consp a_171) (eq (car a_171) 'turn)) (let* ((s_175 (nth 2 a_171))) s_175))
    (t (error "bottega: Turn.fresh has no case for these arguments"))))

(defun scalpello-affresco-session-Turn.moment (a_176)
  (cond
    ((and (consp a_176) (eq (car a_176) 'turn)) (let* ((s_179 (nth 1 a_176))) s_179))
    (t (error "bottega: Turn.moment has no case for these arguments"))))

(defun scalpello-affresco-session--against/match3229 (_a_181 _a_182 _a_183 a_184 a_185 _a_186 _a_187 a_188)
  (cond
    ((null a_188) nil)
    ((and (consp a_188) (consp (car a_188)) (eq (car (car a_188)) 'gives))
      (let* ((s_202 a_184) (s_207 (nth 1 (car a_188)))) (funcall s_202 s_207)))
    ((and (consp a_188) (consp (car a_188)) (eq (car (car a_188)) 'refuses))
      (let* ((s_213 a_185) (s_217 (nth 1 (car a_188)))) (funcall s_213 s_217)))
    (t (error "bottega: against/match3229 has no case for these arguments"))))

(defun scalpello-affresco-session--each (a_218)
  (cond
    ((null a_218) (list 'ret nil))
    ((consp a_218)
      (let* ((s_221 (car a_218)) (s_222 (cdr a_218)))
        (list
          'bind
          s_221
          (lambda (a_223)
            (scalpello-affresco-session--as
              (lambda (more_224) (cons a_223 more_224))
              (scalpello-affresco-session--each s_222))))))
    (t (error "bottega: each has no case for these arguments"))))

(defun scalpello-affresco-session--app-pressed (a_225 a_226 a_227)
  (let* ((s_230 a_225) (s_231 a_226) (s_232 a_227))
    (funcall (funcall (scalpello-affresco-session--App.update s_230) s_231) s_232)))

(defun scalpello-affresco-session--Step.model (a_233)
  (cond
    ((and (consp a_233) (eq (car a_233) 'step)) (let* ((s_236 (nth 1 a_233))) s_236))
    (t (error "bottega: Step.model has no case for these arguments"))))

(defun scalpello-affresco-session--Step.orders (a_238)
  (cond
    ((and (consp a_238) (eq (car a_238) 'step)) (let* ((s_242 (nth 2 a_238))) s_242))
    (t (error "bottega: Step.orders has no case for these arguments"))))

(defun scalpello-affresco-session--++ (a_243 a_244)
  (cond
    ((null a_243) (let* ((s_246 a_244)) s_246))
    ((consp a_243)
      (let* ((s_248 (car a_243)) (s_249 (cdr a_243)) (s_250 a_244))
        (cons s_248 (scalpello-affresco-session--++ s_249 s_250))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-affresco-session--concat (a b) (concat a b))

(defun scalpello-affresco-session--app-page (a_253 a_254)
  (let* ((s_257 a_253) (s_258 a_254))
    (funcall (scalpello-affresco-session--App.render s_257) s_258)))

(defun scalpello-affresco-session--page-text (a_259)
  (let* ((s_261 a_259))
    (scalpello-affresco-session--page-text/match3085
      s_261
      (scalpello-affresco-session--Page.lines s_261))))

(defun scalpello-affresco-session--app-start (a_262)
  (let* ((s_265 a_262)) (scalpello-affresco-session--App.start s_265)))

(defun scalpello-affresco-session--as (a_266 a_267)
  (let* ((s_270 a_266) (s_271 a_267))
    (list 'bind s_271 (lambda (a_272) (list 'ret (funcall s_270 a_272))))))

(defun scalpello-affresco-session--App.update (a_273)
  (cond
    ((and (consp a_273) (eq (car a_273) 'app)) (let* ((s_277 (nth 2 a_273))) s_277))
    (t (error "bottega: App.update has no case for these arguments"))))

(defun scalpello-affresco-session--App.render (a_281)
  (cond
    ((and (consp a_281) (eq (car a_281) 'app)) (let* ((s_286 (nth 3 a_281))) s_286))
    (t (error "bottega: App.render has no case for these arguments"))))

(defun scalpello-affresco-session--Page.lines (a_289)
  (cond
    ((and (consp a_289) (eq (car a_289) 'page)) (let* ((s_291 (nth 1 a_289))) s_291))
    (t (error "bottega: Page.lines has no case for these arguments"))))

(defun scalpello-affresco-session--page-text/match3085 (_a_293 a_294)
  (cond
    ((null a_294) "")
    ((consp a_294)
      (let* ((s_299 (car a_294)) (s_300 (cdr a_294)))
        (scalpello-affresco-session--concat
          (scalpello-affresco-session--spans-text
            (scalpello-affresco-session--Laid.spans s_299))
          (scalpello-affresco-session--more-lines s_300))))
    (t (error "bottega: page-text/match3085 has no case for these arguments"))))

(defun scalpello-affresco-session--App.start (a_301)
  (cond
    ((and (consp a_301) (eq (car a_301) 'app)) (let* ((s_304 (nth 1 a_301))) s_304))
    (t (error "bottega: App.start has no case for these arguments"))))

(defun scalpello-affresco-session--Laid.spans (a_309)
  (cond
    ((and (consp a_309) (eq (car a_309) 'laid)) (let* ((s_313 (nth 3 a_309))) s_313))
    (t (error "bottega: Laid.spans has no case for these arguments"))))

(defun scalpello-affresco-session--spans-text (a_315)
  (cond
    ((null a_315) "")
    ((consp a_315)
      (let* ((s_316 (car a_315)) (s_317 (cdr a_315)))
        (scalpello-affresco-session--concat
          (scalpello-affresco-session--Span.text s_316)
          (scalpello-affresco-session--spans-text s_317))))
    (t (error "bottega: spans-text has no case for these arguments"))))

(defun scalpello-affresco-session--more-lines (a_318)
  (cond
    ((null a_318) "")
    ((consp a_318)
      (let* ((s_321 (car a_318)) (s_322 (cdr a_318)))
        (scalpello-affresco-session--concat
          "\n"
          (scalpello-affresco-session--concat
            (scalpello-affresco-session--spans-text
              (scalpello-affresco-session--Laid.spans s_321))
            (scalpello-affresco-session--more-lines s_322)))))
    (t (error "bottega: more-lines has no case for these arguments"))))

(defun scalpello-affresco-session--Span.text (a_323)
  (cond
    ((and (consp a_323) (eq (car a_323) 'span)) (let* ((s_325 (nth 2 a_323))) s_325))
    (t (error "bottega: Span.text has no case for these arguments"))))

(provide 'scalpello-affresco-session)
;;; scalpello-affresco-session.el ends here
