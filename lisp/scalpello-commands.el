;;; scalpello-commands.el --- The commands written on the SDK, as Emacs commands  -*- lexical-binding: t; -*-

;;; Commentary:
;; The real commands are in core/commands.rkt, in bottega, each with its
;; proved examples; from there they are compiled to
;; scalpello-commands-core.el.  Here each one only gets the clothes Emacs
;; needs: a name to call with M-x or to bind to a key, and the way to ask
;; for the arguments.
;;
;; For beginners: `interactive' is what makes a command out of a
;; function.  With no arguments it only says "this can be called"; with a
;; string it says how to ask for them: "s" followed by a question reads a
;; line from the minibuffer.
;;
;; A library: loading it only defines the commands; the keys are in
;; scalpello-keys.el (and, proved coherent, in sdk/keys.rkt).

;;; Code:

(require 'scalpello-sdk)
(require 'scalpello-commands-core)

;;;###autoload
(defun scalpello-wrap ()
  "Put the region in parentheses."
  (interactive)
  (scalpello-sdk-run (scalpello-commands-core-wrap)))

;;;###autoload
(defun scalpello-comment-line ()
  "Comment out the line of point, the Lisp way."
  (interactive)
  (scalpello-sdk-run (scalpello-commands-core-comment-line)))

;;;###autoload
(defun scalpello-head-with (line)
  "Write LINE at the top of the buffer."
  (interactive "sLine at the top: ")
  (scalpello-sdk-run (scalpello-commands-core-head-with line)))

;;;###autoload
(defun scalpello-delete-region ()
  "Delete the region between mark and point."
  (interactive)
  (scalpello-sdk-run (scalpello-commands-core-delete-region)))

;;;###autoload
(defun scalpello-delete-backward ()
  "Delete the character before point."
  (interactive)
  (scalpello-sdk-run (scalpello-commands-core-delete-backward)))

(provide 'scalpello-commands)
;;; scalpello-commands.el ends here
