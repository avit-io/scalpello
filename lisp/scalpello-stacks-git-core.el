;;; scalpello-stacks-git-core.el --- core/stacks-git.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in core/stacks-git.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-stacks-git-core-NAME. The theorems
;; it proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-stacks-git-core.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../core/stacks-git.bot" scalpello-stacks-git-core)

(provide 'scalpello-stacks-git-core)
;;; scalpello-stacks-git-core.el ends here
