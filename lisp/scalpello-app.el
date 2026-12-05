;;; scalpello-app.el --- The shell of the applications  -*- lexical-binding: t; -*-

;;; Commentary:
;; An application written in bottega (sdk/app.rkt) is made of data and
;; pure functions: a model, how a message changes it, how it is shown.
;; This file is its shell, one for all applications: it gives it a
;; buffer, draws the screen it describes, turns its keys into messages,
;; carries out its requests and brings back the answers.
;;
;; What the shell does NOT do, because Emacs already does: moving and
;; searching in the buffer (C-n, C-s, M-<...), closing the window (q,
;; from `special-mode'), choosing among several answers
;; (`completing-read', hence vertico), saying a word (`message').  The
;; SDK is a go-between to these things, not a remake of them.
;;
;; Everything that passes between core and shell is data.  That is why
;; an application can be driven without a keyboard too, with three
;; functions: `scalpello-app-look' returns what is seen (the screen as
;; described, with the keys that hold row by row, and the pending
;; question if there is one), `scalpello-app-press' presses a key going
;; through the real keymap, `scalpello-app-answer' answers a question
;; with one of its choices.  Whoever uses only these three can do
;; nothing a person could not.
;;
;; For beginners -- what reading this file teaches:
;;
;; - `define-derived-mode' makes a major mode starting from another:
;;   here from `special-mode', the mode of buffers one looks at and does
;;   not write in (read-only, q to quit).
;; - A "text property" is a label attached to a stretch of text: each
;;   row carries its key, so we know which issue point is on without
;;   reading the text.
;; - A closure (a `lambda' that remembers the variables around it) is
;;   how an answer, even if it arrives later, finds its buffer again.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'scalpello-sdk-app)

(defvar-local scalpello-app--app nil "The application of this buffer.")
(defvar-local scalpello-app--model nil "Its model, now.")
(defvar-local scalpello-app--screen nil "The screen drawn last.")
(defvar-local scalpello-app--services nil "Alist NAME → function (ARGUMENTS REPLY).")
(defvar-local scalpello-app--said nil "What the application said, latest first.")

(defvar-local scalpello-app--question nil
  "The pending question, if any: (LABEL WHAT CHOICES).")

