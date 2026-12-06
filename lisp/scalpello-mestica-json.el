;;; scalpello-mestica-json.el --- mestica/json.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in mestica/json.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-mestica-json-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-mestica-json.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../mestica/json.bot" scalpello-mestica-json)

(provide 'scalpello-mestica-json)
;;; scalpello-mestica-json.el ends here
