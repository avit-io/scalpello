;;; scalpello-affresco-tavola.el --- affresco/tavola.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in affresco/tavola.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-affresco-tavola-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-affresco-tavola.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../affresco/tavola.bot" scalpello-affresco-tavola)

(provide 'scalpello-affresco-tavola)
;;; scalpello-affresco-tavola.el ends here
