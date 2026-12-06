;;; scalpello-mcp.el --- The applications, offered to an agent  -*- lexical-binding: t; -*-

;;; Commentary:
;; The Model Context Protocol, spoken by Emacs itself.  An agent (an
;; assistant, an editor's plugin) gets the same cage a test gets: it sees
;; the page as the core described it, presses the keys that hold on a
;; row, answers the question that waits.  Nothing more: there is no
;; `eval' here, no file, no shell.  Whoever uses only these tools can do
;; nothing a person at the keyboard could not, and every change still
;; passes through the plans and the rules written in bottega.
;;
;; Emacs is the server.  It listens on a local socket with
;; `make-network-process', one per Emacs (the sessionizer gives every
;; project its own daemon); `scalpello-mcp' (cmd/scalpello-mcp) only joins
;; the standard input and output of the agent to that socket.  Messages
;; are JSON-RPC, one per line.
;;
;; What the protocol calls tools and resources, here:
;;
;;   apps     the applications that can be opened, and those open now
;;   open     open one of them
;;   look     what is seen in one: rows, their keys, the question
;;   press    a key, on a row
;;   answer   the question that waits
;;   wait     until the page changes (Emacs says when; no polling)
;;
;; Every open page is also a resource, scalpello://page/NAME: an agent
;; that subscribes is told when it changes, as the page itself
;; is told when a cluster or a file changes.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'url-util)
(require 'scalpello-app)

(defgroup scalpello-mcp nil
  "The applications of Scalpello, offered to an agent."
  :group 'tools)

(defcustom scalpello-mcp-apps
  '(("issues" "The issues of the project, and their workflow" . scalpello-mcp--open-issues)
    ("limes" "Is everything well at the edge, and if not, where it hurts"
     . scalpello-mcp--open-limes)
    ("stacks" "Every stack on every cluster; c on a component changes it in git"
     . scalpello-mcp--open-stacks)
    ("mail" "The letters that arrived, and the drafts; an agent may write drafts, not send"
     . scalpello-mcp--open-mail))
  "The applications an agent may open: NAME, what it is, and the command.
The command is called with no arguments and returns the buffer."
  :type '(alist :key-type string :value-type (cons string function)))

(declare-function scalpello-tavole-for-agents "scalpello-tavole" ())

(defun scalpello-mcp--apps ()
  "The applications an agent may open: those listed, and the tavole that let it."
  (append scalpello-mcp-apps (and (fboundp 'scalpello-tavole-for-agents) (scalpello-tavole-for-agents))))

(defvar scalpello-stacks-repository)
(declare-function scalpello-stacks "scalpello-stacks" (repo))
(declare-function scalpello-jira "scalpello-jira" ())
(declare-function scalpello-limes "scalpello-limes" ())
(declare-function scalpello-mail "scalpello-mail" ())

(defun scalpello-mcp--open-issues ()
  "Open the issues."
  (require 'scalpello-jira)
  (scalpello-jira))

(defun scalpello-mcp--open-limes ()
  "Open the watch."
  (require 'scalpello-limes)
  (scalpello-limes))

(defun scalpello-mcp--open-mail ()
  "Open the mail."
  (require 'scalpello-mail)
  (scalpello-mail))

(defun scalpello-mcp--open-stacks ()
  "Open the page of the stacks of `scalpello-stacks-repository'."
  (require 'scalpello-stacks)
  (unless scalpello-stacks-repository
    (user-error "No repository: set `scalpello-stacks-repository'"))
  (scalpello-stacks scalpello-stacks-repository))

(defun scalpello-mcp-socket (&optional name)
  "The socket of the Emacs called NAME (default: this one)."
  (expand-file-name
   (concat (or name (and (stringp (daemonp)) (daemonp)) "default") ".sock")
   (expand-file-name "mcp" (expand-file-name
                            "scalpello" (or (getenv "XDG_STATE_HOME") "~/.local/state")))))

;;;; From what is seen to JSON

