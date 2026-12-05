;;; scalpello-mail.el --- Mail, on a Maildir  -*- lexical-binding: t; -*-

;;; Commentary:
;; The shell of the mail (core/mail.rkt).  The letters are files in a
;; Maildir: a program of yours (mbsync, offlineimap) keeps it in step with
;; the server, and Emacs runs it when the page is reverted (g).  Every
;; service is a few lines of what Emacs already has: reading files and
;; their headers (mail-utils, rfc2047, mm-decode), renaming them, a
;; process, `filenotify' to hear what arrives, `message-mode' to write,
;; `send-mail-function' to send.
;;
;; A Maildir folder has three directories: new (arrived, not yet seen
;; by any program), cur (seen by a program), tmp (being written).  The
;; name of a file in cur ends with ":2," and its flags: S is seen, D a
;; draft.  The id of a letter is the name without that ending, so it
;; does not change when a flag does.
;;
;; Nothing here deletes a file.  The page archives (the file moves) and
;; files what was sent (it moves too); a draft is a file, written here
;; or edited in its own buffer.  Sending checks, while running, that the
;; draft still has the recipients the person confirmed.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'filenotify)
(require 'mail-utils)
(require 'rfc2047)
(require 'mm-decode)
(require 'message)
(require 'scalpello-app)
(require 'scalpello-mail-core)

(defgroup scalpello-mail nil
  "Mail, on a Maildir."
  :group 'mail)

(defcustom scalpello-mail-directory "~/Mail"
  "The root of the Maildir: one directory per folder."
  :type 'directory)

(defcustom scalpello-mail-folders
  '(("inbox" . "INBOX") ("archive" . "Archive") ("drafts" . "Drafts") ("sent" . "Sent"))
  "The folders the page uses, and their directory under `scalpello-mail-directory'."
  :type '(alist :key-type string :value-type string))

