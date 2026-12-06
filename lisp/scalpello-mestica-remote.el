;;; scalpello-mestica-remote.el --- mestica/remote.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in mestica/remote.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-mestica-remote-NAME. The theorems it
;; proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-mestica-remote.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../mestica/remote.bot" scalpello-mestica-remote)

(provide 'scalpello-mestica-remote)
;;; scalpello-mestica-remote.el ends here
