;;; scalpello-mestica-maildir.el --- mestica/maildir.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in mestica/maildir.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-mestica-maildir-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-mestica-maildir.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../mestica/maildir.bot" scalpello-mestica-maildir)

(provide 'scalpello-mestica-maildir)
;;; scalpello-mestica-maildir.el ends here
