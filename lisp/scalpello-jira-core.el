;;; scalpello-jira-core.el --- core/jira.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in core/jira.bot. bottega-require checks it with bottega's
;; kernel when this file is compiled (or, loaded without compiling, once: the expansion is kept),
;; and its defines become the functions scalpello-jira-core-NAME. The theorems it proves are not
;; code: they are listed on the property bottega-theorems of 'scalpello-jira-core.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../core/jira.bot" scalpello-jira-core)

(provide 'scalpello-jira-core)
;;; scalpello-jira-core.el ends here
