;;; scalpello-affresco-app.el --- compiled by bottega from app.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit app.rkt and compile it again with
;;   racket -l bottega/elisp -- app.rkt scalpello-affresco-app
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-affresco-app-app-start (a_1)
  (let* ((s_4 a_1)) (scalpello-affresco-app-App.start s_4)))

(defun scalpello-affresco-app-app-pressed (a_5 a_6 a_7)
  (let* ((s_10 a_5) (s_11 a_6) (s_12 a_7))
    (funcall (funcall (scalpello-affresco-app-App.update s_10) s_11) s_12)))

(defun scalpello-affresco-app-app-heard (a_13 a_14 a_15 a_16)
  (let* ((s_19 a_13) (s_20 a_14) (s_21 a_15) (s_22 a_16))
    (funcall
      (funcall (scalpello-affresco-app-App.update s_19) s_20)
      (funcall (funcall (scalpello-affresco-app-App.heard s_19) s_21) s_22))))

(defun scalpello-affresco-app-asking (a_23 a_24 a_25)
  (let* ((s_28 a_23) (s_29 a_24) (s_30 a_25))
    (list
      'perform
      (list
        'recover
        (scalpello-affresco-app--as s_29 s_28)
        (lambda (why_31) (list 'ret (funcall s_30 why_31)))))))

(defun scalpello-affresco-app-app-listening (a_32 a_33)
  (let* ((s_36 a_32) (s_37 a_33)) (funcall (scalpello-affresco-app-App.listening s_36) s_37)))

(defun scalpello-affresco-app-on-revert (a_38)
  (let* ((s_39 a_38)) (list 'listen s_39 "emacs/revert" nil)))

(defun scalpello-affresco-app-app-page (a_40 a_41)
  (let* ((s_44 a_40) (s_45 a_41)) (funcall (scalpello-affresco-app-App.render s_44) s_45)))

(defun scalpello-affresco-app-spans-text (a_46)
  (cond
    ((null a_46) "")
    ((consp a_46)
      (let* ((s_47 (car a_46)) (s_48 (cdr a_46)))
        (scalpello-affresco-app--concat
          (scalpello-affresco-app-Span.text s_47)
          (scalpello-affresco-app-spans-text s_48))))
    (t (error "bottega: spans-text has no case for these arguments"))))

(defun scalpello-affresco-app-more-lines (a_49)
  (cond
    ((null a_49) "")
    ((consp a_49)
      (let* ((s_52 (car a_49)) (s_53 (cdr a_49)))
        (scalpello-affresco-app--concat
          "\n"
          (scalpello-affresco-app--concat
            (scalpello-affresco-app-spans-text (scalpello-affresco-app-Laid.spans s_52))
            (scalpello-affresco-app-more-lines s_53)))))
    (t (error "bottega: more-lines has no case for these arguments"))))

(defun scalpello-affresco-app-page-text (a_54)
  (let* ((s_56 a_54))
    (scalpello-affresco-app--page-text/match2511 s_56 (scalpello-affresco-app-Page.lines s_56))))

(defun scalpello-affresco-app-Action.key (a_57)
  (cond
    ((and (consp a_57) (eq (car a_57) 'action)) (let* ((s_59 (nth 1 a_57))) s_59))
    (t (error "bottega: Action.key has no case for these arguments"))))

(defun scalpello-affresco-app-Action.name (a_62)
  (cond
    ((and (consp a_62) (eq (car a_62) 'action)) (let* ((s_65 (nth 2 a_62))) s_65))
    (t (error "bottega: Action.name has no case for these arguments"))))

(defun scalpello-affresco-app-Action.sends (a_67)
  (cond
    ((and (consp a_67) (eq (car a_67) 'action)) (let* ((s_71 (nth 3 a_67))) s_71))
    (t (error "bottega: Action.sends has no case for these arguments"))))

(defun scalpello-affresco-app-App.heard (a_72)
  (cond
    ((and (consp a_72) (eq (car a_72) 'app)) (let* ((s_78 (nth 4 a_72))) s_78))
    (t (error "bottega: App.heard has no case for these arguments"))))

(defun scalpello-affresco-app-App.listening (a_80)
  (cond
    ((and (consp a_80) (eq (car a_80) 'app)) (let* ((s_87 (nth 5 a_80))) s_87))
    (t (error "bottega: App.listening has no case for these arguments"))))

(defun scalpello-affresco-app-App.render (a_88)
  (cond
    ((and (consp a_88) (eq (car a_88) 'app)) (let* ((s_93 (nth 3 a_88))) s_93))
    (t (error "bottega: App.render has no case for these arguments"))))

(defun scalpello-affresco-app-App.start (a_96)
  (cond
    ((and (consp a_96) (eq (car a_96) 'app)) (let* ((s_99 (nth 1 a_96))) s_99))
    (t (error "bottega: App.start has no case for these arguments"))))

(defun scalpello-affresco-app-App.update (a_104)
  (cond
    ((and (consp a_104) (eq (car a_104) 'app)) (let* ((s_108 (nth 2 a_104))) s_108))
    (t (error "bottega: App.update has no case for these arguments"))))

(defun scalpello-affresco-app-Laid.actions (a_112)
  (cond
    ((and (consp a_112) (eq (car a_112) 'laid)) (let* ((s_117 (nth 4 a_112))) s_117))
    (t (error "bottega: Laid.actions has no case for these arguments"))))

(defun scalpello-affresco-app-Laid.id (a_118)
  (cond
    ((and (consp a_118) (eq (car a_118) 'laid)) (let* ((s_121 (nth 2 a_118))) s_121))
    (t (error "bottega: Laid.id has no case for these arguments"))))

(defun scalpello-affresco-app-Laid.role (a_124)
  (cond
    ((and (consp a_124) (eq (car a_124) 'laid)) (let* ((s_126 (nth 1 a_124))) s_126))
    (t (error "bottega: Laid.role has no case for these arguments"))))

(defun scalpello-affresco-app-Laid.spans (a_130)
  (cond
    ((and (consp a_130) (eq (car a_130) 'laid)) (let* ((s_134 (nth 3 a_130))) s_134))
    (t (error "bottega: Laid.spans has no case for these arguments"))))

(defun scalpello-affresco-app-Page.anywhere (a_136)
  (cond
    ((and (consp a_136) (eq (car a_136) 'page)) (let* ((s_139 (nth 2 a_136))) s_139))
    (t (error "bottega: Page.anywhere has no case for these arguments"))))

(defun scalpello-affresco-app-Page.lines (a_140)
  (cond
    ((and (consp a_140) (eq (car a_140) 'page)) (let* ((s_142 (nth 1 a_140))) s_142))
    (t (error "bottega: Page.lines has no case for these arguments"))))

(defun scalpello-affresco-app-Role.name (a_144)
  (cond
    ((and (consp a_144) (eq (car a_144) 'heading-line)) "heading-line")
    ((and (consp a_144) (eq (car a_144) 'header-line)) "header-line")
    ((and (consp a_144) (eq (car a_144) 'row-line)) "row-line")
    ((and (consp a_144) (eq (car a_144) 'detail-line)) "detail-line")
    ((and (consp a_144) (eq (car a_144) 'note-line)) "note-line")
    (t (error "bottega: Role.name has no case for these arguments"))))

(defun scalpello-affresco-app-Span.text (a_145)
  (cond
    ((and (consp a_145) (eq (car a_145) 'span)) (let* ((s_147 (nth 2 a_145))) s_147))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-affresco-app-Span.tone (a_148)
  (cond
    ((and (consp a_148) (eq (car a_148) 'span)) (let* ((s_149 (nth 1 a_148))) s_149))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-affresco-app-Step.model (a_151)
  (cond
    ((and (consp a_151) (eq (car a_151) 'step)) (let* ((s_154 (nth 1 a_151))) s_154))
    (t (error "bottega: Step.model has no case for these arguments"))))

(defun scalpello-affresco-app-Step.orders (a_156)
  (cond
    ((and (consp a_156) (eq (car a_156) 'step)) (let* ((s_160 (nth 2 a_156))) s_160))
    (t (error "bottega: Step.orders has no case for these arguments"))))

(defun scalpello-affresco-app-Tone.name (a_161)
  (cond
    ((and (consp a_161) (eq (car a_161) 'neutral)) "neutral")
    ((and (consp a_161) (eq (car a_161) 'good)) "good")
    ((and (consp a_161) (eq (car a_161) 'caution)) "caution")
    ((and (consp a_161) (eq (car a_161) 'bad)) "bad")
    ((and (consp a_161) (eq (car a_161) 'muted)) "muted")
    (t (error "bottega: Tone.name has no case for these arguments"))))

(defun scalpello-affresco-app--as (a_162 a_163)
  (let* ((s_166 a_162) (s_167 a_163))
    (list 'bind s_167 (lambda (a_168) (list 'ret (funcall s_166 a_168))))))

(defun scalpello-affresco-app--concat (a b) (concat a b))

(defun scalpello-affresco-app--page-text/match2511 (_a_171 a_172)
  (cond
    ((null a_172) "")
    ((consp a_172)
      (let* ((s_177 (car a_172)) (s_178 (cdr a_172)))
        (scalpello-affresco-app--concat
          (scalpello-affresco-app-spans-text (scalpello-affresco-app-Laid.spans s_177))
          (scalpello-affresco-app-more-lines s_178))))
    (t (error "bottega: page-text/match2511 has no case for these arguments"))))

(provide 'scalpello-affresco-app)
;;; scalpello-affresco-app.el ends here
