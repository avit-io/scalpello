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

(defun scalpello-sdk-app-app-screen (a_23 a_24)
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

(defun scalpello-sdk-app-Action.key (a_37)
  (cond
    ((and (consp a_37) (eq (car a_37) 'action)) (let* ((s_39 (nth 1 a_37))) s_39))
    (t (error "bottega: Action.key has no case for these arguments"))))

(defun scalpello-sdk-app-Action.name (a_42)
  (cond
    ((and (consp a_42) (eq (car a_42) 'action)) (let* ((s_45 (nth 2 a_42))) s_45))
    (t (error "bottega: Action.name has no case for these arguments"))))

(defun scalpello-sdk-app-Action.sends (a_47)
  (cond
    ((and (consp a_47) (eq (car a_47) 'action)) (let* ((s_51 (nth 3 a_47))) s_51))
    (t (error "bottega: Action.sends has no case for these arguments"))))

(defun scalpello-sdk-app-App.from-world (a_52)
  (cond
    ((and (consp a_52) (eq (car a_52) 'app)) (let* ((s_58 (nth 4 a_52))) s_58))
    (t (error "bottega: App.from-world has no case for these arguments"))))

(defun scalpello-sdk-app-App.render (a_59)
  (cond
    ((and (consp a_59) (eq (car a_59) 'app)) (let* ((s_64 (nth 3 a_59))) s_64))
    (t (error "bottega: App.render has no case for these arguments"))))

(defun scalpello-sdk-app-App.start (a_66)
  (cond
    ((and (consp a_66) (eq (car a_66) 'app)) (let* ((s_69 (nth 1 a_66))) s_69))
    (t (error "bottega: App.start has no case for these arguments"))))

(defun scalpello-sdk-app-App.update (a_73)
  (cond
    ((and (consp a_73) (eq (car a_73) 'app)) (let* ((s_77 (nth 2 a_73))) s_77))
    (t (error "bottega: App.update has no case for these arguments"))))

(defun scalpello-sdk-app-Row.actions (a_80)
  (cond
    ((and (consp a_80) (eq (car a_80) 'row)) (let* ((s_84 (nth 3 a_80))) s_84))
    (t (error "bottega: Row.actions has no case for these arguments"))))

(defun scalpello-sdk-app-Row.caption (a_85)
  (cond
    ((and (consp a_85) (eq (car a_85) 'row)) (let* ((s_88 (nth 2 a_85))) s_88))
    (t (error "bottega: Row.caption has no case for these arguments"))))

(defun scalpello-sdk-app-Row.id (a_90)
  (cond
    ((and (consp a_90) (eq (car a_90) 'row)) (let* ((s_92 (nth 1 a_90))) s_92))
    (t (error "bottega: Row.id has no case for these arguments"))))

(defun scalpello-sdk-app-Screen.anywhere (a_95)
  (cond
    ((and (consp a_95) (eq (car a_95) 'screen)) (let* ((s_99 (nth 3 a_95))) s_99))
    (t (error "bottega: Screen.anywhere has no case for these arguments"))))

(defun scalpello-sdk-app-Screen.rows (a_100)
  (cond
    ((and (consp a_100) (eq (car a_100) 'screen)) (let* ((s_103 (nth 2 a_100))) s_103))
    (t (error "bottega: Screen.rows has no case for these arguments"))))

(defun scalpello-sdk-app-Screen.title (a_105)
  (cond
    ((and (consp a_105) (eq (car a_105) 'screen)) (let* ((s_107 (nth 1 a_105))) s_107))
    (t (error "bottega: Screen.title has no case for these arguments"))))

(defun scalpello-sdk-app-Step.model (a_110)
  (cond
    ((and (consp a_110) (eq (car a_110) 'step)) (let* ((s_112 (nth 1 a_110))) s_112))
    (t (error "bottega: Step.model has no case for these arguments"))))

(defun scalpello-sdk-app-Step.requests (a_114)
  (cond
    ((and (consp a_114) (eq (car a_114) 'step)) (let* ((s_117 (nth 2 a_114))) s_117))
    (t (error "bottega: Step.requests has no case for these arguments"))))

(defun scalpello-sdk-app--concat (a b) (concat a b))

(provide 'scalpello-sdk-app)
;;; scalpello-sdk-app.el ends here