(defun scalpello-mcp--keys (pairs)
  "PAIRS (KEY . NAME) as a JSON array."
  (vconcat (mapcar (lambda (p) `((key . ,(car p)) (name . ,(cdr p)))) pairs)))

(defun scalpello-mcp--seen (buffer)
  "What is seen in BUFFER, as an object for JSON."
  (let ((seen (scalpello-app-look buffer))
        (or-null (lambda (x) (or x :null))))
    `((buffer . ,(buffer-name buffer))
      (version . ,(buffer-local-value 'scalpello-mcp--version buffer))
      (title . ,(funcall or-null (plist-get seen :title)))
      (rows . ,(vconcat (mapcar (lambda (row)
                                  `((id . ,(nth 0 row)) (text . ,(nth 1 row))
                                    (keys . ,(scalpello-mcp--keys (nth 2 row)))))
                                (plist-get seen :rows))))
      (anywhere . ,(scalpello-mcp--keys (plist-get seen :anywhere)))
      (point . ,(funcall or-null (plist-get seen :point)))
      (said . ,(funcall or-null (plist-get seen :said)))
      (question . ,(pcase (plist-get seen :question)
                     (`(,what ,choices)
                      `((what . ,what)
                        (choices . ,(if (eq choices 'any) "any text" (vconcat choices)))
                        (in_person . ,(if (nth 4 (buffer-local-value 'scalpello-app--question
                                                                     buffer))
                                          t :false))))
                     (_ :null))))))

(defun scalpello-mcp--app-buffers ()
  "The buffers of the applications, open now."
  (cl-remove-if-not (lambda (b) (buffer-local-value 'scalpello-app--app b)) (buffer-list)))

(defun scalpello-mcp--buffer (name)
  "The application buffer called NAME, or a `user-error'."
  (let ((b (and (stringp name) (get-buffer name))))
    (unless (and b (buffer-local-value 'scalpello-app--app b))
      (user-error "No application is open in «%s»; see the tool apps" name))
    b))

;;;; Painting is news

(defvar-local scalpello-mcp--version 0
  "How many times the page of this buffer changed: its version.")

(defvar scalpello-mcp--clients nil "The connections of the agents.")

(defvar scalpello-mcp--waiting nil
  "Calls of the tool wait not answered yet: (BUFFER AFTER RESPOND TIMER).")

(defun scalpello-mcp--uri (buffer)
  "The resource of the page of BUFFER."
  (concat "scalpello://page/" (url-hexify-string (buffer-name buffer))))

(defun scalpello-mcp--changed ()
  "The page of the current buffer changed: tell who waits, and who subscribed."
  (cl-incf scalpello-mcp--version)
  (let ((buffer (current-buffer)))
    (dolist (w scalpello-mcp--waiting)
      (when (and (eq (nth 0 w) buffer) (> scalpello-mcp--version (nth 1 w)))
        (setq scalpello-mcp--waiting (delq w scalpello-mcp--waiting))
        (cancel-timer (nth 3 w))
        (funcall (nth 2 w) t)))
    (dolist (client scalpello-mcp--clients)
      (when (member (scalpello-mcp--uri buffer) (process-get client 'subscribed))
        (scalpello-mcp--send client `((jsonrpc . "2.0")
                                      (method . "notifications/resources/updated")
                                      (params (uri . ,(scalpello-mcp--uri buffer)))))))))

;;;; The tools

(defun scalpello-mcp--schema (&rest properties)
  "An input schema with PROPERTIES: (NAME DESCRIPTION REQUIRED [TYPE])."
  `((type . "object")
    (properties . ,(mapcar (lambda (p)
                             `(,(intern (nth 0 p))
                               (type . ,(or (nth 3 p) "string"))
                               (description . ,(nth 1 p))))
                           properties))
    (required . ,(vconcat (mapcar #'car (cl-remove-if-not #'caddr properties))))))

(defun scalpello-mcp--tools ()
  "The tools, as the protocol lists them."
  (vector
   `((name . "apps")
     (description . "The applications that can be opened, and those open now with their buffer.")
     (inputSchema . ,(scalpello-mcp--schema)))
   `((name . "open")
     (description . "Open an application, and see its page. The page may still be reading: see wait.")
     (inputSchema . ,(scalpello-mcp--schema '("app" "the name, from apps" t))))
   `((name . "look")
     (description . ,(concat "What is seen in an application: the title, the rows with their id and "
                             "the keys that hold on each, the keys that hold anywhere, the last word "
                             "said, and the question that waits for an answer, if any."))
     (inputSchema . ,(scalpello-mcp--schema '("buffer" "the buffer of the application" t))))
   `((name . "press")
     (description . ,(concat "Press a key, on a row, as a person would: only the keys listed by look "
                             "hold. A key may start a plan that asks questions: then the question "
                             "shows in what is returned, and answer gives it."))
     (inputSchema . ,(scalpello-mcp--schema '("buffer" "the buffer of the application" t)
                                            '("key" "the key, as look lists it (RET, c, g...)" t)
                                            '("row" "the id of the row to press it on" nil))))
   `((name . "answer")
     (description . ,(concat "Answer the question that waits: one of its choices, or any text if it "
                             "says so. The answer is checked as the minibuffer would."))
     (inputSchema . ,(scalpello-mcp--schema '("buffer" "the buffer of the application" t)
                                            '("answer" "the answer" t))))
   `((name . "wait")
     (description . ,(concat "Wait until the page changes after the version that look gave, "
                             "or until the seconds pass; then see it. Emacs says when it changes: "
                             "nothing is asked again meanwhile. A step that changes nothing on the "
                             "page is not a change."))
     (inputSchema . ,(scalpello-mcp--schema '("buffer" "the buffer of the application" t)
                                            '("version" "the version of the page, from look" t "integer")
                                            '("seconds" "at most this long (default 10)" nil
                                              "number"))))))

(defun scalpello-mcp--json (object)
  "OBJECT as JSON text, as characters.
`json-serialize' gives UTF-8 bytes; decoded, the text can go inside
another JSON value (Emacs 30 refuses bytes there) and through the
socket, which encodes it as UTF-8 again."
  (decode-coding-string (json-serialize object :null-object :null :false-object :false)
                        'utf-8))

(defun scalpello-mcp--result (seen &optional error)
  "A result of a tool: SEEN as JSON text and as structured content.
ERROR, if non-nil, is a message, and the result is marked as an error."
  `((content . [((type . "text")
                 (text . ,(if error
                              (if seen (concat error "\n" (scalpello-mcp--json seen)) error)
                            (scalpello-mcp--json seen))))])
    ,@(and seen `((structuredContent . ,seen)))
    (isError . ,(if error t :false))))

(defun scalpello-mcp--call (name arguments respond)
  "Call the tool NAME with ARGUMENTS; RESPOND with its result, now or later."
  (let ((arg (lambda (key) (alist-get key arguments)))
        (scalpello-app--driven t)
        (scalpello-app--agent t)
        (inhibit-message t))
    (pcase name
      ("apps"
       (funcall respond
                (scalpello-mcp--result
                 `((apps . ,(vconcat (mapcar (lambda (a) `((name . ,(car a)) (what . ,(cadr a))))
                                             (scalpello-mcp--apps))))
                   (open . ,(vconcat (mapcar (lambda (b)
                                               `((buffer . ,(buffer-name b))
                                                 (title . ,(or (plist-get (scalpello-app-look b)
                                                                          :title)
                                                               :null))))
                                             (scalpello-mcp--app-buffers))))))))
      ("open"
       (let ((app (assoc (funcall arg 'app) (scalpello-mcp--apps))))
         (unless app (user-error "No application «%s»; see the tool apps" (funcall arg 'app)))
         (let ((buffer (save-window-excursion (funcall (cddr app)))))
           (funcall respond (scalpello-mcp--result (scalpello-mcp--seen buffer))))))
      ("look"
       (funcall respond (scalpello-mcp--result
                         (scalpello-mcp--seen (scalpello-mcp--buffer (funcall arg 'buffer))))))
      ("press"
       (let ((buffer (scalpello-mcp--buffer (funcall arg 'buffer))))
         (save-window-excursion
           (scalpello-app-press (funcall arg 'key) (funcall arg 'row) buffer))
         (funcall respond (scalpello-mcp--result (scalpello-mcp--seen buffer)))))
      ("answer"
       (let ((buffer (scalpello-mcp--buffer (funcall arg 'buffer))))
         (save-window-excursion (scalpello-app-answer (funcall arg 'answer) buffer))
         (funcall respond (scalpello-mcp--result (scalpello-mcp--seen buffer)))))
      ("wait"
       (let* ((buffer (scalpello-mcp--buffer (funcall arg 'buffer)))
              (after (or (funcall arg 'version) 0))
              (show (lambda (changed)
                      (funcall respond
                               (if changed
                                   (scalpello-mcp--result (scalpello-mcp--seen buffer))
                                 (scalpello-mcp--result (scalpello-mcp--seen buffer)
                                                        "The page did not change in time"))))))
         (if (> (buffer-local-value 'scalpello-mcp--version buffer) after)
             (funcall show t)
           (let ((w (list buffer after show nil)))
             (setcar (nthcdr 3 w)
                     (run-at-time (or (funcall arg 'seconds) 10) nil
                                  (lambda ()
                                    (when (memq w scalpello-mcp--waiting)
                                      (setq scalpello-mcp--waiting
                                            (delq w scalpello-mcp--waiting))
                                      (funcall show nil)))))
             (push w scalpello-mcp--waiting)))))
      (_ (user-error "No tool «%s»" name)))))

;;;; The resources

(defun scalpello-mcp--resources ()
  "Every open page, as a resource."
  (vconcat (mapcar (lambda (b)
                     `((uri . ,(scalpello-mcp--uri b))
                       (name . ,(buffer-name b))
                       (description . "What is seen in this application, as look gives it")
                       (mimeType . "application/json")))
                   (scalpello-mcp--app-buffers))))

(defun scalpello-mcp--read (uri)
  "The contents of the resource URI."
  (let ((name (and (string-prefix-p "scalpello://page/" uri)
                   (url-unhex-string (substring uri (length "scalpello://page/"))))))
    `((contents . [((uri . ,uri) (mimeType . "application/json")
                    (text . ,(scalpello-mcp--json
                              (scalpello-mcp--seen (scalpello-mcp--buffer name)))))]))))

;;;; JSON-RPC, a line at a time

(defconst scalpello-mcp-version "2025-06-18" "The version of the protocol spoken.")

(defun scalpello-mcp--send (client message)
  "Send MESSAGE, an object, to CLIENT, on a line of its own."
  (when (process-live-p client)
    (process-send-string client (concat (scalpello-mcp--json message) "\n"))))

(defun scalpello-mcp--handle (client message)
  "Answer MESSAGE, a request or a notification, from CLIENT."
  (let* ((id (alist-get 'id message))
         (method (alist-get 'method message))
         (params (alist-get 'params message))
         (reply (lambda (result)
                  (when id
                    (scalpello-mcp--send client `((jsonrpc . "2.0") (id . ,id)
                                                  (result . ,result))))))
         (fail (lambda (code text)
                 (when id
                   (scalpello-mcp--send client `((jsonrpc . "2.0") (id . ,id)
                                                 (error (code . ,code) (message . ,text))))))))
    (condition-case err
        (pcase method
          ("initialize"
           (funcall reply
                    `((protocolVersion . ,(or (alist-get 'protocolVersion params)
                                              scalpello-mcp-version))
                      (capabilities (tools (listChanged . :false))
                                    (resources (subscribe . t) (listChanged . :false)))
                      (serverInfo (name . "scalpello") (version . "0.1.0"))
                      (instructions
                       . ,(concat "The applications of Scalpello, in Emacs. You see what a "
                                  "person sees and press what a person can press: open an "
                                  "application, look, press a key on a row, answer the question "
                                  "it asks. Changes go through plans checked in bottega; a "
                                  "refusal says why.")))))
          ((or "notifications/initialized" "notifications/cancelled") nil)
          ("ping" (funcall reply #s(hash-table)))
          ("tools/list" (funcall reply `((tools . ,(scalpello-mcp--tools)))))
          ("tools/call"
           (condition-case err
               (scalpello-mcp--call (alist-get 'name params) (alist-get 'arguments params) reply)
             ;; what a person would be told is what the agent is told: a result, not a failure
             (user-error (funcall reply (scalpello-mcp--result nil (error-message-string err))))))
          ("resources/list" (funcall reply `((resources . ,(scalpello-mcp--resources)))))
          ("resources/read" (funcall reply (scalpello-mcp--read (alist-get 'uri params))))
          ("resources/subscribe"
           (process-put client 'subscribed
                        (cl-adjoin (alist-get 'uri params) (process-get client 'subscribed)
                                   :test #'equal))
           (funcall reply #s(hash-table)))
          ("resources/unsubscribe"
           (process-put client 'subscribed
                        (remove (alist-get 'uri params) (process-get client 'subscribed)))
           (funcall reply #s(hash-table)))
          (_ (funcall fail -32601 (format "No method %s" method))))
      (error (funcall fail -32603 (error-message-string err))))))

(defun scalpello-mcp--filter (client text)
  "Take TEXT from CLIENT: every whole line is a message."
  (let ((pending (concat (or (process-get client 'pending) "") text)))
    (while (string-match "\n" pending)
      (let ((line (substring pending 0 (match-beginning 0))))
        (setq pending (substring pending (match-end 0)))
        (unless (string-blank-p line)
          (let ((message (condition-case nil
                             (json-parse-string line :object-type 'alist :array-type 'list
                                                :null-object nil :false-object nil)
                           (error 'not-json))))
            (if (eq message 'not-json)
                (scalpello-mcp--send client `((jsonrpc . "2.0") (id . :null)
                                              (error (code . -32700) (message . "Not JSON"))))
              (scalpello-mcp--handle client message))))))
    (process-put client 'pending pending)))

(defvar scalpello-mcp--server nil "The listening socket, while there is one.")

(defun scalpello-mcp--sentinel (process _event)
  "PROCESS, a connection, changed state: forget it when it is gone."
  (unless (process-live-p process)
    (setq scalpello-mcp--clients (delq process scalpello-mcp--clients))))

;;;###autoload
(defun scalpello-mcp-start ()
  "Offer the applications of this Emacs to an agent, on its local socket."
  (interactive)
  (scalpello-mcp-stop)
  (let ((socket (scalpello-mcp-socket)))
    (make-directory (file-name-directory socket) t)
    (when (file-exists-p socket) (delete-file socket))
    (add-hook 'scalpello-app-changed-hook #'scalpello-mcp--changed)
    (setq scalpello-mcp--server
          (make-network-process
           :name "scalpello-mcp" :server t :family 'local :service socket :noquery t
           :coding 'utf-8-unix
           :log (lambda (_server client _message)
                  (push client scalpello-mcp--clients)
                  (set-process-coding-system client 'utf-8-unix 'utf-8-unix))
           :filter #'scalpello-mcp--filter
           :sentinel #'scalpello-mcp--sentinel))
    (message "Agents reach this Emacs at %s" socket)
    socket))

(defun scalpello-mcp-stop ()
  "Stop offering the applications to agents."
  (interactive)
  (when scalpello-mcp--server
    (delete-process scalpello-mcp--server)
    (setq scalpello-mcp--server nil))
  (mapc #'delete-process scalpello-mcp--clients)
  (setq scalpello-mcp--clients nil)
  (remove-hook 'scalpello-app-changed-hook #'scalpello-mcp--changed))

(provide 'scalpello-mcp)
;;; scalpello-mcp.el ends here
