;;; scalpello-mestica-shell.el --- mestica/shell.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in mestica/shell.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-mestica-shell-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-mestica-shell.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../mestica/shell.bot" scalpello-mestica-shell)

(provide 'scalpello-mestica-shell)
;;; scalpello-mestica-shell.el ends here
