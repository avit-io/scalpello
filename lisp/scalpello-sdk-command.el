;;; scalpello-sdk-command.el --- sdk/command.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in sdk/command.bot. bottega-require checks it with bottega's
;; kernel when this file is compiled (or, loaded without compiling, once: the expansion is kept),
;; and its defines become the functions scalpello-sdk-command-NAME. The theorems it proves are
;; not code: they are listed on the property bottega-theorems of 'scalpello-sdk-command.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../sdk/command.bot" scalpello-sdk-command)

(provide 'scalpello-sdk-command)
;;; scalpello-sdk-command.el ends here
