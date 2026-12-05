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

(defun scalpello-affresco-app-app-answer (a_13 a_14 a_15 a_16)
  (let* ((s_19 a_13) (s_20 a_14) (s_21 a_15) (s_22 a_16))
    (funcall
      (funcall (scalpello-affresco-app-App.update s_19) s_20)
      (funcall (funcall (scalpello-affresco-app-App.from-world s_19) s_21) s_22))))

(defun scalpello-affresco-app-app-listening (a_23 a_24)
  (let* ((s_27 a_23) (s_28 a_24)) (funcall (scalpello-affresco-app-App.listening s_27) s_28)))

(defun scalpello-affresco-app-on-revert (a_29)
  (let* ((s_30 a_29)) (list 'listen s_30 "emacs/revert" nil)))

(defun scalpello-affresco-app-app-page (a_31 a_32)
  (let* ((s_35 a_31) (s_36 a_32)) (funcall (scalpello-affresco-app-App.render s_35) s_36)))

(defun scalpello-affresco-app-spans-text (a_37)
  (cond
    ((null a_37) "")
    ((consp a_37)
      (let* ((s_38 (car a_37)) (s_39 (cdr a_37)))
        (scalpello-affresco-app--concat
          (scalpello-affresco-app-Span.text s_38)
          (scalpello-affresco-app-spans-text s_39))))
    (t (error "bottega: spans-text has no case for these arguments"))))

(defun scalpello-affresco-app-more-lines (a_40)
  (cond
    ((null a_40) "")
    ((consp a_40)
      (let* ((s_43 (car a_40)) (s_44 (cdr a_40)))
        (scalpello-affresco-app--concat
          "\n"
          (scalpello-affresco-app--concat
            (scalpello-affresco-app-spans-text (scalpello-affresco-app-Laid.spans s_43))
            (scalpello-affresco-app-more-lines s_44)))))
    (t (error "bottega: more-lines has no case for these arguments"))))

(defun scalpello-affresco-app-page-text (a_45)
  (let* ((s_47 a_45))
    (scalpello-affresco-app--page-text/match1603 s_47 (scalpello-affresco-app-Page.lines s_47))))

(defun scalpello-affresco-app-Action.key (a_48)
  (cond
    ((and (consp a_48) (eq (car a_48) 'action)) (let* ((s_50 (nth 1 a_48))) s_50))
    (t (error "bottega: Action.key has no case for these arguments"))))

(defun scalpello-affresco-app-Action.name (a_53)
  (cond
    ((and (consp a_53) (eq (car a_53) 'action)) (let* ((s_56 (nth 2 a_53))) s_56))
    (t (error "bottega: Action.name has no case for these arguments"))))

(defun scalpello-affresco-app-Action.sends (a_58)
  (cond
    ((and (consp a_58) (eq (car a_58) 'action)) (let* ((s_62 (nth 3 a_58))) s_62))
    (t (error "bottega: Action.sends has no case for these arguments"))))

(defun scalpello-affresco-app-App.from-world (a_63)
  (cond
    ((and (consp a_63) (eq (car a_63) 'app)) (let* ((s_69 (nth 4 a_63))) s_69))
    (t (error "bottega: App.from-world has no case for these arguments"))))

(defun scalpello-affresco-app-App.listening (a_71)
  (cond
    ((and (consp a_71) (eq (car a_71) 'app)) (let* ((s_78 (nth 5 a_71))) s_78))
    (t (error "bottega: App.listening has no case for these arguments"))))

(defun scalpello-affresco-app-App.render (a_79)
  (cond
    ((and (consp a_79) (eq (car a_79) 'app)) (let* ((s_84 (nth 3 a_79))) s_84))
    (t (error "bottega: App.render has no case for these arguments"))))

(defun scalpello-affresco-app-App.start (a_87)
  (cond
    ((and (consp a_87) (eq (car a_87) 'app)) (let* ((s_90 (nth 1 a_87))) s_90))
    (t (error "bottega: App.start has no case for these arguments"))))

(defun scalpello-affresco-app-App.update (a_95)
  (cond
    ((and (consp a_95) (eq (car a_95) 'app)) (let* ((s_99 (nth 2 a_95))) s_99))
    (t (error "bottega: App.update has no case for these arguments"))))

(defun scalpello-affresco-app-Laid.actions (a_103)
  (cond
    ((and (consp a_103) (eq (car a_103) 'laid)) (let* ((s_108 (nth 4 a_103))) s_108))
    (t (error "bottega: Laid.actions has no case for these arguments"))))

(defun scalpello-affresco-app-Laid.id (a_109)
  (cond
    ((and (consp a_109) (eq (car a_109) 'laid)) (let* ((s_112 (nth 2 a_109))) s_112))
    (t (error "bottega: Laid.id has no case for these arguments"))))

(defun scalpello-affresco-app-Laid.role (a_115)
  (cond
    ((and (consp a_115) (eq (car a_115) 'laid)) (let* ((s_117 (nth 1 a_115))) s_117))
    (t (error "bottega: Laid.role has no case for these arguments"))))

(defun scalpello-affresco-app-Laid.spans (a_121)
  (cond
    ((and (consp a_121) (eq (car a_121) 'laid)) (let* ((s_125 (nth 3 a_121))) s_125))
    (t (error "bottega: Laid.spans has no case for these arguments"))))

(defun scalpello-affresco-app-Page.anywhere (a_127)
  (cond
    ((and (consp a_127) (eq (car a_127) 'page)) (let* ((s_130 (nth 2 a_127))) s_130))
    (t (error "bottega: Page.anywhere has no case for these arguments"))))

(defun scalpello-affresco-app-Page.lines (a_131)
  (cond
    ((and (consp a_131) (eq (car a_131) 'page)) (let* ((s_133 (nth 1 a_131))) s_133))
    (t (error "bottega: Page.lines has no case for these arguments"))))

(defun scalpello-affresco-app-Role.name (a_135)
  (cond
    ((and (consp a_135) (eq (car a_135) 'heading-line)) "heading-line")
    ((and (consp a_135) (eq (car a_135) 'header-line)) "header-line")
    ((and (consp a_135) (eq (car a_135) 'row-line)) "row-line")
    ((and (consp a_135) (eq (car a_135) 'detail-line)) "detail-line")
    ((and (consp a_135) (eq (car a_135) 'note-line)) "note-line")
    (t (error "bottega: Role.name has no case for these arguments"))))

(defun scalpello-affresco-app-Span.text (a_136)
  (cond
    ((and (consp a_136) (eq (car a_136) 'span)) (let* ((s_138 (nth 2 a_136))) s_138))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-affresco-app-Span.tone (a_139)
  (cond
    ((and (consp a_139) (eq (car a_139) 'span)) (let* ((s_140 (nth 1 a_139))) s_140))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-affresco-app-Step.model (a_142)
  (cond
    ((and (consp a_142) (eq (car a_142) 'step)) (let* ((s_144 (nth 1 a_142))) s_144))
    (t (error "bottega: Step.model has no case for these arguments"))))

(defun scalpello-affresco-app-Step.requests (a_146)
  (cond
    ((and (consp a_146) (eq (car a_146) 'step)) (let* ((s_149 (nth 2 a_146))) s_149))
    (t (error "bottega: Step.requests has no case for these arguments"))))

(defun scalpello-affresco-app-Tone.name (a_150)
  (cond
    ((and (consp a_150) (eq (car a_150) 'neutral)) "neutral")
    ((and (consp a_150) (eq (car a_150) 'good)) "good")
    ((and (consp a_150) (eq (car a_150) 'caution)) "caution")
    ((and (consp a_150) (eq (car a_150) 'bad)) "bad")
    ((and (consp a_150) (eq (car a_150) 'muted)) "muted")
    (t (error "bottega: Tone.name has no case for these arguments"))))

(defun scalpello-affresco-app--concat (a b) (concat a b))

(defun scalpello-affresco-app--page-text/match1603 (_a_153 a_154)
  (cond
    ((null a_154) "")
    ((consp a_154)
      (let* ((s_159 (car a_154)) (s_160 (cdr a_154)))
        (scalpello-affresco-app--concat
          (scalpello-affresco-app-spans-text (scalpello-affresco-app-Laid.spans s_159))
          (scalpello-affresco-app-more-lines s_160))))
    (t (error "bottega: page-text/match1603 has no case for these arguments"))))

(provide 'scalpello-affresco-app)
;;; scalpello-affresco-app.el ends here
