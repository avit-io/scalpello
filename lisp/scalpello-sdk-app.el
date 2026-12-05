;;; scalpello-sdk-app.el --- compiled by bottega from app.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit app.rkt and compile it again with
;;   racket -l bottega/elisp -- app.rkt scalpello-sdk-app
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-sdk-app-app-start (a_1) (let* ((s_4 a_1)) (scalpello-sdk-app-App.start s_4)))

(defun scalpello-sdk-app-app-pressed (a_5 a_6 a_7)
  (let* ((s_10 a_5) (s_11 a_6) (s_12 a_7))
    (funcall (funcall (scalpello-sdk-app-App.update s_10) s_11) s_12)))

(defun scalpello-sdk-app-app-answer (a_13 a_14 a_15 a_16)
  (let* ((s_19 a_13) (s_20 a_14) (s_21 a_15) (s_22 a_16))
    (funcall
      (funcall (scalpello-sdk-app-App.update s_19) s_20)
      (funcall (funcall (scalpello-sdk-app-App.from-world s_19) s_21) s_22))))

(defun scalpello-sdk-app-app-page (a_23 a_24)
  (let* ((s_27 a_23) (s_28 a_24)) (funcall (scalpello-sdk-app-App.render s_27) s_28)))

(defun scalpello-sdk-app-captions (a_29)
  (cond
    ((null a_29) "")
    ((consp a_29)
      (let* ((s_32 (car a_29)) (s_33 (cdr a_29)))
        (scalpello-sdk-app--concat
          "\n"
          (scalpello-sdk-app--concat
            (scalpello-sdk-app-Row.caption s_32)
            (scalpello-sdk-app-captions s_33)))))
    (t (error "bottega: captions has no case for these arguments"))))

(defun scalpello-sdk-app-screen-text (a_34)
  (let* ((s_36 a_34))
    (scalpello-sdk-app--concat
      (scalpello-sdk-app-Screen.title s_36)
      (scalpello-sdk-app-captions (scalpello-sdk-app-Screen.rows s_36)))))

(defun scalpello-sdk-app-spans-text (a_37)
  (cond
    ((null a_37) "")
    ((consp a_37)
      (let* ((s_38 (car a_37)) (s_39 (cdr a_37)))
        (scalpello-sdk-app--concat
          (scalpello-sdk-app-Span.text s_38)
          (scalpello-sdk-app-spans-text s_39))))
    (t (error "bottega: spans-text has no case for these arguments"))))

(defun scalpello-sdk-app-more-lines (a_40)
  (cond
    ((null a_40) "")
    ((consp a_40)
      (let* ((s_43 (car a_40)) (s_44 (cdr a_40)))
        (scalpello-sdk-app--concat
          "\n"
          (scalpello-sdk-app--concat
            (scalpello-sdk-app-spans-text (scalpello-sdk-app-Laid.spans s_43))
            (scalpello-sdk-app-more-lines s_44)))))
    (t (error "bottega: more-lines has no case for these arguments"))))

(defun scalpello-sdk-app-page-text (a_45)
  (let* ((s_47 a_45))
    (scalpello-sdk-app--page-text/match1707 s_47 (scalpello-sdk-app-Page.lines s_47))))

(defun scalpello-sdk-app-row-laid (a_48)
  (let* ((s_50 a_48))
    (list
      'laid
      (list 'row-line)
      (list (scalpello-sdk-app-Row.id s_50))
      (cons (list 'span (list 'neutral) (scalpello-sdk-app-Row.caption s_50)) nil)
      (scalpello-sdk-app-Row.actions s_50))))

(defun scalpello-sdk-app-rows-laid (a_51)
  (cond
    ((null a_51) nil)
    ((consp a_51)
      (let* ((s_54 (car a_51)) (s_55 (cdr a_51)))
        (cons (scalpello-sdk-app-row-laid s_54) (scalpello-sdk-app-rows-laid s_55))))
    (t (error "bottega: rows-laid has no case for these arguments"))))

