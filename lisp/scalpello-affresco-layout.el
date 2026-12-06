;;; scalpello-affresco-layout.el --- affresco/layout.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in affresco/layout.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-affresco-layout-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-affresco-layout.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../affresco/layout.bot" scalpello-affresco-layout)

(provide 'scalpello-affresco-layout)
;;; scalpello-affresco-layout.el ends here
