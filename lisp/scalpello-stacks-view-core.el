;;; scalpello-stacks-view-core.el --- core/stacks-view.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in core/stacks-view.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-stacks-view-core-NAME. The theorems
;; it proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-stacks-view-core.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../core/stacks-view.bot" scalpello-stacks-view-core)

(provide 'scalpello-stacks-view-core)
;;; scalpello-stacks-view-core.el ends here
