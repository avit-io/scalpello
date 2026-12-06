;;; scalpello-sdk-keys.el --- sdk/keys.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in sdk/keys.bot. bottega-require checks it with bottega's
;; kernel when this file is compiled (or, loaded without compiling, once: the expansion is kept),
;; and its defines become the functions scalpello-sdk-keys-NAME. The theorems it proves are not
;; code: they are listed on the property bottega-theorems of 'scalpello-sdk-keys.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../sdk/keys.bot" scalpello-sdk-keys)

(provide 'scalpello-sdk-keys)
;;; scalpello-sdk-keys.el ends here
