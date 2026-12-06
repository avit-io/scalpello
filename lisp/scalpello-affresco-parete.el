;;; scalpello-affresco-parete.el --- affresco/parete.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in affresco/parete.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-affresco-parete-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-affresco-parete.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../affresco/parete.bot" scalpello-affresco-parete)

(provide 'scalpello-affresco-parete)
;;; scalpello-affresco-parete.el ends here
