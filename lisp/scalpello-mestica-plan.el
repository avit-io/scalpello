;;; scalpello-mestica-plan.el --- mestica/plan.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in mestica/plan.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-mestica-plan-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-mestica-plan.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../mestica/plan.bot" scalpello-mestica-plan)

(provide 'scalpello-mestica-plan)
;;; scalpello-mestica-plan.el ends here
