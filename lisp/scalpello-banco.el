;;; scalpello-banco.el --- Banco without a screen: a script  -*- lexical-binding: t; -*-

;;; Commentary:
;; A script of banco is a file of lines of bottega, as one writes them at its prompt
;; (core/banco.bot).  Run without a screen it is the same application, (script LINES), opened
;; as any plan opens an application; what it finishes with is printed, and the exit code says
;; whether every line went well.
;;
;;   emacs --batch -l scalpello-banco -f scalpello-banco-batch SCRIPT
;;
;; There is nothing here that banco does not do with a screen: the lines are checked by the
;; kernel, their plans followed by the same executor.  This file only splits the script into
;; its lines and writes what came back.

;;; Code:

(require 'cl-lib)
(require 'scalpello-tavole)
(require 'scalpello-banco-core)

(defun scalpello-banco-lines (text)
  "The lines of a script TEXT: each form at the top, as it is written.
A claim and the form after it, its define, are one line."
  (with-temp-buffer
    (insert text)
    (let ((table (make-syntax-table lisp-data-mode-syntax-table)))
      (modify-syntax-entry ?\[ "(]" table)
      (modify-syntax-entry ?\] ")[" table)
      (set-syntax-table table))
    (goto-char (point-min))
    ;; #!/usr/bin/env banco: for the shell that started it, not a line
    (when (looking-at-p "#!") (forward-line 1))
    (let (lines)
      (while (progn (forward-comment (buffer-size)) (not (eobp)))
        (let ((start (point)))
          (forward-sexp)
          ;; a claim waits for its define: they are one line
          (when (save-excursion (goto-char start) (looking-at-p "(claim\\_>"))
            (forward-comment (buffer-size))
            (forward-sexp))
          (push (buffer-substring-no-properties start (point)) lines)))
      (nreverse lines))))

(defun scalpello-banco-run (lines &optional wait)
  "Open (script LINES) of core/banco.bot and wait for what it finishes with.
It asks in the name of the tavola banco: its need is shell.  The value:
\(OK . ENTRIES), OK non-nil if every line went well; an entry is (LINE KIND
. WHAT), as `scalpello-banco-entry' writes it.  WAIT is how many seconds to
wait at most, 600 by default."
  (let* ((outcome nil)
         (deadline (+ (float-time) (or wait 600)))
         (tavola (or (cdr (assoc "banco" scalpello-tavole)) (error "banco: the tavola is not hung")))
         (needs (scalpello-affresco-tavola-Tavola.needs tavola)))
    (save-window-excursion
      (scalpello-app-start (generate-new-buffer-name "*banco*")
                           (scalpello-banco-core-script lines) nil nil
                           (scalpello-tavole--roots "banco" needs)
                           tavola (scalpello-tavole--given "banco" needs)
                           (cons (lambda (r) (setq outcome (cons 'given r)))
                                 (lambda (why) (setq outcome (cons 'refused why))))))
    (while (and (not outcome) (< (float-time) deadline))
      (accept-process-output nil 0.05))
    (pcase outcome
      (`(given transcript ,ok ,entries) (cons ok (mapcar #'scalpello-banco-entry entries)))
      (`(refused . ,why) (error "banco: %s" why))
      (_ (error "banco: no answer in %s seconds" (or wait 600))))))

(defun scalpello-banco-entry (e)
  "An Entry of core/banco.bot, as it comes from Emacs Lisp: (LINE KIND . WHAT)."
  (pcase e
    (`(entry ,line (declared ,names)) (cons line (cons "declared" names)))
    (`(entry ,line (valued ,v ,type)) (list line "value" v type))
    (`(entry ,line (ran ,code ,output ,errors)) (list line "ran" code output errors))
    (`(entry ,line (refused ,why)) (list line "refused" why))))

(defun scalpello-banco-print (entries)
  "Write what each line did, as the page shows it: errors on standard error."
  (dolist (e entries)
    (pcase e
      (`(,_ "ran" ,_ ,output ,errors)
       (princ output)
       (unless (string-empty-p errors) (message "%s" (string-trim-right errors))))
      (`(,_ "value" ,term ,type) (princ (format "%s : %s\n" term type)))
      (`(,_ "declared" . ,_) nil)
      (`(,line "refused" ,why) (message "%s\n%s" line why)))))

(defun scalpello-banco-batch ()
  "Run the script named on the command line; exit with 0 if every line went well.
emacs --batch -l scalpello-banco -f scalpello-banco-batch SCRIPT"
  (let* ((file (pop command-line-args-left))
         (lines (scalpello-banco-lines (with-temp-buffer (insert-file-contents file) (buffer-string))))
         (scalpello-tavole-roots (cons (list "banco" (cons "sessions" temporary-file-directory))
                                       scalpello-tavole-roots)))
    (unless scalpello-tavole (scalpello-tavole-hang))
    (pcase-let ((`(,ok . ,entries) (scalpello-banco-run lines)))
      (scalpello-banco-print entries)
      (kill-emacs (if ok 0 1)))))

(provide 'scalpello-banco)
;;; scalpello-banco.el ends here
