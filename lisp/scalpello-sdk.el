;;; scalpello-sdk.el --- The shell of the SDK: observe and run  -*- lexical-binding: t; -*-

;;; Commentary:
;; sdk/ holds the SDK, written in bottega: what a command is written
;; with (named places, edits), and all the work needed to run it well
;; (finding the places, ordering them, checking that the edits do not
;; step on each other).  Those modules are compiled to scalpello-sdk-*.el.
;; This file is the shell: it does the two things the core cannot do,
;; because they touch the world.
;;
;; - Observing: `scalpello-sdk-observe' reads a few numbers from the real
;;   buffer (size, point, mark, the line of point) and makes a View.
;; - Running: `scalpello-sdk-run' hands command and view to the core,
;;   which answers with a list of retouches already in order, from the
;;   bottom towards the top, or with the reason why it cannot be done;
;;   and carries them out.
;;
;; The fake buffer bottega tries commands on (sdk/fake-buffer.rkt) uses
;; the same `execute' of the core: what is proved there on an example is
;; what runs here.  The tests check that the two agree.
;;
;; For beginners -- what reading this file teaches:
;;
;; - `pcase' with the backquote recognizes the shape of a list and binds
;;   its pieces: `(retouch ,from ,to ,text) matches (retouch 0 4 "x").
;;   It is bottega's `match', on the Emacs side.
;; - `save-excursion' puts point back where it was, even if the text
;;   around it changed: point stays attached to its character.
;; - `atomic-change-group' makes one change out of several: C-/ undoes
;;   them all together, and if one fails none remains.
;; - A `Maybe' value of bottega arrives as nil or as a list of one
;;   element: that is why the mark is passed with `list'.

;;; Code:

(require 'scalpello-sdk-command)

(defun scalpello-sdk-observe ()
  "The current buffer as the SDK sees it: a View.
Offsets start from `point-min', so of a buffer narrowed with
`narrow-to-region' only the visible part is seen."
  (let ((offset (lambda (p) (- p (point-min)))))
    (scalpello-sdk-command-observe
     (- (point-max) (point-min))
     (funcall offset (point))
     (and (mark t) (list (funcall offset (mark t))))
     (funcall offset (line-beginning-position))
     (funcall offset (line-end-position)))))

(defun scalpello-sdk-run (command)
  "Run COMMAND, a command written on the SDK, on the current buffer.
COMMAND is the datum a function compiled from bottega returns: a list
of edits."
  (let ((raws (scalpello-sdk-command-execute command (scalpello-sdk-observe))))
    (atomic-change-group
      (save-excursion
        (dolist (raw raws)
          (pcase raw
            (`(retouch ,from ,to ,text)
             (goto-char (+ (point-min) from))
             (delete-region (point) (+ (point-min) to))
             (insert text))
            (`(message ,s)
             (user-error "%s" (concat (upcase (substring s 0 1)) (substring s 1))))
            (_ (error "The shell does not know this action: %S" raw))))))))

(provide 'scalpello-sdk)
;;; scalpello-sdk.el ends here
