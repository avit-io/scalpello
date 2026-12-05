;;; scalpello-commands-core.el --- compiled by bottega from commands.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit commands.rkt and compile it again with
;;   racket -l bottega/elisp -- commands.rkt scalpello-commands-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   wraps : (≡ (run-on wrap "hello |world|") "hello (world)")
;;   wraps-only-a-region : (≡ (run-on wrap "hello |world") "refused: no mark: there is no region")
;;   heads-on-top : (≡ (run-on (head-with "title") "one\nt|wo") "title\none\ntwo")
;;   comments-its-line : (≡ (run-on comment-line "(one)\n(t|wo)\n(three)") "(one)\n;; (two)\n(three)")
;;   deletes-only-that : (≡ (run-on delete-region "ab|cd|ef") "abef")
;;   deletes-one : (≡ (run-on delete-backward "abc|def") "abdef")
;;   at-top-does-nothing : (≡ (run-on delete-backward "|abc") "abc")

;;; Code:

(defun scalpello-commands-core-wrap ()
  (cons
    (list 'insert-at (list 'region-start) "(")
    (cons (list 'insert-at (list 'region-end) ")") nil)))

(defun scalpello-commands-core-head-with (a_1)
  (let* ((s_2 a_1))
    (cons (list 'insert-at (list 'at-top) (scalpello-commands-core--concat s_2 "\n")) nil)))

(defun scalpello-commands-core-comment-line ()
  (cons (list 'insert-at (list 'line-start) ";; ") nil))

(defun scalpello-commands-core-delete-region ()
  (cons (list 'delete-between (list 'region-start) (list 'region-end)) nil))

(defun scalpello-commands-core-delete-backward ()
  (cons (list 'delete-between (list 'before 1 (list 'here)) (list 'here)) nil))

(defun scalpello-commands-core--concat (a b) (concat a b))

(provide 'scalpello-commands-core)
;;; scalpello-commands-core.el ends here