(defcustom scalpello-mail-sync-command '("mbsync" "-a")
  "The command that brings the Maildir in step with the server; nil for none."
  :type '(choice (repeat string) (const nil)))

(defcustom scalpello-mail-body-lines 40
  "How many lines of a letter the page shows; e on a draft opens all of it."
  :type 'natnum)

(defvar scalpello-mail-send-function #'scalpello-mail--send-with-emacs
  "Function (TEXT) that sends the letter TEXT, headers and body.
The default hands it to `send-mail-function', as `message-mode' would.")

;;;; Folders and files

(defun scalpello-mail--folder (key)
  "The directory of the folder KEY (\"inbox\", \"drafts\"...)."
  (file-name-as-directory
   (expand-file-name (or (cdr (assoc key scalpello-mail-folders))
                         (error "No folder «%s»" key))
                     scalpello-mail-directory)))

(defun scalpello-mail--id (file)
  "The id of FILE: its name, without the flags."
  (replace-regexp-in-string ":2,[A-Za-z]*\\'" "" (file-name-nondirectory file)))

(defun scalpello-mail--files (key)
  "The files of the folder KEY, in new and in cur."
  (cl-loop for sub in '("new" "cur")
           for dir = (expand-file-name sub (scalpello-mail--folder key))
           when (file-directory-p dir)
           append (directory-files dir t "\\`[^.]")))

(defun scalpello-mail--seen-p (file)
  "Non-nil if FILE is in cur and has the flag S."
  (and (string-match ":2,\\([A-Za-z]*\\)\\'" file)
       (string-search "S" (match-string 1 file))
       (equal (file-name-nondirectory (directory-file-name (file-name-directory file))) "cur")))

(defun scalpello-mail--find (id)
  "The folder and the file of the letter ID: (KEY . FILE), or nil."
  (cl-loop for (key . _) in scalpello-mail-folders
           for file = (cl-find id (scalpello-mail--files key)
                               :key #'scalpello-mail--id :test #'equal)
           when file return (cons key file)))

(defun scalpello-mail--flagged (file flag)
  "The name of FILE in cur, with FLAG added to its flags."
  (let* ((flags (if (string-match ":2,\\([A-Za-z]*\\)\\'" file) (match-string 1 file) ""))
         (all (concat (sort (delete-dups (append flags flag nil)) #'<))))
    (concat (scalpello-mail--id file) ":2," all)))

(defun scalpello-mail--move (file key &optional flag)
  "Move FILE into cur of the folder KEY, adding FLAG if given.
Return the new name."
  (let ((target (expand-file-name (scalpello-mail--flagged file (or flag ""))
                                  (expand-file-name "cur" (scalpello-mail--folder key)))))
    (make-directory (file-name-directory target) t)
    (unless (equal file target) (rename-file file target))
    target))

;;;; Reading a letter

(defun scalpello-mail--plain (handle)
  "The first text/plain part of HANDLE, as `mm-dissect-buffer' gives it."
  (cond ((null handle) nil)
        ((stringp (car handle)) (cl-some #'scalpello-mail--plain (cdr handle)))
        ((bufferp (car handle))
         (and (equal (mm-handle-media-type handle) "text/plain") handle))))

(defun scalpello-mail--header (name)
  "The header NAME of the letter in the current buffer, decoded; \"\" if none."
  (save-excursion
    (save-restriction
      (goto-char (point-min))
      (narrow-to-region (point-min) (if (search-forward "\n\n" nil t) (point) (point-max)))
      (let ((value (mail-fetch-field name)))
        (if value (rfc2047-decode-string value) "")))))

(defun scalpello-mail--addresses (field)
  "The addresses in FIELD, a header."
  (delq nil (mapcar #'cadr (mail-extract-address-components field t))))

(defun scalpello-mail--body ()
  "The text of the letter in the current buffer: its first plain part."
  (let* ((handle (save-excursion (mm-dissect-buffer t t)))
         (plain (scalpello-mail--plain handle)))
    (unwind-protect
        (if plain
            (with-temp-buffer (mm-insert-part plain) (buffer-string))
          "")
      (when handle (mm-destroy-parts handle)))))

(defun scalpello-mail--first-lines (text)
  "TEXT, cut to `scalpello-mail-body-lines' lines."
  (let ((lines (split-string (string-trim-right text) "\n")))
    (if (> (length lines) scalpello-mail-body-lines)
        (concat (string-join (seq-take lines scalpello-mail-body-lines) "\n") "\n...")
      (string-join lines "\n"))))

(defun scalpello-mail--letter (file)
  "FILE as the core reads a letter, and its time.
The letter is (ID FROM TO SUBJECT DATE SEEN BODY)."
  (with-temp-buffer
    (insert-file-contents file nil 0 500000)
    (let* ((date (scalpello-mail--header "Date"))
           (time (ignore-errors (date-to-time date))))
      (cons (list (scalpello-mail--id file)
                  (or (car (scalpello-mail--addresses (scalpello-mail--header "From"))) "")
                  (scalpello-mail--addresses (scalpello-mail--header "To"))
                  (scalpello-mail--header "Subject")
                  (if time (format-time-string "%b %d" time) "")
                  (if (scalpello-mail--seen-p file) 1 0)
                  (scalpello-mail--first-lines (scalpello-mail--body)))
            (or time 0)))))

(defun scalpello-mail--letters (key)
  "The letters of the folder KEY, the newest first."
  (mapcar #'car
          (sort (mapcar #'scalpello-mail--letter (scalpello-mail--files key))
                (lambda (a b) (time-less-p (cdr b) (cdr a))))))

;;;; The services

(defun scalpello-mail--read (_arguments give _refuse)
  "The service \"mail/read\": GIVE the inbox and the drafts."
  (funcall give (list (scalpello-mail--letters "inbox") (scalpello-mail--letters "drafts"))))

(defun scalpello-mail--sync (_arguments give refuse)
  "The service \"mail/sync\": run `scalpello-mail-sync-command'.
GIVE when it is done; REFUSE with the last thing it said, if it fails."
  (if (null scalpello-mail-sync-command)
      (funcall give nil)
    (let ((output (generate-new-buffer " *mail-sync*")))
      (condition-case err
          (make-process
           :name "mail-sync" :buffer output :command scalpello-mail-sync-command
           :noquery t
           :sentinel (lambda (process _event)
                       (unless (process-live-p process)
                         (let ((said (with-current-buffer output
                                       (string-trim (buffer-string)))))
                           (kill-buffer output)
                           (if (zerop (process-exit-status process))
                               (funcall give nil)
                             (funcall refuse (if (string-empty-p said)
                                                 (format "%s failed" (car scalpello-mail-sync-command))
                                               (car (last (split-string said "\n"))))))))))
        (error (kill-buffer output)
               (funcall refuse (error-message-string err)))))))

(defun scalpello-mail--seen (arguments give refuse)
  "The service \"mail/seen\": the letter of ARGUMENTS gets the flag S.
GIVE when it has; REFUSE if there is no such letter."
  (pcase (scalpello-mail--find (car arguments))
    (`(,key . ,file) (scalpello-mail--move file key "S") (funcall give nil))
    (_ (funcall refuse (format "there is no letter %s" (car arguments))))))

(defun scalpello-mail--file (arguments give refuse)
  "The service \"mail/file\": ARGUMENTS are an id and a folder.
The letter moves there; GIVE when it has, or REFUSE."
  (pcase-let ((`(,id ,key) arguments))
    (pcase (scalpello-mail--find id)
      (`(,_ . ,file) (scalpello-mail--move file key (if (equal key "sent") "S" ""))
       (funcall give nil))
      (_ (funcall refuse (format "there is no letter %s" id))))))

(defun scalpello-mail--where (arguments give refuse)
  "The service \"mail/where\": GIVE the folder of the letter of ARGUMENTS.
REFUSE if there is none."
  (pcase (scalpello-mail--find (car arguments))
    (`(,key . ,_) (funcall give key))
    (_ (funcall refuse (format "there is no letter %s" (car arguments))))))

(defvar scalpello-mail--counter 0 "For names of new files that do not clash.")

(defun scalpello-mail--new-name ()
  "A name for a new file of a Maildir, as the Maildir convention makes it."
  (format "%d.M%dP%dQ%d.%s"
          (time-convert nil 'integer) (random 1000000) (emacs-pid)
          (cl-incf scalpello-mail--counter) (system-name)))

(defun scalpello-mail--draft (arguments give _refuse)
  "The service \"mail/draft\": write a draft, and GIVE its id.
ARGUMENTS are the recipients, the subject, the text, and the id of the
letter answered (or \"\").  The draft is a file in the drafts."
  (pcase-let* ((`(,to ,subject ,body ,answering) arguments)
               (answered (and (not (string-empty-p answering)) (scalpello-mail--find answering)))
               (message-id (and answered
                                (with-temp-buffer
                                  (insert-file-contents (cdr answered) nil 0 100000)
                                  (scalpello-mail--header "Message-ID"))))
               (name (scalpello-mail--new-name))
               (file (expand-file-name (concat name ":2,DS")
                                       (expand-file-name "cur" (scalpello-mail--folder "drafts")))))
    (make-directory (file-name-directory file) t)
    (with-temp-file file
      (insert "From: " (or user-mail-address "") "\n"
              "To: " (string-join to ", ") "\n"
              "Subject: " (rfc2047-encode-string subject) "\n"
              "Date: " (message-make-date) "\n")
      (when (and message-id (not (string-empty-p message-id)))
        (insert "In-Reply-To: " message-id "\nReferences: " message-id "\n"))
      (insert "MIME-Version: 1.0\nContent-Type: text/plain; charset=utf-8\n"
              "Content-Transfer-Encoding: 8bit\n\n" body "\n"))
    (funcall give name)))

(defun scalpello-mail--edit (arguments give refuse)
  "The service \"mail/edit\": open the draft of ARGUMENTS in its own buffer.
GIVE once it is open; REFUSE if it is not a draft."
  (pcase (scalpello-mail--find (car arguments))
    (`("drafts" . ,file)
     (pop-to-buffer (find-file-noselect file))
     (funcall give nil))
    (_ (funcall refuse "only a draft can be edited"))))

(defun scalpello-mail--send-with-emacs (text)
  "Send TEXT, a letter, with `send-mail-function', as `message-mode' would."
  (with-temp-buffer
    (insert text)
    (goto-char (point-min))
    (when (search-forward "\n\n" nil t)
      (replace-match (concat "\n" mail-header-separator "\n")))
    (funcall send-mail-function)))

(defun scalpello-mail--send (arguments give refuse)
  "The service \"mail/send\": send a draft, and GIVE; or REFUSE.
ARGUMENTS are its id and the confirmed recipients.  Checked while
running: the draft must still have exactly those."
  (pcase (scalpello-mail--find (car arguments))
    (`("drafts" . ,file)
     (let* ((text (with-temp-buffer (insert-file-contents file) (buffer-string)))
            (now (with-temp-buffer (insert text)
                                   (scalpello-mail--addresses (scalpello-mail--header "To")))))
       (if (not (equal (sort (copy-sequence now) #'string<)
                       (sort (copy-sequence (cdr arguments)) #'string<)))
           (funcall refuse (format "the recipients changed since they were confirmed: now %s"
                                   (string-join now ", ")))
         (funcall scalpello-mail-send-function text)
         (funcall give nil))))
    (_ (funcall refuse "only a draft can be sent"))))

(defun scalpello-mail--folders-watch (_arguments emit)
  "The source \"mail/folders\": EMIT when a file arrives, moves or changes.
Return the function that stops listening."
  (let ((watches
         (cl-loop for key in '("inbox" "drafts")
                  append (cl-loop for sub in '("new" "cur")
                                  for dir = (expand-file-name sub (scalpello-mail--folder key))
                                  do (make-directory dir t)
                                  collect (file-notify-add-watch
                                           dir '(change)
                                           (lambda (_event) (funcall emit nil)))))))
    (lambda () (mapc #'file-notify-rm-watch watches))))

;;;; The page

;;;###autoload
(defun scalpello-mail ()
  "Open the mail: the letters that arrived, and the drafts."
  (interactive)
  (scalpello-app-start "*mail*"
                       (scalpello-mail-core-mail)
                       `(("mail/read" . scalpello-mail--read)
                         ("mail/sync" . scalpello-mail--sync)
                         ("mail/seen" . scalpello-mail--seen)
                         ("mail/file" . scalpello-mail--file)
                         ("mail/where" . scalpello-mail--where)
                         ("mail/draft" . scalpello-mail--draft)
                         ("mail/edit" . scalpello-mail--edit)
                         ("mail/send" . scalpello-mail--send))
                       '(("mail/folders" . scalpello-mail--folders-watch))))

(provide 'scalpello-mail)
;;; scalpello-mail.el ends here
