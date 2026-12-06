;;; scalpello-limes-core.el --- core/limes.bot, as Emacs Lisp  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; The module is written in bottega, in core/limes.bot. bottega-require checks it with bottega's
;; kernel when this file is compiled (or, loaded without compiling, once: the expansion is kept),
;; and its defines become the functions scalpello-limes-core-NAME. The theorems it proves are not
;; code: they are listed on the property bottega-theorems of 'scalpello-limes-core.

;;; Code:

(eval-when-compile (require 'bottega))

(bottega-require "../core/limes.bot" scalpello-limes-core)

(provide 'scalpello-limes-core)
;;; scalpello-limes-core.el ends here
