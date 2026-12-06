;;; scalpello-mestica-decimal.el --- mestica/decimal.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in mestica/decimal.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-mestica-decimal-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-mestica-decimal.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../mestica/decimal.bot" scalpello-mestica-decimal)

(provide 'scalpello-mestica-decimal)
;;; scalpello-mestica-decimal.el ends here
