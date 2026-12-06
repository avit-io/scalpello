;;; scalpello-sdk-fake-buffer.el --- sdk/fake-buffer.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in sdk/fake-buffer.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-sdk-fake-buffer-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-sdk-fake-buffer.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../sdk/fake-buffer.bot" scalpello-sdk-fake-buffer)

(provide 'scalpello-sdk-fake-buffer)
;;; scalpello-sdk-fake-buffer.el ends here
