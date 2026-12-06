#lang racket/base
;; The Emacs Lisp examples of the documentation, evaluated while the site is built, like the Racket
;; ones in garzoncello: what is read under a line is what Emacs answered. An example that raises an
;; error stops the build.
;;
;;   @elisp|{(+ 1 2)
;;           (scalpello-state "harpoon.eld")}|
;;
;; Each block is a session of `emacs --batch -Q' with lisp/ on the load-path and the house libraries
;; loaded; the expressions of a block are evaluated in order, and definitions stay for those that
;; follow in the same block.
;; ponytail: one Emacs process per block; one for the whole site if the blocks become many.

(require racket/file
         racket/list
         racket/runtime-path
         racket/port
         racket/string
         racket/system
         scribble/manual)

(provide elisp elisp-string)

(define-runtime-path lisp-directory "../lisp")
;; bottega checks the modules the house libraries are made of (bottega-require): $BOTTEGA, as in
;; the Makefile, or a clone beside this repository.
(define-runtime-path beside "../../bottega")
(define bottega-lisp
  (let ([b (or (getenv "BOTTEGA") (path->string beside))])
    (path->string (build-path b "lisp"))))
;; Intonaco, which Scalpello starts from (the bench, tmux, Ocra): $INTONACO, or a clone beside.
(define-runtime-path intonaco-beside "../../intonaco")
(define intonaco-lisp
  (let ([i (or (getenv "INTONACO") (path->string intonaco-beside))])
    (path->string (build-path i "lisp"))))

;; The program Emacs runs: it reads the expressions one after the other from the text, and for each
;; prints the source and the value, separated by characters that do not occur in the text.
(define evaluator #<<ELISP
(let* ((text (with-temp-buffer (insert-file-contents (car command-line-args-left)) (buffer-string)))
       (pos 0))
  (setq command-line-args-left nil)
  (dolist (m '(scalpello-harpoon-core scalpello-harpoon intonaco-tmux intonaco-ocra intonaco-bench scalpello-sdk scalpello-sdk-fake-buffer scalpello-commands scalpello-tavole)) (require m))
  (while (string-match "[^ \t\n]" text pos)
    (let* ((form (read-from-string text pos))
           (source (string-trim (substring text pos (cdr form))))
           (value (eval (car form) t)))
      (princ (concat source "\x1f" (let ((print-escape-newlines t)) (prin1-to-string value)) "\x1e"))
      (setq pos (cdr form)))))
ELISP
  )

(define (evaluate text)
  (define file (make-temporary-file "scalpello-example-~a.el"))
  (call-with-output-file file #:exists 'truncate
    (λ (o) (write-string text o)))
  (define errors (open-output-string))
  (define output
    (with-output-to-string
      (λ ()
        (parameterize ([current-error-port errors])
          (unless (system* (find-executable-path "emacs")
                           "--batch" "-Q" "-L" (path->string lisp-directory) "-L" bottega-lisp "-L" intonaco-lisp
                           "--eval" evaluator (path->string file))
            (error 'elisp "the example does not evaluate:\n~a\n~a" text (get-output-string errors)))))))
  (delete-file file)
  (for/list ([pair (string-split output "\x1e")]
             #:unless (string=? (string-trim pair) ""))
    (string-split pair "\x1f" #:trim? #f)))

;; As at the prompt: the line written, then the answer.
(define (elisp . pieces)
  (define lines
    (for/list ([r (evaluate (apply string-append pieces))])
      ;; the lines after the first shift as much as «› », so the form stays aligned
      (string-append "› " (string-replace (car r) "\n" "\n  ") "\n  ⇒ " (cadr r))))
  (apply verbatim (add-between lines "\n")))

(define (add-between l sep)
  (if (or (null? l) (null? (cdr l)))
      l
      (list* (car l) sep (add-between (cdr l) sep))))

;; The value of the last expression of TEXT, a string, as text: what Emacs knows, shown as it is.
(define (elisp-string text)
  (read (open-input-string (cadr (last (evaluate text))))))
