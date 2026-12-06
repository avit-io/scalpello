;;; scalpello-mail.el --- Mail, on a Maildir  -*- lexical-binding: t; -*-

;;; Commentary:
;; The mail (core/mail.bot) is written entirely as plans on the requests
;; of the SDK, and the Maildir is worked in mestica/maildir.bot.  What is
;; left here is to say where things are: the directory of the Maildir
;; (the root "mail", the only place its files may be), the names of its
;; folders, the program that synchronizes, the address drafts are from.
;; Emacs does the rest through lisp/scalpello-asking.el, as for every
;; application.

;;; Code:

(require 'scalpello-app)
(require 'scalpello-mail-core)

(defgroup scalpello-mail nil
  "Mail, on a Maildir."
  :group 'mail)

(defcustom scalpello-mail-directory "~/Mail"
  "The root of the Maildir: one directory per folder."
  :type 'directory)

(defcustom scalpello-mail-folders
  '((inbox "INBOX") (archive "Archive") (drafts "Drafts") (sent "Sent"))
  "Where each folder is, as names under `scalpello-mail-directory'."
  :type '(alist :key-type symbol :value-type (repeat string)))

(defcustom scalpello-mail-sync-command '("mbsync" "-a")
  "The program that brings the Maildir in step with the server, and its
arguments; nil for none."
  :type '(repeat string))

;;;###autoload
(defun scalpello-mail ()
  "Open the mail: the letters that arrived, and the drafts."
  (interactive)
  (let ((folder (lambda (key) (alist-get key scalpello-mail-folders))))
    (scalpello-app-start
     "*mail*"
     (scalpello-mail-core-mail-on "mail" (funcall folder 'inbox) (funcall folder 'archive)
                                  (funcall folder 'drafts) (funcall folder 'sent)
                                  (or user-mail-address "") scalpello-mail-sync-command)
     nil nil
     `(("mail" . ,scalpello-mail-directory)))))

(provide 'scalpello-mail)
;;; scalpello-mail.el ends here
