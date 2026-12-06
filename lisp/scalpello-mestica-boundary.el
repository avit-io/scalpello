;;; scalpello-mestica-boundary.el --- mestica/boundary.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in mestica/boundary.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-mestica-boundary-NAME. The theorems
;; it proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-mestica-boundary.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../mestica/boundary.bot" scalpello-mestica-boundary)

(provide 'scalpello-mestica-boundary)
;;; scalpello-mestica-boundary.el ends here
