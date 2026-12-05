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

(defun scalpello-sdk-app-spans-text (a_29)
  (cond
    ((null a_29) "")
    ((consp a_29)
      (let* ((s_30 (car a_29)) (s_31 (cdr a_29)))
        (scalpello-sdk-app--concat
          (scalpello-sdk-app-Span.text s_30)
          (scalpello-sdk-app-spans-text s_31))))
    (t (error "bottega: spans-text has no case for these arguments"))))

(defun scalpello-sdk-app-more-lines (a_32)
  (cond
    ((null a_32) "")
    ((consp a_32)
      (let* ((s_35 (car a_32)) (s_36 (cdr a_32)))
        (scalpello-sdk-app--concat
          "\n"
          (scalpello-sdk-app--concat
            (scalpello-sdk-app-spans-text (scalpello-sdk-app-Laid.spans s_35))
            (scalpello-sdk-app-more-lines s_36)))))
    (t (error "bottega: more-lines has no case for these arguments"))))

(defun scalpello-sdk-app-page-text (a_37)
  (let* ((s_39 a_37))
    (scalpello-sdk-app--page-text/match1511 s_39 (scalpello-sdk-app-Page.lines s_39))))

(defun scalpello-sdk-app-Action.key (a_40)
  (cond
    ((and (consp a_40) (eq (car a_40) 'action)) (let* ((s_42 (nth 1 a_40))) s_42))
    (t (error "bottega: Action.key has no case for these arguments"))))

(defun scalpello-sdk-app-Action.name (a_45)
  (cond
    ((and (consp a_45) (eq (car a_45) 'action)) (let* ((s_48 (nth 2 a_45))) s_48))
    (t (error "bottega: Action.name has no case for these arguments"))))

(defun scalpello-sdk-app-Action.sends (a_50)
  (cond
    ((and (consp a_50) (eq (car a_50) 'action)) (let* ((s_54 (nth 3 a_50))) s_54))
    (t (error "bottega: Action.sends has no case for these arguments"))))

(defun scalpello-sdk-app-App.from-world (a_55)
  (cond
    ((and (consp a_55) (eq (car a_55) 'app)) (let* ((s_61 (nth 4 a_55))) s_61))
    (t (error "bottega: App.from-world has no case for these arguments"))))

(defun scalpello-sdk-app-App.render (a_62)
  (cond
    ((and (consp a_62) (eq (car a_62) 'app)) (let* ((s_67 (nth 3 a_62))) s_67))
    (t (error "bottega: App.render has no case for these arguments"))))

(defun scalpello-sdk-app-App.start (a_69)
  (cond
    ((and (consp a_69) (eq (car a_69) 'app)) (let* ((s_72 (nth 1 a_69))) s_72))
    (t (error "bottega: App.start has no case for these arguments"))))

(defun scalpello-sdk-app-App.update (a_76)
  (cond
    ((and (consp a_76) (eq (car a_76) 'app)) (let* ((s_80 (nth 2 a_76))) s_80))
    (t (error "bottega: App.update has no case for these arguments"))))

(defun scalpello-sdk-app-Laid.actions (a_83)
  (cond
    ((and (consp a_83) (eq (car a_83) 'laid)) (let* ((s_88 (nth 4 a_83))) s_88))
    (t (error "bottega: Laid.actions has no case for these arguments"))))

(defun scalpello-sdk-app-Laid.id (a_89)
  (cond
    ((and (consp a_89) (eq (car a_89) 'laid)) (let* ((s_92 (nth 2 a_89))) s_92))
    (t (error "bottega: Laid.id has no case for these arguments"))))

(defun scalpello-sdk-app-Laid.role (a_95)
  (cond
    ((and (consp a_95) (eq (car a_95) 'laid)) (let* ((s_97 (nth 1 a_95))) s_97))
    (t (error "bottega: Laid.role has no case for these arguments"))))

(defun scalpello-sdk-app-Laid.spans (a_101)
  (cond
    ((and (consp a_101) (eq (car a_101) 'laid)) (let* ((s_105 (nth 3 a_101))) s_105))
    (t (error "bottega: Laid.spans has no case for these arguments"))))

(defun scalpello-sdk-app-Page.anywhere (a_107)
  (cond
    ((and (consp a_107) (eq (car a_107) 'page)) (let* ((s_110 (nth 2 a_107))) s_110))
    (t (error "bottega: Page.anywhere has no case for these arguments"))))

(defun scalpello-sdk-app-Page.lines (a_111)
  (cond
    ((and (consp a_111) (eq (car a_111) 'page)) (let* ((s_113 (nth 1 a_111))) s_113))
    (t (error "bottega: Page.lines has no case for these arguments"))))

(defun scalpello-sdk-app-Role.name (a_115)
  (cond
    ((and (consp a_115) (eq (car a_115) 'heading-line)) "heading-line")
    ((and (consp a_115) (eq (car a_115) 'header-line)) "header-line")
    ((and (consp a_115) (eq (car a_115) 'row-line)) "row-line")
    ((and (consp a_115) (eq (car a_115) 'detail-line)) "detail-line")
    ((and (consp a_115) (eq (car a_115) 'note-line)) "note-line")
    (t (error "bottega: Role.name has no case for these arguments"))))

(defun scalpello-sdk-app-Span.text (a_116)
  (cond
    ((and (consp a_116) (eq (car a_116) 'span)) (let* ((s_118 (nth 2 a_116))) s_118))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-sdk-app-Span.tone (a_119)
  (cond
    ((and (consp a_119) (eq (car a_119) 'span)) (let* ((s_120 (nth 1 a_119))) s_120))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-sdk-app-Step.model (a_122)
  (cond
    ((and (consp a_122) (eq (car a_122) 'step)) (let* ((s_124 (nth 1 a_122))) s_124))
    (t (error "bottega: Step.model has no case for these arguments"))))

(defun scalpello-sdk-app-Step.requests (a_126)
  (cond
    ((and (consp a_126) (eq (car a_126) 'step)) (let* ((s_129 (nth 2 a_126))) s_129))
    (t (error "bottega: Step.requests has no case for these arguments"))))

(defun scalpello-sdk-app-Tone.name (a_130)
  (cond
    ((and (consp a_130) (eq (car a_130) 'neutral)) "neutral")
    ((and (consp a_130) (eq (car a_130) 'good)) "good")
    ((and (consp a_130) (eq (car a_130) 'caution)) "caution")
    ((and (consp a_130) (eq (car a_130) 'bad)) "bad")
    ((and (consp a_130) (eq (car a_130) 'muted)) "muted")
    (t (error "bottega: Tone.name has no case for these arguments"))))

(defun scalpello-sdk-app--concat (a b) (concat a b))

(defun scalpello-sdk-app--page-text/match1511 (_a_133 a_134)
  (cond
    ((null a_134) "")
    ((consp a_134)
      (let* ((s_139 (car a_134)) (s_140 (cdr a_134)))
        (scalpello-sdk-app--concat
          (scalpello-sdk-app-spans-text (scalpello-sdk-app-Laid.spans s_139))
          (scalpello-sdk-app-more-lines s_140))))
    (t (error "bottega: page-text/match1511 has no case for these arguments"))))

(provide 'scalpello-sdk-app)
;;; scalpello-sdk-app.el ends here
