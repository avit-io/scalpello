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
        (scalpello-affresco-session--against/match2655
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
    (t (error "bottega: against has no case for these arguments"))))

(defun scalpello-affresco-session-outcome-of (a_53 a_54)
  (let* ((s_56 a_53) (s_57 a_54))
    (scalpello-affresco-session-against
      200
      s_56
      s_57
      (lambda (m_58) (list m_58))
      (lambda (_x_59) nil))))

(defun scalpello-affresco-session-with-message (a_60 a_61 a_62)
  (cond
    ((null a_62) (let* ((s_66 a_61)) (list 'turn s_66 nil)))
    ((consp a_62)
      (let* ((s_69 a_60) (s_70 a_61) (s_71 (car a_62)))
        (list
          'turn
          (list
            'moment
            (scalpello-affresco-session--Step.model
              (scalpello-affresco-session--app-pressed
                s_69
                (scalpello-affresco-session-Moment.model s_70)
                s_71))
            (scalpello-affresco-session-Moment.said s_70))
          (scalpello-affresco-session--Step.orders
            (scalpello-affresco-session--app-pressed
              s_69
              (scalpello-affresco-session-Moment.model s_70)
              s_71)))))
    (t (error "bottega: with-message has no case for these arguments"))))

(defun scalpello-affresco-session-one-turn (a_72 a_73 a_74 a_75)
  (cond
    ((and (consp a_75) (eq (car a_75) 'say))
      (let* ((s_80 a_74) (s_81 (nth 1 a_75)))
        (list
          'turn
          (list
            'moment
            (scalpello-affresco-session-Moment.model s_80)
            (cons s_81 (scalpello-affresco-session-Moment.said s_80)))
          nil)))
    ((and (consp a_75) (eq (car a_75) 'perform))
      (let* ((s_84 a_72) (s_85 a_73) (s_86 a_74) (s_87 (nth 1 a_75)))
        (scalpello-affresco-session-with-message
          s_84
          s_86
          (scalpello-affresco-session-outcome-of s_87 s_85))))
    (t (error "bottega: one-turn has no case for these arguments"))))

(defun scalpello-affresco-session-drain (a_88 a_89 a_90 a_91 a_92)
  (cond
    ((eql a_88 0) (let* ((s_97 a_91)) s_97))
    ((and (> a_88 0) (null a_92)) (let* ((s_104 a_91)) s_104))
    ((and (> a_88 0) (consp a_92))
      (let* ((s_107 (1- a_88)) (s_108 a_89) (s_109 a_90) (s_110 a_91) (s_111 (car a_92)) (s_112 (cdr a_92)))
        (scalpello-affresco-session-drain
          s_107
          s_108
          s_109
          (scalpello-affresco-session-Turn.moment
            (scalpello-affresco-session-one-turn s_108 s_109 s_110 s_111))
          (scalpello-affresco-session--++
            s_112
            (scalpello-affresco-session-Turn.fresh
              (scalpello-affresco-session-one-turn s_108 s_109 s_110 s_111))))))
    (t (error "bottega: drain has no case for these arguments"))))

(defun scalpello-affresco-session-after-step (a_113 a_114 a_115 a_116)
  (let* ((s_119 a_113) (s_120 a_114) (s_121 a_115) (s_122 a_116))
    (scalpello-affresco-session-drain
      50
      s_119
      s_120
      (list 'moment (scalpello-affresco-session--Step.model s_122) s_121)
      (scalpello-affresco-session--Step.orders s_122))))

(defun scalpello-affresco-session-carry-on (a_123 a_124 a_125 a_126)
  (cond
    ((null a_126) (let* ((s_131 a_125)) s_131))
    ((consp a_126)
      (let* ((s_134 a_123) (s_135 a_124) (s_136 a_125) (s_137 (car a_126)) (s_138 (cdr a_126)))
        (scalpello-affresco-session-carry-on
          s_134
          s_135
          (scalpello-affresco-session-after-step
            s_134
            s_135
            (scalpello-affresco-session-Moment.said s_136)
            (scalpello-affresco-session--app-pressed
              s_134
              (scalpello-affresco-session-Moment.model s_136)
              s_137))
          s_138)))
    (t (error "bottega: carry-on has no case for these arguments"))))

(defun scalpello-affresco-session-lined-up (a_139)
  (cond
    ((null a_139) "")
    ((consp a_139)
      (let* ((s_140 (car a_139)) (s_141 (cdr a_139)))
        (scalpello-affresco-session--concat
          (scalpello-affresco-session-lined-up s_141)
          (scalpello-affresco-session--concat "\n» " s_140))))
    (t (error "bottega: lined-up has no case for these arguments"))))

(defun scalpello-affresco-session-account (a_142 a_143)
  (let* ((s_146 a_142) (s_147 a_143))
    (scalpello-affresco-session--concat
      (scalpello-affresco-session--page-text
        (scalpello-affresco-session--app-page
          s_146
          (scalpello-affresco-session-Moment.model s_147)))
      (scalpello-affresco-session-lined-up (scalpello-affresco-session-Moment.said s_147)))))

(defun scalpello-affresco-session-session (a_148 a_149 a_150)
  (let* ((s_153 a_148) (s_154 a_149) (s_155 a_150))
    (scalpello-affresco-session-account
      s_153
      (scalpello-affresco-session-carry-on
        s_153
        s_154
        (scalpello-affresco-session-after-step
          s_153
          s_154
          nil
          (scalpello-affresco-session--app-start s_153))
        s_155))))

(defun scalpello-affresco-session-Moment.model (a_156)
  (cond
    ((and (consp a_156) (eq (car a_156) 'moment)) (let* ((s_158 (nth 1 a_156))) s_158))
    (t (error "bottega: Moment.model has no case for these arguments"))))

(defun scalpello-affresco-session-Moment.said (a_160)
  (cond
    ((and (consp a_160) (eq (car a_160) 'moment)) (let* ((s_163 (nth 2 a_160))) s_163))
    (t (error "bottega: Moment.said has no case for these arguments"))))

(defun scalpello-affresco-session-Turn.fresh (a_164)
  (cond
    ((and (consp a_164) (eq (car a_164) 'turn)) (let* ((s_168 (nth 2 a_164))) s_168))
    (t (error "bottega: Turn.fresh has no case for these arguments"))))

(defun scalpello-affresco-session-Turn.moment (a_169)
  (cond
    ((and (consp a_169) (eq (car a_169) 'turn)) (let* ((s_172 (nth 1 a_169))) s_172))
    (t (error "bottega: Turn.moment has no case for these arguments"))))

(defun scalpello-affresco-session--against/match2655 (_a_174 _a_175 _a_176 a_177 a_178 _a_179 _a_180 a_181)
  (cond
    ((null a_181) nil)
    ((and (consp a_181) (consp (car a_181)) (eq (car (car a_181)) 'gives))
      (let* ((s_195 a_177) (s_200 (nth 1 (car a_181)))) (funcall s_195 s_200)))
    ((and (consp a_181) (consp (car a_181)) (eq (car (car a_181)) 'refuses))
      (let* ((s_206 a_178) (s_210 (nth 1 (car a_181)))) (funcall s_206 s_210)))
    (t (error "bottega: against/match2655 has no case for these arguments"))))

(defun scalpello-affresco-session--app-pressed (a_211 a_212 a_213)
  (let* ((s_216 a_211) (s_217 a_212) (s_218 a_213))
    (funcall (funcall (scalpello-affresco-session--App.update s_216) s_217) s_218)))

(defun scalpello-affresco-session--Step.model (a_219)
  (cond
    ((and (consp a_219) (eq (car a_219) 'step)) (let* ((s_222 (nth 1 a_219))) s_222))
    (t (error "bottega: Step.model has no case for these arguments"))))

(defun scalpello-affresco-session--Step.orders (a_224)
  (cond
    ((and (consp a_224) (eq (car a_224) 'step)) (let* ((s_228 (nth 2 a_224))) s_228))
    (t (error "bottega: Step.orders has no case for these arguments"))))

(defun scalpello-affresco-session--++ (a_229 a_230)
  (cond
    ((null a_229) (let* ((s_232 a_230)) s_232))
    ((consp a_229)
      (let* ((s_234 (car a_229)) (s_235 (cdr a_229)) (s_236 a_230))
        (cons s_234 (scalpello-affresco-session--++ s_235 s_236))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-affresco-session--concat (a b) (concat a b))

(defun scalpello-affresco-session--app-page (a_239 a_240)
  (let* ((s_243 a_239) (s_244 a_240))
    (funcall (scalpello-affresco-session--App.render s_243) s_244)))

(defun scalpello-affresco-session--page-text (a_245)
  (let* ((s_247 a_245))
    (scalpello-affresco-session--page-text/match2511
      s_247
      (scalpello-affresco-session--Page.lines s_247))))

(defun scalpello-affresco-session--app-start (a_248)
  (let* ((s_251 a_248)) (scalpello-affresco-session--App.start s_251)))

(defun scalpello-affresco-session--App.update (a_252)
  (cond
    ((and (consp a_252) (eq (car a_252) 'app)) (let* ((s_256 (nth 2 a_252))) s_256))
    (t (error "bottega: App.update has no case for these arguments"))))

(defun scalpello-affresco-session--App.render (a_260)
  (cond
    ((and (consp a_260) (eq (car a_260) 'app)) (let* ((s_265 (nth 3 a_260))) s_265))
    (t (error "bottega: App.render has no case for these arguments"))))

(defun scalpello-affresco-session--Page.lines (a_268)
  (cond
    ((and (consp a_268) (eq (car a_268) 'page)) (let* ((s_270 (nth 1 a_268))) s_270))
    (t (error "bottega: Page.lines has no case for these arguments"))))

(defun scalpello-affresco-session--page-text/match2511 (_a_272 a_273)
  (cond
    ((null a_273) "")
    ((consp a_273)
      (let* ((s_278 (car a_273)) (s_279 (cdr a_273)))
        (scalpello-affresco-session--concat
          (scalpello-affresco-session--spans-text
            (scalpello-affresco-session--Laid.spans s_278))
          (scalpello-affresco-session--more-lines s_279))))
    (t (error "bottega: page-text/match2511 has no case for these arguments"))))

(defun scalpello-affresco-session--App.start (a_280)
  (cond
    ((and (consp a_280) (eq (car a_280) 'app)) (let* ((s_283 (nth 1 a_280))) s_283))
    (t (error "bottega: App.start has no case for these arguments"))))

(defun scalpello-affresco-session--Laid.spans (a_288)
  (cond
    ((and (consp a_288) (eq (car a_288) 'laid)) (let* ((s_292 (nth 3 a_288))) s_292))
    (t (error "bottega: Laid.spans has no case for these arguments"))))

(defun scalpello-affresco-session--spans-text (a_294)
  (cond
    ((null a_294) "")
    ((consp a_294)
      (let* ((s_295 (car a_294)) (s_296 (cdr a_294)))
        (scalpello-affresco-session--concat
          (scalpello-affresco-session--Span.text s_295)
          (scalpello-affresco-session--spans-text s_296))))
    (t (error "bottega: spans-text has no case for these arguments"))))

(defun scalpello-affresco-session--more-lines (a_297)
  (cond
    ((null a_297) "")
    ((consp a_297)
      (let* ((s_300 (car a_297)) (s_301 (cdr a_297)))
        (scalpello-affresco-session--concat
          "\n"
          (scalpello-affresco-session--concat
            (scalpello-affresco-session--spans-text
              (scalpello-affresco-session--Laid.spans s_300))
            (scalpello-affresco-session--more-lines s_301)))))
    (t (error "bottega: more-lines has no case for these arguments"))))

(defun scalpello-affresco-session--Span.text (a_302)
  (cond
    ((and (consp a_302) (eq (car a_302) 'span)) (let* ((s_304 (nth 2 a_302))) s_304))
    (t (error "bottega: Span.text has no case for these arguments"))))

(provide 'scalpello-affresco-session)
;;; scalpello-affresco-session.el ends here