(defvar scalpello-app--driven nil
  "Non-nil while the application is driven with `scalpello-app-press'.
Then a question does not open the minibuffer: it stays pending, shows up
in `scalpello-app-look' and is answered with `scalpello-app-answer'.")

(define-derived-mode scalpello-app-mode special-mode "App"
  "The mode of the buffers of an application written on the SDK."
  (setq truncate-lines t)
  (setq header-line-format '(:eval (scalpello-app--hints))))

;;;; From the world to the core

(defun scalpello-app--datum (x)
  "X, an Emacs Lisp value, as a Datum of bottega."
  (cond ((null x) '(none))
        ((stringp x) (list 'text x))
        ((natnump x) (list 'number x))
        ((consp x) (list 'cell (scalpello-app--datum (car x)) (scalpello-app--datum (cdr x))))
        (t (list 'text (format "%s" x)))))

;;;; Drawing

(defun scalpello-app--row-here ()
  "The row of the screen point is on, or nil."
  (let ((key (get-text-property (line-beginning-position) 'scalpello-key)))
    (and key
         (cl-find key (nth 2 scalpello-app--screen) :key #'cadr :test #'equal))))

(defun scalpello-app--actions-here ()
  "The actions that hold now: those of the row, then those of anywhere."
  (append (nth 3 (scalpello-app--row-here)) (nth 3 scalpello-app--screen)))

(defun scalpello-app--hints ()
  "The keys that hold where point is, for the line at the top of the window."
  (mapconcat (lambda (a) (format " %s %s " (propertize (nth 1 a) 'face 'bold) (nth 2 a)))
             (scalpello-app--actions-here) ""))

(defun scalpello-app--go-to-row (key)
  "Move point to the start of the row KEY; nil if there is none."
  ;; row by row, with `equal': two equal strings are not the same object
  (let ((where (save-excursion
                 (goto-char (point-min))
                 (cl-loop until (eobp)
                          when (equal (get-text-property (point) 'scalpello-key) key)
                          return (point)
                          do (forward-line 1)))))
    (and where (goto-char where))))

(defun scalpello-app--redraw ()
  "Rewrite the buffer from the model, and put point back on its row."
  (let* ((screen (scalpello-sdk-app-app-screen scalpello-app--app scalpello-app--model))
         (key (get-text-property (line-beginning-position) 'scalpello-key))
         (inhibit-read-only t))
    (setq scalpello-app--screen screen)
    (erase-buffer)
    (insert (propertize (nth 1 screen) 'face 'bold))
    (dolist (row (nth 2 screen))
      (insert "\n" (propertize (nth 2 row) 'scalpello-key (nth 1 row))))
    ;; every key the screen names leads to the same command, which looks where point is
    (let ((map (make-sparse-keymap)))
      (set-keymap-parent map scalpello-app-mode-map)
      (dolist (a (append (cl-mapcan (lambda (r) (copy-sequence (nth 3 r))) (nth 2 screen))
                         (nth 3 screen)))
        (keymap-set map (nth 1 a) #'scalpello-app-key))
      (use-local-map map))
    (or (and key (scalpello-app--go-to-row key))
        (progn (goto-char (point-min)) (forward-line 1)))))

;;;; The loop: a step, its requests, the answers

(defun scalpello-app--step (step)
  "Take STEP from the core: the new model and the requests to carry out."
  (pcase-let ((`(step ,model ,requests) step))
    (setq scalpello-app--model model)
    (scalpello-app--redraw)
    (dolist (r requests)
      (scalpello-app--request r))))

(defun scalpello-app--deliver (buffer label data)
  "Bring the answer DATA, with its LABEL, back to the core of BUFFER."
  (when (buffer-live-p buffer)
    (with-current-buffer buffer
      (scalpello-app--step
       (scalpello-sdk-app-app-answer scalpello-app--app scalpello-app--model
                                     label (scalpello-app--datum data))))))

(defun scalpello-app--request (r)
  "Carry out the request R with what Emacs already has."
  (let ((buffer (current-buffer)))
    (pcase r
      (`(say ,s)
       (push s scalpello-app--said)
       (message "%s" s))
      (`(ask ,label ,what ,choices)
       (if scalpello-app--driven
           (setq scalpello-app--question (list label what choices))
         ;; Emacs does the asking: the minibuffer, with completion and only the allowed choices
         (scalpello-app--deliver
          buffer label (completing-read (concat what ": ") choices nil t))))
      (`(call ,label ,service ,arguments)
       (let ((function (alist-get service scalpello-app--services nil nil #'equal)))
         (unless function
           (user-error "Nobody answers the service «%s»" service))
         (funcall function arguments
                  (lambda (data) (scalpello-app--deliver buffer label data)))))
      (_ (error "The shell does not know this request: %S" r)))))

;;;; Commands

(defun scalpello-app-key (key)
  "Send the core the message the screen binds to KEY, where point is."
  (interactive (list (key-description (this-command-keys-vector))))
  (let ((action (cl-find key (scalpello-app--actions-here) :key #'cadr :test #'equal)))
    (unless action
      (user-error "Here %s does nothing" key))
    (scalpello-app--step
     (scalpello-sdk-app-app-pressed scalpello-app--app scalpello-app--model (nth 3 action)))))

(defun scalpello-app-start (name app services)
  "Open the application APP in a buffer called NAME.
SERVICES is an alist from service name to a function of two arguments:
the list of arguments, and the function to call with the answer."
  (let ((buffer (get-buffer-create name)))
    (with-current-buffer buffer
      (scalpello-app-mode)
      (setq scalpello-app--app app
            scalpello-app--services services
            scalpello-app--said nil
            scalpello-app--question nil)
      (scalpello-app--step (scalpello-sdk-app-app-start app)))
    (pop-to-buffer-same-window buffer)
    buffer))

;;;; Look and press: the application without a keyboard

(defun scalpello-app-look (&optional buffer)
  "What is seen in the application of BUFFER (or of the current buffer).
A plist: :title, :rows (each one KEY, CAPTION and its keys as pairs
\(KEY . NAME)), :anywhere (the keys that hold on every row), :point (the
key of the row point is on), :said (the last word said) and :question
\(WHAT and the CHOICES, if a question awaits an answer).  It is the
screen the core described, not the text read back from the buffer."
  (with-current-buffer (or buffer (current-buffer))
    (let ((keys (lambda (actions) (mapcar (lambda (a) (cons (nth 1 a) (nth 2 a))) actions))))
      (list :title (nth 1 scalpello-app--screen)
            :rows (mapcar (lambda (r) (list (nth 1 r) (nth 2 r) (funcall keys (nth 3 r))))
                          (nth 2 scalpello-app--screen))
            :anywhere (funcall keys (nth 3 scalpello-app--screen))
            :point (get-text-property (line-beginning-position) 'scalpello-key)
            :said (car scalpello-app--said)
            :question (and scalpello-app--question (cdr scalpello-app--question))))))

(defun scalpello-app-press (key &optional row buffer)
  "Press KEY in the application of BUFFER, after going to the row ROW.
The key goes through the buffer's keymap, as if it came from the
keyboard: what holds is what would hold for a person, Emacs's own keys
included.  Return what is seen afterwards."
  (with-current-buffer (or buffer (current-buffer))
    (when scalpello-app--question
      (user-error "A question is pending: %s" (nth 1 scalpello-app--question)))
    (when row
      (or (scalpello-app--go-to-row row)
          (user-error "There is no row «%s»" row)))
    (let ((command (key-binding (kbd key)))
          (scalpello-app--driven t))
      (cond ((eq command #'scalpello-app-key) (scalpello-app-key key))
            ((commandp command) (call-interactively command))
            (t (user-error "Here %s does nothing" key))))
    (scalpello-app-look)))

(defun scalpello-app-answer (answer &optional buffer)
  "Give ANSWER to the pending question in the application of BUFFER.
Only one of the offered choices is accepted, as in the minibuffer.
Return what is seen afterwards."
  (with-current-buffer (or buffer (current-buffer))
    (pcase-let ((`(,label ,what ,choices)
                 (or scalpello-app--question (user-error "No question is pending"))))
      (unless (member answer choices)
        (user-error "«%s» is not among the choices of «%s»: %s"
                    answer what (string-join choices ", ")))
      (setq scalpello-app--question nil)
      (let ((scalpello-app--driven t))
        (scalpello-app--deliver (current-buffer) label answer)))
    (scalpello-app-look)))

(provide 'scalpello-app)
;;; scalpello-app.el ends here
