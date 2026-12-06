;;; scalpello-mail-core.el --- core/mail.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in core/mail.bot. bottega-require checks it with bottega's
;; kernel when this file is compiled (or, loaded without compiling, once: the expansion is kept),
;; and its defines become the functions scalpello-mail-core-NAME. The theorems it proves are not
;; code: they are listed on the property bottega-theorems of 'scalpello-mail-core.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../core/mail.bot" scalpello-mail-core)

(provide 'scalpello-mail-core)
;;; scalpello-mail-core.el ends here
