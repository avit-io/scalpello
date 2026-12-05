;;; scalpello-mestica-remote.el --- compiled by bottega from remote.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit remote.rkt and compile it again with
;;   racket -l bottega/elisp -- remote.rkt scalpello-mestica-remote
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   old-is-kept : (≡ (lost "no answer" (fresh 3)) (stale 3 "no answer"))
;;   nothing-to-keep : (≡ (known (lost "no answer" (the (Remote Nat) waiting))) nothing)

;;; Code:

(defun scalpello-mestica-remote-now (a_1 _a_2) (let* ((s_4 a_1)) (list 'fresh s_4)))

(defun scalpello-mestica-remote-lost (a_6 a_7)
  (cond
    ((and (consp a_7) (eq (car a_7) 'fresh))
      (let* ((s_9 a_6) (s_10 (nth 1 a_7))) (list 'stale s_10 s_9)))
    ((and (consp a_7) (eq (car a_7) 'stale))
      (let* ((s_12 a_6) (s_13 (nth 1 a_7))) (list 'stale s_13 s_12)))
    (t (let* ((s_16 a_6)) (list 'unread s_16)))))

(defun scalpello-mestica-remote-known (a_18)
  (cond
    ((and (consp a_18) (eq (car a_18) 'fresh)) (let* ((s_20 (nth 1 a_18))) (list s_20)))
    ((and (consp a_18) (eq (car a_18) 'stale)) (let* ((s_22 (nth 1 a_18))) (list s_22)))
    (t nil)))

(defun scalpello-mestica-remote-amend (a_26 a_27)
  (cond
    ((and (consp a_27) (eq (car a_27) 'fresh))
      (let* ((s_29 a_26) (s_30 (nth 1 a_27))) (list 'fresh (funcall s_29 s_30))))
    ((and (consp a_27) (eq (car a_27) 'stale))
      (let* ((s_32 a_26) (s_33 (nth 1 a_27)) (s_34 (nth 2 a_27)))
        (list 'stale (funcall s_32 s_33) s_34)))
    (t (let* ((s_37 a_27)) s_37))))

(provide 'scalpello-mestica-remote)
;;; scalpello-mestica-remote.el ends here
