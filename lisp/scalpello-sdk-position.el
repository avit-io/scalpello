;;; scalpello-sdk-position.el --- sdk/position.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in sdk/position.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-sdk-position-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-sdk-position.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../sdk/position.bot" scalpello-sdk-position)

(provide 'scalpello-sdk-position)
;;; scalpello-sdk-position.el ends here
