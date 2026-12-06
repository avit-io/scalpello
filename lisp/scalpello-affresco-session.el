;;; scalpello-affresco-session.el --- affresco/session.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in affresco/session.bot. bottega-require checks it with
;; bottega's kernel when this file is compiled (or, loaded without compiling, once: the expansion
;; is kept), and its defines become the functions scalpello-affresco-session-NAME. The theorems
;; it proves are not code: they are listed on the property bottega-theorems of
;; 'scalpello-affresco-session.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../affresco/session.bot" scalpello-affresco-session)

(provide 'scalpello-affresco-session)
;;; scalpello-affresco-session.el ends here