(defun scalpello-sdk-app-screen-page (a_56)
  (let* ((s_58 a_56))
    (list
      'page
      (cons
        (list
          'laid
          (list 'heading-line)
          nil
          (cons (list 'span (list 'neutral) (scalpello-sdk-app-Screen.title s_58)) nil)
          nil)
        (scalpello-sdk-app-rows-laid (scalpello-sdk-app-Screen.rows s_58)))
      (scalpello-sdk-app-Screen.anywhere s_58))))

(defun scalpello-sdk-app-Action.key (a_59)
  (cond
    ((and (consp a_59) (eq (car a_59) 'action)) (let* ((s_61 (nth 1 a_59))) s_61))
    (t (error "bottega: Action.key has no case for these arguments"))))

(defun scalpello-sdk-app-Action.name (a_64)
  (cond
    ((and (consp a_64) (eq (car a_64) 'action)) (let* ((s_67 (nth 2 a_64))) s_67))
    (t (error "bottega: Action.name has no case for these arguments"))))

(defun scalpello-sdk-app-Action.sends (a_69)
  (cond
    ((and (consp a_69) (eq (car a_69) 'action)) (let* ((s_73 (nth 3 a_69))) s_73))
    (t (error "bottega: Action.sends has no case for these arguments"))))

(defun scalpello-sdk-app-App.from-world (a_74)
  (cond
    ((and (consp a_74) (eq (car a_74) 'app)) (let* ((s_80 (nth 4 a_74))) s_80))
    (t (error "bottega: App.from-world has no case for these arguments"))))

(defun scalpello-sdk-app-App.render (a_81)
  (cond
    ((and (consp a_81) (eq (car a_81) 'app)) (let* ((s_86 (nth 3 a_81))) s_86))
    (t (error "bottega: App.render has no case for these arguments"))))

(defun scalpello-sdk-app-App.start (a_88)
  (cond
    ((and (consp a_88) (eq (car a_88) 'app)) (let* ((s_91 (nth 1 a_88))) s_91))
    (t (error "bottega: App.start has no case for these arguments"))))

(defun scalpello-sdk-app-App.update (a_95)
  (cond
    ((and (consp a_95) (eq (car a_95) 'app)) (let* ((s_99 (nth 2 a_95))) s_99))
    (t (error "bottega: App.update has no case for these arguments"))))

(defun scalpello-sdk-app-Laid.actions (a_102)
  (cond
    ((and (consp a_102) (eq (car a_102) 'laid)) (let* ((s_107 (nth 4 a_102))) s_107))
    (t (error "bottega: Laid.actions has no case for these arguments"))))

(defun scalpello-sdk-app-Laid.id (a_108)
  (cond
    ((and (consp a_108) (eq (car a_108) 'laid)) (let* ((s_111 (nth 2 a_108))) s_111))
    (t (error "bottega: Laid.id has no case for these arguments"))))

(defun scalpello-sdk-app-Laid.role (a_114)
  (cond
    ((and (consp a_114) (eq (car a_114) 'laid)) (let* ((s_116 (nth 1 a_114))) s_116))
    (t (error "bottega: Laid.role has no case for these arguments"))))

(defun scalpello-sdk-app-Laid.spans (a_120)
  (cond
    ((and (consp a_120) (eq (car a_120) 'laid)) (let* ((s_124 (nth 3 a_120))) s_124))
    (t (error "bottega: Laid.spans has no case for these arguments"))))

(defun scalpello-sdk-app-Page.anywhere (a_126)
  (cond
    ((and (consp a_126) (eq (car a_126) 'page)) (let* ((s_129 (nth 2 a_126))) s_129))
    (t (error "bottega: Page.anywhere has no case for these arguments"))))

(defun scalpello-sdk-app-Page.lines (a_130)
  (cond
    ((and (consp a_130) (eq (car a_130) 'page)) (let* ((s_132 (nth 1 a_130))) s_132))
    (t (error "bottega: Page.lines has no case for these arguments"))))

(defun scalpello-sdk-app-Role.name (a_134)
  (cond
    ((and (consp a_134) (eq (car a_134) 'heading-line)) "heading-line")
    ((and (consp a_134) (eq (car a_134) 'row-line)) "row-line")
    ((and (consp a_134) (eq (car a_134) 'detail-line)) "detail-line")
    ((and (consp a_134) (eq (car a_134) 'note-line)) "note-line")
    (t (error "bottega: Role.name has no case for these arguments"))))

(defun scalpello-sdk-app-Row.actions (a_135)
  (cond
    ((and (consp a_135) (eq (car a_135) 'row)) (let* ((s_139 (nth 3 a_135))) s_139))
    (t (error "bottega: Row.actions has no case for these arguments"))))

(defun scalpello-sdk-app-Row.caption (a_140)
  (cond
    ((and (consp a_140) (eq (car a_140) 'row)) (let* ((s_143 (nth 2 a_140))) s_143))
    (t (error "bottega: Row.caption has no case for these arguments"))))

(defun scalpello-sdk-app-Row.id (a_145)
  (cond
    ((and (consp a_145) (eq (car a_145) 'row)) (let* ((s_147 (nth 1 a_145))) s_147))
    (t (error "bottega: Row.id has no case for these arguments"))))

(defun scalpello-sdk-app-Screen.anywhere (a_150)
  (cond
    ((and (consp a_150) (eq (car a_150) 'screen)) (let* ((s_154 (nth 3 a_150))) s_154))
    (t (error "bottega: Screen.anywhere has no case for these arguments"))))

(defun scalpello-sdk-app-Screen.rows (a_155)
  (cond
    ((and (consp a_155) (eq (car a_155) 'screen)) (let* ((s_158 (nth 2 a_155))) s_158))
    (t (error "bottega: Screen.rows has no case for these arguments"))))

(defun scalpello-sdk-app-Screen.title (a_160)
  (cond
    ((and (consp a_160) (eq (car a_160) 'screen)) (let* ((s_162 (nth 1 a_160))) s_162))
    (t (error "bottega: Screen.title has no case for these arguments"))))

(defun scalpello-sdk-app-Span.text (a_165)
  (cond
    ((and (consp a_165) (eq (car a_165) 'span)) (let* ((s_167 (nth 2 a_165))) s_167))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-sdk-app-Span.tone (a_168)
  (cond
    ((and (consp a_168) (eq (car a_168) 'span)) (let* ((s_169 (nth 1 a_168))) s_169))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-sdk-app-Step.model (a_171)
  (cond
    ((and (consp a_171) (eq (car a_171) 'step)) (let* ((s_173 (nth 1 a_171))) s_173))
    (t (error "bottega: Step.model has no case for these arguments"))))

(defun scalpello-sdk-app-Step.requests (a_175)
  (cond
    ((and (consp a_175) (eq (car a_175) 'step)) (let* ((s_178 (nth 2 a_175))) s_178))
    (t (error "bottega: Step.requests has no case for these arguments"))))

(defun scalpello-sdk-app-Tone.name (a_179)
  (cond
    ((and (consp a_179) (eq (car a_179) 'neutral)) "neutral")
    ((and (consp a_179) (eq (car a_179) 'good)) "good")
    ((and (consp a_179) (eq (car a_179) 'caution)) "caution")
    ((and (consp a_179) (eq (car a_179) 'bad)) "bad")
    ((and (consp a_179) (eq (car a_179) 'muted)) "muted")
    (t (error "bottega: Tone.name has no case for these arguments"))))

(defun scalpello-sdk-app--concat (a b) (concat a b))

(defun scalpello-sdk-app--page-text/match1707 (_a_182 a_183)
  (cond
    ((null a_183) "")
    ((consp a_183)
      (let* ((s_188 (car a_183)) (s_189 (cdr a_183)))
        (scalpello-sdk-app--concat
          (scalpello-sdk-app-spans-text (scalpello-sdk-app-Laid.spans s_188))
          (scalpello-sdk-app-more-lines s_189))))
    (t (error "bottega: page-text/match1707 has no case for these arguments"))))

(provide 'scalpello-sdk-app)
;;; scalpello-sdk-app.el ends here
