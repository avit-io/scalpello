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
;; The answer is data: ("declared" NAME…), ("value" TERM TYPE) or ("ran" CODE OUTPUT ERRORS).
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
    "scalpello/mestica/shell")
  "The modules in scope on a line: the language, the SDK, the words of a shell.")

(defun scalpello-line--module (declarations)
  "The module a line is written after: the words, then DECLARATIONS."
  (concat "(require " (mapconcat #'identity scalpello-line-words " ") ")\n"
          (mapconcat #'identity declarations "\n") "\n"))

(defun scalpello-line-carry (declarations text ask give refuse)
  "Carry out TEXT, a line after DECLARATIONS; GIVE what it did, as Lisp data.
ASK carries out each request of its plan, as (ask R GIVE REFUSE); REFUSE
says why the kernel refused it, or why its plan failed."
  (require 'bottega)
  (require 'bottega-line)
  (let ((module (scalpello-line--module declarations)))
    (condition-case err
        (pcase (bottega-line nil module text)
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
