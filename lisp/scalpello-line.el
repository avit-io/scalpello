;;; scalpello-line.el --- A line of bottega, carried out  -*- lexical-binding: t; -*-

;;; Commentary:
;; The request (line DECLARATIONS TEXT) of sdk/request.bot: what banco asks for every line
;; written at its prompt (core/banco.bot).  Emacs has bottega's kernel, and this is it offered
;; as a request, like a file or a process.
;;
;; The line is checked after the declarations, with the words of a shell in scope
;; (mestica/shell.bot); then, by its type:
;;
;; - declarations: checked with the rest, and that is all;
;; - a plan, Cmd A: followed by the same executor as every application, asking the same
;;   requests in the same buffer, so permitted or refused as any other; what it answers is
;;   written as a term of A;
;; - processes, Proc: run, as the plan (ended LINE) of mestica/shell.bot;
;; - anything else: computed, and written as a term.
;;
;; (load "FILE") is a line too: FILE holds declarations, and they count as written here, then
;; and at every line after, read again each time: change the file, and the next line sees it.
;;
;; The answer is data: ("declared" NAME…), ("loaded" FILE NAME…), ("value" TERM TYPE) or
;; ("ran" CODE OUTPUT ERRORS).
;; A line the kernel refuses, or whose plan fails, refuses the request, with why.

;;; Code:

(require 'cl-lib)
(require 'scalpello-plan)

(declare-function bottega-line "bottega-line" (path text line))
(declare-function bottega-line-value "bottega-line" (path text line type feature))
(declare-function bottega-show-value "bottega-line" (shape value))

(defconst scalpello-line-words
  '("bottega/lib/text" "scalpello/sdk/datum" "scalpello/sdk/request" "scalpello/mestica/plan"
    "scalpello/mestica/boundary" "scalpello/mestica/json" "scalpello/mestica/emacs"
    "scalpello/mestica/shell" "scalpello/core/disegno")
  "The modules in scope on a line: the language, the SDK, a shell's words, disegno.")

(defun scalpello-line-forms (text)
  "The forms of TEXT at the top, each as it is written; comments and #! left out.
A claim and the form after it, its define, are one."
  (with-temp-buffer
    (insert text)
    (let ((table (make-syntax-table lisp-data-mode-syntax-table)))
      (modify-syntax-entry ?\[ "(]" table)
      (modify-syntax-entry ?\] ")[" table)
      (set-syntax-table table))
    (goto-char (point-min))
    ;; #!/usr/bin/env banco: for the shell that started it, not a form
    (when (looking-at-p "#!") (forward-line 1))
    (let (forms)
      (while (progn (forward-comment (buffer-size)) (not (eobp)))
        (let ((start (point)))
          (forward-sexp)
          ;; a claim waits for its define: they are one
          (when (save-excursion (goto-char start) (looking-at-p "(claim\\_>"))
            (forward-comment (buffer-size))
            (forward-sexp))
          (push (buffer-substring-no-properties start (point)) forms)))
      (nreverse forms))))

(defun scalpello-line--loaded (line)
  "The file LINE loads, if it is (load \"FILE\"): its full name."
  (pcase (ignore-errors (car (read-from-string line)))
    (`(load ,(and file (pred stringp))) (expand-file-name file))))

(defun scalpello-line--expanded (declaration)
  "DECLARATION as the kernel reads it: a (load FILE) is what FILE holds, now."
  (let ((file (scalpello-line--loaded declaration)))
    (if file
        (with-temp-buffer
          (let ((coding-system-for-read 'utf-8)) (insert-file-contents file))
          (mapconcat #'identity (scalpello-line-forms (buffer-string)) "\n"))
      declaration)))

(defun scalpello-line--module (declarations)
  "The module a line is written after: the words, then DECLARATIONS."
  (concat "(require " (mapconcat #'identity scalpello-line-words " ") ")\n"
          (mapconcat #'scalpello-line--expanded declarations "\n") "\n"))

(defun scalpello-line-carry (declarations text ask give refuse)
  "Carry out TEXT, a line after DECLARATIONS; GIVE what it did, as Lisp data.
ASK carries out each request of its plan, as (ask R GIVE REFUSE); REFUSE
says why the kernel refused it, or why its plan failed."
  (require 'bottega)
  (require 'bottega-line)
  (let ((module (scalpello-line--module declarations))
        (file (scalpello-line--loaded text)))
    (condition-case err
        (pcase (if file
                   ;; a file of declarations: as if they were written here, one after the other
                   (let ((forms (with-temp-buffer
                                  (let ((coding-system-for-read 'utf-8)) (insert-file-contents file))
                                  (scalpello-line-forms (buffer-string)))))
                     (pcase (bottega-line nil module (mapconcat #'identity forms "\n"))
                       (`(declaration . ,named) `(loaded ,file . ,named))
                       (_ (signal 'bottega-error
                                  (list (format "%s: only declarations; a script runs with banco SCRIPT" file))))))
                 (bottega-line nil module text))
          (`(loaded ,file . ,named)
           (funcall give (cons "loaded" (cons file (delete-dups (mapcar (lambda (n) (format "%s" (cadr n))) named))))))
          (`(declaration . ,named)
           (funcall give (cons "declared" (delete-dups (mapcar (lambda (n) (format "%s" (cadr n))) named)))))
          (`(expression ,type ,head ,shape ,inner ,inner-shape)
           (pcase head
             ('Proc
              (scalpello-plan-follow
               (bottega-line-value nil module (format "(ended %s)" text) "(Cmd Out)" 'scalpello-line-session)
               ask
               (lambda (out) (funcall give (list "ran" (nth 1 out) (nth 2 out) (nth 3 out))))
               refuse))
             ('Cmd
              (scalpello-plan-follow
               (bottega-line-value nil module text type 'scalpello-line-session)
               ask
               (lambda (a) (funcall give (list "value" (bottega-show-value inner-shape a) inner)))
               refuse))
             (_
              (funcall give (list "value"
                                  (bottega-show-value
                                   shape (bottega-line-value nil module text type 'scalpello-line-session))
                                  type))))))
      (bottega-error (funcall refuse (cadr err))))))

(provide 'scalpello-line)
;;; scalpello-line.el ends here
