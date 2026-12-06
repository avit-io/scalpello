;;; scalpello-jira.el --- The issues, from Emacs  -*- lexical-binding: t; -*-

;;; Commentary:
;; The application is in core/jira.bot, in bottega: the statuses and the
;; allowed transitions, the model, how it updates and how it is shown,
;; with its proved sessions.  Here is only what touches the world: the
;; two services the application calls, "jira/list" and "jira/move".
;;
;; For now a fake Jira answers, keeping the issues in a variable: it
;; lets us see the application at work with no network and no secrets.
;; A real Jira will take its place by changing these two functions (the
;; network with `url', the token with `auth-source', both already in
;; Emacs); the core will not notice.
;;
;; For beginners: a service is a function of two arguments, the list of
;; arguments and a function REPLY to call with the answer.  Calling
;; REPLY instead of returning a value lets a real service answer later,
;; when the network is done.
;;
;; A library: loading it only defines; the key is in scalpello-keys.el.

;;; Code:

(require 'scalpello-app)
(require 'scalpello-jira-core)

(defvar scalpello-jira-fake
  (list (list "AV-1" "The site does not build" "to do" "The flake.lock is missing.")
        (list "AV-2" "The logo is crooked" "in progress" "The sphere sticks out of the block.")
        (list "AV-3" "Write the README" "done" "Done in December."))
  "The issues of the fake Jira: KEY, TITLE, STATUS, DESCRIPTION.")

(defun scalpello-jira--list (_arguments give _refuse)
  "The service \"jira/list\": GIVE every issue."
  (funcall give (copy-tree scalpello-jira-fake)))

(defun scalpello-jira--move (arguments give refuse)
  "The service \"jira/move\": ARGUMENTS are the key and the new status.
GIVE them back once the move is done; REFUSE if there is no such issue."
  (pcase-let ((`(,key ,status) arguments))
    (if-let ((issue (assoc key scalpello-jira-fake)))
        (progn (setf (nth 2 issue) status)
               (funcall give (list key status)))
      (funcall refuse (format "there is no issue %s" key)))))

;;;###autoload
(defun scalpello-jira ()
  "Open the list of issues."
  (interactive)
  (scalpello-app-start "*issues*"
                       (scalpello-jira-core-jira)
                       `(("jira/list" . scalpello-jira--list)
                         ("jira/move" . scalpello-jira--move))))

(provide 'scalpello-jira)
;;; scalpello-jira.el ends here
