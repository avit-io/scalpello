;;; scalpello-disegno-core.el --- core/disegno.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in core/disegno.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-disegno-core-NAME. The theorems
;; it proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-disegno-core.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../core/disegno.bot" scalpello-disegno-core)

(provide 'scalpello-disegno-core)
;;; scalpello-disegno-core.el ends here
