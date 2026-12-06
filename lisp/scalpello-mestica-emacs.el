;;; scalpello-mestica-emacs.el --- mestica/emacs.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in mestica/emacs.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-mestica-emacs-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-mestica-emacs.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../mestica/emacs.bot" scalpello-mestica-emacs)

(provide 'scalpello-mestica-emacs)
;;; scalpello-mestica-emacs.el ends here
