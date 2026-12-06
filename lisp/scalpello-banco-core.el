;;; scalpello-banco-core.el --- core/banco.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in core/banco.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-banco-core-NAME. The theorems
;; it proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-banco-core.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../core/banco.bot" scalpello-banco-core)

(provide 'scalpello-banco-core)
;;; scalpello-banco-core.el ends here
