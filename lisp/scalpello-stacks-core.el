;;; scalpello-stacks-core.el --- core/stacks.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in core/stacks.bot. bottega-require checks it with bottega's
;; kernel when this file is compiled (or, loaded without compiling, once: the expansion is kept),
;; and its defines become the functions scalpello-stacks-core-NAME. The theorems it proves are
;; not code: they are listed on the property bottega-theorems of 'scalpello-stacks-core.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../core/stacks.bot" scalpello-stacks-core)

(provide 'scalpello-stacks-core)
;;; scalpello-stacks-core.el ends here
