;;; scalpello-asking.el --- The requests of the SDK, carried out by Emacs  -*- lexical-binding: t; -*-

;;; Commentary:
;; sdk/request.bot says what can be asked of Emacs; this file does it,
;; once, for every application.  Each request is a few lines of what
;; Emacs already has: `directory-files', `insert-file-contents',
;; `write-region', `rename-file', `make-process', `json-parse-string' and
;; `json-serialize', mail-utils and rfc2047
;; and mm-decode to read a letter, `send-mail-function' to send one,
;; `file-notify-add-watch' to hear a directory.
;;
;; What is not here cannot be asked.  No request deletes a file, none
;; hands a line to a shell (a program gets its arguments as a list), and
;; a file is always a place inside a root: a name of the application's,
;; which the shell maps to a directory when the page opens.  Every name
;; leading down from the root is checked here, in one place: none is
;; empty, «.», «..», or has a «/».  This file is trusted; its tests
;; compare it with the fake world, request by request.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'filenotify)
(require 'json)
(require 'mail-utils)
(require 'rfc2047)
(require 'mm-decode)
(require 'message)
(require 'url)
(require 'url-util)

(defvar scalpello-asking-send-function #'scalpello-asking--send-with-emacs
  "Function (TEXT) that sends the letter TEXT, headers and body.
The default hands it to `send-mail-function', as `message-mode' would.")

;;;; Places

(defun scalpello-asking--path (roots root steps)
  "The file of the place ROOT and STEPS, with ROOTS an alist NAME → directory.
Signal an error if the root is unknown or a step would lead out of it."
  (let ((dir (or (cdr (assoc root roots)) (error "No root «%s»" root))))
    (dolist (s steps)
      (when (or (not (stringp s)) (member s '("" "." "..")) (string-search "/" s))
        (error "«%s» is not a name inside a root" s)))
    (expand-file-name (string-join steps "/") (file-name-as-directory (expand-file-name dir)))))

(defun scalpello-asking--place (roots place)
  "The file of PLACE, (place ROOT STEPS), inside ROOTS."
  (pcase place
    (`(place ,root ,steps) (scalpello-asking--path roots root steps))
    (_ (error "Not a place: %S" place))))

;;;; Letters, as Emacs reads and writes them

(defun scalpello-asking--header (name)
  "The header NAME of the letter in the current buffer, decoded; \"\" if none.
The buffer holds the letter's bytes: a header written in 8 bits is taken
as UTF-8, one encoded as RFC 2047 is decoded as it says."
  (save-excursion
    (save-restriction
      (goto-char (point-min))
      (narrow-to-region (point-min) (if (search-forward "\n\n" nil t) (point) (point-max)))
      (let ((value (mail-fetch-field name)))
        (if value (rfc2047-decode-string (decode-coding-string value 'utf-8)) "")))))

(defun scalpello-asking--addresses (field)
  "The addresses in FIELD, a header."
  (delq nil (mapcar #'cadr (mail-extract-address-components field t))))

(defun scalpello-asking--plain (handle)
  "The first text/plain part of HANDLE, as `mm-dissect-buffer' gives it."
  (cond ((null handle) nil)
        ((stringp (car handle)) (cl-some #'scalpello-asking--plain (cdr handle)))
        ((bufferp (car handle))
         (and (equal (mm-handle-media-type handle) "text/plain") handle))))

(defun scalpello-asking--text-of (part)
  "The text of PART, a text/plain part.
Its transfer encoding is undone, and its charset decoded."
  (let ((charset (mail-content-type-get (mm-handle-type part) 'charset)))
    (string-trim-right
     (decode-coding-string (mm-get-part part)
                           (or (and charset (mm-charset-to-coding-system charset nil t))
                               'utf-8)))))

(defun scalpello-asking--parse (text)
  "TEXT, a letter: (FROM TO SUBJECT DATE TIME MESSAGE-ID BODY).
A letter is bytes, each part in its own charset: TEXT goes back to the
bytes it was read from, and Emacs's MIME library decodes it."
  (with-temp-buffer
    (set-buffer-multibyte nil)
    (insert (encode-coding-string text 'utf-8))
    (let* ((date (scalpello-asking--header "Date"))
           (time (ignore-errors (date-to-time date)))
           (handle (save-excursion (mm-dissect-buffer t t)))
           (plain (scalpello-asking--plain handle)))
      (prog1
          (list (or (car (scalpello-asking--addresses (scalpello-asking--header "From"))) "")
                (scalpello-asking--addresses (scalpello-asking--header "To"))
                (scalpello-asking--header "Subject")
                (if time (format-time-string "%b %d" time) "")
                (if time (time-convert time 'integer) 0)
                (scalpello-asking--header "Message-ID")
                (if plain (scalpello-asking--text-of plain) ""))
        (when handle (mm-destroy-parts handle))))))

(defun scalpello-asking--compose (from to subject answering body)
  "A letter FROM to TO about SUBJECT, saying BODY.
ANSWERING is the Message-ID of the letter it answers, or \"\"."
  (concat "From: " from "\n"
          "To: " (string-join to ", ") "\n"
          "Subject: " (rfc2047-encode-string subject) "\n"
          "Date: " (message-make-date) "\n"
          (if (string-empty-p answering) ""
            (concat "In-Reply-To: " answering "\nReferences: " answering "\n"))
          "MIME-Version: 1.0\nContent-Type: text/plain; charset=utf-8\n"
          "Content-Transfer-Encoding: 8bit\n\n" body "\n"))

(defun scalpello-asking--send-with-emacs (text)
  "Send TEXT, a letter, with `send-mail-function', as `message-mode' would."
  (with-temp-buffer
    (insert text)
    (goto-char (point-min))
    (when (search-forward "\n\n" nil t)
      (replace-match (concat "\n" mail-header-separator "\n")))
    (funcall send-mail-function)))

;;;; The network, and JSON

(defvar scalpello-asking-fetch-function #'scalpello-asking--fetch
  "Function (URL QUERY GIVE REFUSE) that fetches URL.
QUERY is a list of pairs (KEY . VALUE).  GIVE gets the body, whatever
the status; REFUSE the reason, if nothing answered.  Tests replace it.")

(defun scalpello-asking--fetch (url query give refuse)
  "Fetch URL with QUERY, without waiting.
`url-retrieve' calls back when the answer is there."
  (let ((full (concat url "?" (url-build-query-string
                               (mapcar (lambda (p) (list (car p) (cdr p))) query))))
        (silence "no answer"))
    (condition-case err
        (url-retrieve
         full
         (lambda (_status)
           (let ((buffer (current-buffer)))
             (goto-char (point-min))
             ;; whatever the status, what the server wrote says it best
             (if (re-search-forward "\n\r?\n" nil t)
                 (let ((body (decode-coding-string
                              (buffer-substring-no-properties (point) (point-max)) 'utf-8)))
                   (kill-buffer buffer)
                   (funcall give body))
               (kill-buffer buffer)
               (funcall refuse silence))))
         nil t t)
      (error (funcall refuse (error-message-string err))))))

(defun scalpello-asking--json (value)
  "VALUE, as `json-parse-string' gives it, in the shape sdk/request.bot describes.
Every compound value carries its tag, so that nothing is ambiguous; the
members of an object keep their order."
  (cond ((stringp value) value)
        ((natnump value) value)
        ((null value) nil)
        ((vectorp value) (cons "[" (mapcar #'scalpello-asking--json value)))
        ((hash-table-p value)
         (let (members)
           (maphash (lambda (k v) (push (cons k (scalpello-asking--json v)) members)) value)
           (cons "{" (nreverse members))))
        ((eq value t) (cons "#" "true"))
        ((eq value :false) (cons "#" "false"))
        (t (cons "#" (format "%s" value)))))

;;;; JSON, written back

(defun scalpello-asking--lisp (d)
  "D, a Datum of bottega in a request, as the Lisp value it stands for."
  (pcase d
    (`(none) nil)
    (`(text ,s) s)
    (`(number ,n) n)
    (`(cell ,a ,b) (cons (scalpello-asking--lisp a) (scalpello-asking--lisp b)))
    (_ (error "Not a datum: %S" d))))

(defun scalpello-asking--unjson (value)
  "VALUE, in the shape of `scalpello-asking--json', for `json-serialize'."
  (pcase value
    ((pred stringp) value)
    ((pred natnump) value)
    ('nil :null)
    (`("[" . ,items) (vconcat (mapcar #'scalpello-asking--unjson items)))
    (`("{" . ,members)
     ;; a hash table keeps its keys in the order they were put: the members' own
     (let ((table (make-hash-table :test 'equal)))
       (dolist (m members table)
         (puthash (car m) (scalpello-asking--unjson (cdr m)) table))))
    (`("#" . "true") t)
    (`("#" . "false") :false)
    (`("#" . ,written) (let ((n (string-to-number written)))
                         (if (equal (number-to-string n) written) n
                           (error "«%s» is not a JSON number" written))))
    (_ (error "Not a JSON datum: %S" value))))

(defun scalpello-asking--json-text (value)
  "VALUE, a JSON datum, as JSON text: one member a line, a newline at the end."
  (with-temp-buffer
    ;; json-serialize gives UTF-8 bytes: decoded, the buffer holds characters
    (insert (decode-coding-string
             (json-serialize (scalpello-asking--unjson value) :null-object :null :false-object :false)
             'utf-8))
    (json-pretty-print-buffer)
    (goto-char (point-max))
    (insert "\n")
    (buffer-string)))

;;;; A process

(defvar scalpello-asking-run-function #'scalpello-asking--run
  "Function (PROGRAM ARGUMENTS DIRECTORY GIVE REFUSE) that runs a program.
GIVE gets (CODE OUTPUT) when it ends.  The tests put a pretend kubectl
here (roundtrip/fake-cluster.el).")

(defun scalpello-asking--run (program arguments directory give refuse)
  "Run PROGRAM with ARGUMENTS in DIRECTORY, no shell.
GIVE its code and output when it ends; REFUSE if it cannot start."
  (let ((output (generate-new-buffer " *scalpello-run*"))
        (default-directory (file-name-as-directory (expand-file-name directory))))
    (condition-case err
        (make-process
         :name program :buffer output :command (cons program arguments) :noquery t
         :sentinel (lambda (process _event)
                     (unless (process-live-p process)
                       (let ((said (with-current-buffer output (buffer-string))))
                         (kill-buffer output)
                         (funcall give (list (process-exit-status process) said))))))
      (error (kill-buffer output)
             (funcall refuse (error-message-string err))))))

;;;; Processes, as a shell joins them

;; A Proc (sdk/request.bot) is a description: (exec PROGRAM WORDS), (into A B), (write-to FILE
;; P), (append-to FILE P), (read-from FILE P).  Each program is a process of its own, no shell
;; between them: what one writes is sent to the next as it comes, and a file is read or written
;; by Emacs.  What they say on their error stream is kept apart.

(defun scalpello-asking--start (p sink done errors)
  "Start the processes of P: SINK gets what they write, DONE the code of the last.
ERRORS is the process their error streams go to.  Return the function that feeds
P what it reads: a text, or the symbol eof."
  (pcase p
    (`(exec ,program ,words)
     (let ((process (make-process
                     :name program :command (cons program words) :connection-type 'pipe :noquery t
                     :stderr errors
                     :filter (lambda (_process text) (funcall sink text))
                     :sentinel (lambda (process _event)
                                 (unless (process-live-p process)
                                   (funcall done (process-exit-status process)))))))
       (lambda (input)
         (when (process-live-p process)
           (if (eq input 'eof) (process-send-eof process) (process-send-string process input))))))
    (`(into ,a ,b)
     (let ((to-b (scalpello-asking--start b sink done errors)))
       (scalpello-asking--start a (lambda (text) (funcall to-b text)) (lambda (_code) (funcall to-b 'eof))
                                errors)))
    (`(,(and how (or 'write-to 'append-to)) ,file ,q)
     (let ((target (expand-file-name file)))
       (when (eq how 'write-to) (write-region "" nil target nil 'silent))
       (scalpello-asking--start q (lambda (text) (write-region text nil target t 'silent)) done errors)))
    (`(read-from ,file ,q)
     (let ((to-q (scalpello-asking--start q sink done errors)))
       (funcall to-q (with-temp-buffer (insert-file-contents (expand-file-name file)) (buffer-string)))
       (funcall to-q 'eof)
       #'ignore))
    (_ (error "This is not a description of processes: %S" p))))

(defun scalpello-asking-processes (p give refuse)
  "Run P, a Proc, in the current directory; GIVE (CODE OUTPUT ERRORS) at the end.
REFUSE if a program cannot start."
  (let* ((output nil)
         (errors (generate-new-buffer " *scalpello-errors*"))
         (stream (make-pipe-process :name "errors" :buffer errors :noquery t :sentinel #'ignore)))
    (condition-case err
        (let ((feed (scalpello-asking--start
                     p
                     (lambda (text) (push text output))
                     (lambda (code)
                       ;; the error stream may still have something to say: let it
                       (run-at-time 0 nil
                                    (lambda ()
                                      (let ((said (with-current-buffer errors (buffer-string))))
                                        (delete-process stream)
                                        (kill-buffer errors)
                                        (funcall give (list code (apply #'concat (nreverse output)) said))))))
                     stream)))
          (funcall feed 'eof))
      (error (delete-process stream)
             (when (buffer-live-p errors) (kill-buffer errors))
             (funcall refuse (error-message-string err))))))

;;;; Carrying out a request

(defvar scalpello-asking--counter 0 "For fresh names that do not clash.")

(defun scalpello-asking (roots r give refuse)
  "Carry out R, a request of sdk/request.bot, inside ROOTS.
GIVE is called with the answer as a Lisp value, REFUSE with a reason.
Return nil if R is not one of the requests carried out here."
  (let ((file (lambda (place) (scalpello-asking--place roots place))))
    (pcase r
      (`(list-files ,p)
       (let ((dir (funcall file p)))
         (funcall give (and (file-directory-p dir) (directory-files dir nil "\\`[^.]")))))
      (`(read-file ,p)
       (funcall give (with-temp-buffer
                       (let ((coding-system-for-read 'utf-8))
                         (insert-file-contents (funcall file p)))
                       (buffer-string))))
      (`(write-file ,p ,text)
       (let ((target (funcall file p))
             (coding-system-for-write 'utf-8))
         (make-directory (file-name-directory target) t)
         (write-region text nil target nil 'silent)
         (funcall give nil)))
      (`(move-file ,root ,from ,to)
       (let ((target (scalpello-asking--path roots root to)))
         (make-directory (file-name-directory target) t)
         ;; never over another file: rename-file refuses that
         (rename-file (scalpello-asking--path roots root from) target)
         (funcall give nil)))
      (`(edit-file ,p)
       (pop-to-buffer (find-file-noselect (funcall file p)))
       (funcall give nil))
      (`(fresh-name)
       (funcall give (format "%d.M%dP%dQ%d.%s" (time-convert nil 'integer) (random 1000000)
                             (emacs-pid) (cl-incf scalpello-asking--counter) (system-name))))
      (`(run-process ,program ,arguments)
       (funcall scalpello-asking-run-function program arguments default-directory give refuse))
      (`(run-in ,p ,program ,arguments)
       (let ((dir (funcall file p)))
         (unless (file-directory-p dir) (error "No directory %s" dir))
         (funcall scalpello-asking-run-function program arguments dir give refuse)))
      (`(parse-letter ,text) (funcall give (scalpello-asking--parse text)))
      (`(compose-letter ,from ,to ,subject ,answering ,body)
       (funcall give (scalpello-asking--compose from to subject answering body)))
      (`(get-url ,url ,query)
       (funcall scalpello-asking-fetch-function url
                (mapcar (lambda (p) (pcase p
                                      (`(cell (text ,k) (text ,v)) (cons k v))
                                      (_ (error "Not a (key . value) of a query: %S" p))))
                        query)
                give refuse))
      (`(clock) (funcall give (time-convert nil 'integer)))
      (`(parse-json ,text)
       (funcall give (scalpello-asking--json
                      (json-parse-string text :object-type 'hash-table :array-type 'array
                                         :null-object nil :false-object :false))))
      (`(json-text ,value) (funcall give (scalpello-asking--json-text (scalpello-asking--lisp value))))
      (`(match-regexp ,regexp ,text)
       (funcall give (and (string-match regexp text) (match-string 1 text))))
      (`(parse-data ,text)
       (funcall give (car (read-from-string text))))
      (`(sort-texts ,texts) (funcall give (sort (copy-sequence texts) #'string<)))
      (`(send-letter ,text)
       (funcall scalpello-asking-send-function text)
       (funcall give nil))
      ;; a shell: the directory and the variables are those of the current buffer
      (`(run-proc ,p) (scalpello-asking-processes p give refuse))
      (`(names-matching ,pattern)
       (funcall give (sort (mapcar (lambda (f) (file-relative-name f default-directory))
                                   (file-expand-wildcards pattern t))
                           #'string<)))
      (`(change-directory ,d)
       (let ((dir (file-name-as-directory (expand-file-name (substitute-in-file-name d)))))
         (unless (file-directory-p dir) (error "No directory %s" d))
         (setq default-directory dir)
         (funcall give (directory-file-name dir))))
      (`(directory) (funcall give (directory-file-name (expand-file-name default-directory))))
      (`(set-variable ,k ,v)
       (unless (local-variable-p 'process-environment)
         (setq-local process-environment (copy-sequence process-environment)))
       (setenv k v)
       (funcall give nil))
      (`(variable ,k) (funcall give (getenv k)))
      (`(visit ,file)
       (pop-to-buffer (find-file-noselect (expand-file-name file)))
       (funcall give nil))
      (_ (setq r nil)))
    (and r t)))

;;;; Listening to a directory

(defun scalpello-asking-watch (roots)
  "The source \"files/watch\" inside ROOTS: arguments are a root and steps.
It emits when a file of that directory arrives, moves or changes; a
directory that is not there is heard as silent, and is not made."
  (lambda (arguments emit)
    (let ((dir (scalpello-asking--path roots (car arguments) (cdr arguments))))
      ;; a directory that is not there is not made: listening changes nothing in the world
      (if (not (file-directory-p dir))
          #'ignore
        (let ((watch (file-notify-add-watch dir '(change) (lambda (_event) (funcall emit nil)))))
          (lambda () (file-notify-rm-watch watch)))))))

(defun scalpello-asking-lines (arguments emit)
  "The source \"process/lines\": ARGUMENTS are a program and its arguments.
It runs the program, no shell, and emits each line it writes, as a text;
when the program ends, it emits nothing more.  Return the function that
stops it."
  (let* ((pending "")
         (process (make-process
                   :name (car arguments) :command arguments :connection-type 'pipe :noquery t
                   :filter (lambda (_process output)
                             (let ((lines (split-string (concat pending output) "\n")))
                               (setq pending (car (last lines)))
                               (dolist (line (butlast lines)) (funcall emit line))))
                   :sentinel #'ignore)))
    (lambda () (when (process-live-p process) (delete-process process)))))

(defvar scalpello-asking-json-function #'scalpello-asking--json-values
  "Function (ARGUMENTS EMIT) behind the source \"process/json\".
The tests put a pretend kubectl here (roundtrip/fake-cluster.el).")

(defun scalpello-asking-json (arguments emit)
  "The source \"process/json\": ARGUMENTS are a program and its arguments.
It runs the program, no shell, and emits each JSON value it writes, as
parse-json gives it, however many lines it takes.  When the program
ends it emits (\"end\" . LAST-WORDS): what it wrote that was not JSON,
an error usually, or \"\".  Return the function that stops it."
  (funcall scalpello-asking-json-function arguments emit))

(defun scalpello-asking--json-values (arguments emit)
  "Run ARGUMENTS, a program and its arguments; EMIT each JSON value, and the end."
  (let* ((buffer (generate-new-buffer " *scalpello-json*"))
         (stopped nil)
         (take (lambda ()
                 ;; every whole value at the start of the buffer, removed; what is left is the
                 ;; beginning of one still arriving, or words that are not JSON
                 (goto-char (point-min))
                 (while (condition-case nil
                            (let ((value (json-parse-buffer :object-type 'hash-table :array-type 'array
                                                            :null-object nil :false-object :false)))
                              (delete-region (point-min) (point))
                              (funcall emit (scalpello-asking--json value))
                              t)
                          (json-end-of-file nil)
                          (json-parse-error nil)))
                 (goto-char (point-max))))
         (process
          (make-process
           :name (car arguments) :buffer buffer :command arguments :noquery t :connection-type 'pipe
           :filter (lambda (process text)
                     (when (buffer-live-p (process-buffer process))
                       (with-current-buffer (process-buffer process)
                         (goto-char (point-max))
                         (insert text)
                         (funcall take))))
           :sentinel (lambda (process _event)
                       (unless (process-live-p process)
                         (let ((last-words (if (buffer-live-p buffer)
                                               (with-current-buffer buffer (string-trim (buffer-string)))
                                             "")))
                           (when (buffer-live-p buffer) (kill-buffer buffer))
                           (unless stopped (funcall emit (cons "end" last-words)))))))))
    (lambda ()
      (setq stopped t)
      (when (process-live-p process) (delete-process process)))))

(provide 'scalpello-asking)
;;; scalpello-asking.el ends here
