;;; scalpello-affresco-app.el --- affresco/app.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in affresco/app.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-affresco-app-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-affresco-app.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../affresco/app.bot" scalpello-affresco-app)

(provide 'scalpello-affresco-app)
;;; scalpello-affresco-app.el ends here
