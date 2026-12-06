;;; scalpello-commands-core.el --- core/commands.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in core/commands.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-commands-core-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-commands-core.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../core/commands.bot" scalpello-commands-core)

(provide 'scalpello-commands-core)
;;; scalpello-commands-core.el ends here
