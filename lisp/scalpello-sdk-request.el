;;; scalpello-sdk-request.el --- sdk/request.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in sdk/request.bot. bottega-require checks it with bottega's
;; kernel when this file is compiled (or, loaded without compiling, once: the expansion is kept),
;; and its defines become the functions scalpello-sdk-request-NAME. The theorems it proves are
;; not code: they are listed on the property bottega-theorems of 'scalpello-sdk-request.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../sdk/request.bot" scalpello-sdk-request)

(provide 'scalpello-sdk-request)
;;; scalpello-sdk-request.el ends here
