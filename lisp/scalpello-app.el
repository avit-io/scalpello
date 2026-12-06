;;; scalpello-app.el --- The shell of the applications  -*- lexical-binding: t; -*-

;;; Commentary:
;; An application written in bottega (affresco/app.bot) is made of data and
;; pure functions: a model, how a message changes it, how it is shown.
;; This file is its shell, one for all applications: it gives it a
;; buffer, paints the page it describes, turns its keys into messages,
;; carries out its plans and brings back what they end with.
;;
;; The page arrives already laid out (affresco/layout.bot): lines made of
;; spans, each span with a tone.  Where things go was decided there, and
;; proved there on examples; the shell adds no space and moves nothing.
;; What it decides is the look: `scalpello-app-tone-faces' says which
;; face each tone gets, for every application at once.  It is the
;; stylesheet, and like a stylesheet it can change without touching
;; what is written on the page.
;;
;; What the shell does NOT do, because Emacs already does: moving and
;; searching in the buffer (C-n, C-s, M-<...), closing the window (q,
;; from `special-mode'), choosing among several answers
;; (`completing-read', hence vertico), saying a word (`message').  The
;; SDK is a go-between to these things, not a remake of them.
;;
;; Everything that passes between core and shell is data.  That is why
;; an application can be driven without a keyboard too, with three
;; functions: `scalpello-app-look' returns what is seen (the page as
;; described, with the keys that hold row by row, and the pending
;; question if there is one), `scalpello-app-press' presses a key going
;; through the real keymap, `scalpello-app-answer' answers a question
;; with one of its choices.  Whoever uses only these three can do
;; nothing a person could not.
;;
;; A plan (mestica/plan.bot) is data too, followed by scalpello-plan.el:
;; the shell asks Emacs only what the plan asks, a service or a
;; question in the minibuffer.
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
(require 'scalpello-affresco-app)
(require 'scalpello-affresco-tavola)
(require 'scalpello-plan)
(require 'scalpello-line)

(defvar-local scalpello-app--app nil "The application of this buffer.")
(defvar-local scalpello-app--model nil "Its model, now.")
(defvar-local scalpello-app--page nil "The page the core described last.")
(defvar-local scalpello-app--painted nil
  "What is in the buffer now: (PAGE . STYLE).
The page, and the faces it was painted with.")
(defvar-local scalpello-app--services nil "Alist NAME → function (ARGUMENTS GIVE REFUSE).")
(defvar-local scalpello-app--roots nil "Alist ROOT → directory: where its files may be.")
(defvar-local scalpello-app--tavola nil
  "The tavola of this buffer, if the application is one (affresco/tavola.bot).
Then what it asks and what it listens to must be among its needs: the
module decides, `scalpello-app--permitted' asks it.")
(defvar-local scalpello-app--given nil
  "What the person chose for the tavola of this buffer: a function NAME → datum.")
(defvar-local scalpello-app--said nil "What the application said, latest first.")
(defvar-local scalpello-app--said-before 0
  "How much had been said when the last key was pressed.
What is seen shows the last word said only if it was said after that.")

(defvar-local scalpello-app--on-finish nil
  "Who waits for what this application finishes with, if a plan opened it.
\(GIVE . REFUSE): GIVE gets the value of the order finish; REFUSE is called
if the buffer is killed before.")

(defvar-local scalpello-app--question nil
  "The pending question, if any: (WHAT CHOICES GIVE REFUSE IN-PERSON).
CHOICES is `any' when any text is an answer; IN-PERSON is non-nil when
only a person may answer it.")

(defcustom scalpello-app-tone-faces
  '((neutral . nil)
    (good . success)
    (caution . warning)
    (bad . error)
    (muted . shadow))
  "The face of each tone, for every application.
An application says what a piece of text means (affresco/app.bot: Tone);
this table says how that looks.  The faces named here are the ones the
Ocra theme colours as outcomes."
  :type '(alist :key-type symbol :value-type (choice face (const nil)))
  :group 'faces)

(defcustom scalpello-app-role-faces
  '((heading-line . bold))
  "The face added to every span of a line, by the role of the line."
  :type '(alist :key-type symbol :value-type face)
  :group 'faces)

(defvar scalpello-app--agent nil
  "Non-nil while an agent drives the application (lisp/scalpello-mcp.el).
A plan it starts cannot get past a question only a person may answer.")

(defvar scalpello-app--driven nil
  "Non-nil while the application is driven with `scalpello-app-press'.
Then a question does not open the minibuffer: it stays pending, shows up
in `scalpello-app-look' and is answered with `scalpello-app-answer'.")

(define-derived-mode scalpello-app-mode special-mode "App"
  "The mode of the buffers of an application written on the SDK."
  (setq truncate-lines t)
  (setq header-line-format '(:eval (scalpello-app--hints)))
  ;; the page is painted when Emacs is about to show it: once, however many steps came before
  (add-hook 'pre-redisplay-functions #'scalpello-app--before-redisplay nil t))

;;;; From the world to the core

(defalias 'scalpello-app--datum #'scalpello-plan-datum)

;;;; Painting

;; A page is (page LINES ANYWHERE); a line is (laid ROLE ID SPANS ACTIONS),
;; where ID is nil or a list of one string; a span is (span TONE TEXT).

(defun scalpello-app--line-id (line)
  "The id of LINE, or nil if point cannot rest on it."
  (car (nth 2 line)))

(defun scalpello-app--line-text (line)
  "The text of LINE, tones aside."
  (mapconcat (lambda (span) (nth 2 span)) (nth 3 line) ""))

(defun scalpello-app--line-here ()
  "The line of the page point is on, if it has an id; else nil."
  (let ((key (get-text-property (line-beginning-position) 'scalpello-key)))
    (and key
         (cl-find key (nth 1 (car scalpello-app--painted))
                  :key #'scalpello-app--line-id :test #'equal))))

(defun scalpello-app--actions-here ()
  "The actions that hold now: those of the line, then those of anywhere."
  (append (nth 4 (scalpello-app--line-here)) (nth 2 (car scalpello-app--painted))))

(defun scalpello-app--hints ()
  "The keys that hold where point is, for the line at the top of the window."
  (mapconcat (lambda (a) (format " %s %s " (propertize (nth 1 a) 'face 'bold) (nth 2 a)))
             (scalpello-app--actions-here) ""))

(defun scalpello-app--go-to-row (key)
  "Move point to the start of the line whose id is KEY; nil if there is none."
  ;; line by line, with `equal': two equal strings are not the same object
  (let ((where (save-excursion
                 (goto-char (point-min))
                 (cl-loop until (eobp)
                          when (equal (get-text-property (point) 'scalpello-key) key)
                          return (point)
                          do (forward-line 1)))))
    (and where (goto-char where))))

(defun scalpello-app--paint (line)
  "Insert LINE at point: each span with the face of its tone, the line with its id."
  (let ((start (point))
        (role-face (alist-get (car (nth 1 line)) scalpello-app-role-faces)))
    (dolist (span (nth 3 line))
      (let ((faces (delq nil (list (alist-get (car (nth 1 span)) scalpello-app-tone-faces)
                                   role-face))))
        (insert (if faces (propertize (nth 2 span) 'face faces) (nth 2 span)))))
    (when-let ((id (scalpello-app--line-id line)))
      (put-text-property start (point) 'scalpello-key id))
    ;; the keys of this line are the line's: Emacs looks them up where point is
    (when (nth 4 line)
      (put-text-property start (point) 'keymap
                         (scalpello-app--keymap (nth 4 line))))))

(defun scalpello-app--sender (message)
  "A command that sends MESSAGE to the core of the buffer it is called in."
  (lambda ()
    (interactive)
    (scalpello-app--enter
     (current-buffer)
     (lambda ()
       (scalpello-affresco-app-app-pressed scalpello-app--app scalpello-app--model message)))))

(defun scalpello-app--keymap (actions &optional parent)
  "A keymap binding the key of each of ACTIONS to a command sending its message.
PARENT, if given, is the keymap it falls back on."
  (let ((map (make-sparse-keymap)))
    (when parent (set-keymap-parent map parent))
    (dolist (a actions)
      (keymap-set map (nth 1 a) (scalpello-app--sender (nth 3 a))))
    map))

(defun scalpello-app--redraw ()
  "Paint the page the core described last, if it is not the one in the buffer.
Point goes back on its line."
  (let ((style (list scalpello-app-tone-faces scalpello-app-role-faces)))
    ;; a new stylesheet is a reason to paint again, as a new page is
    (unless (and (equal (car scalpello-app--painted) scalpello-app--page)
                 (equal (cdr scalpello-app--painted) style))
      (scalpello-app--paint-page scalpello-app--page)
      (setq scalpello-app--painted (cons scalpello-app--page style)))))

(defun scalpello-app--before-redisplay (_window)
  "Emacs is about to show the buffer: paint it, if its page changed."
  (when scalpello-app--app (scalpello-app--redraw)))

(defun scalpello-app--paint-page (page)
  "Paint PAGE into the buffer, and put point back on its line."
  (let* ((lines (nth 1 page))
         (key (get-text-property (line-beginning-position) 'scalpello-key))
         (inhibit-read-only t)
         (first t))
    (erase-buffer)
    (dolist (line lines)
      (unless first (insert "\n"))
      (setq first nil)
      (scalpello-app--paint line))
    ;; the keys that hold everywhere are the buffer's; those of a line are on its text
    (use-local-map (scalpello-app--keymap (nth 2 page) scalpello-app-mode-map))
    ;; back where it was; the first time, on the first line it can rest on
    (or (and key (scalpello-app--go-to-row key))
        (when-let ((first-id (cl-some #'scalpello-app--line-id lines)))
          (scalpello-app--go-to-row first-id))
        (goto-char (point-min)))))

;;;; One door: every message enters here, one at a time

;; A key, an answer, an event: whatever happens becomes a step of the
;; core, and waits its turn.  There is no loop of ours: the turns are
;; given by Emacs, which calls us from a command, from the sentinel or
;; the filter of a process, from a callback.  When nothing is left to
;; take in, the page is described once and the subscriptions are settled.
;;
;; Rendering is one mechanism for every application.  The page is data:
;; if it is equal to the last one, nothing happened, whatever the steps
;; were (an echo of a file we moved ourselves, a reading that found the
;; same).  If it changed, it is painted when Emacs is about to show the
;; buffer (`pre-redisplay-functions'), once however many changes came
;; in between, and not at all while nobody looks at it.  Before a key
;; is looked up or a question is asked, it is painted at once.

(defvar scalpello-app-changed-hook nil
  "Run in the buffer of an application each time its page changes.")

(defvar-local scalpello-app--pending nil
  "The steps waiting to be taken in, oldest first: functions returning a step.")

(defvar-local scalpello-app--taking-in nil
  "Non-nil while the pending steps are being taken in.")

(defun scalpello-app--enter (buffer make-step)
  "Hand BUFFER a step to take in.
MAKE-STEP computes it, when its turn comes, from the model of that moment."
  (when (buffer-live-p buffer)
    (with-current-buffer buffer
      (setq scalpello-app--pending (nconc scalpello-app--pending (list make-step)))
      (unless scalpello-app--taking-in
        (setq scalpello-app--taking-in t)
        (unwind-protect
            (progn
              (while scalpello-app--pending
                (pcase-let ((`(step ,model ,orders) (funcall (pop scalpello-app--pending))))
                  (setq scalpello-app--model model)
                  (dolist (o orders)
                    (scalpello-app--order buffer o))))
              (scalpello-app--describe)
              (scalpello-app--settle))
          (setq scalpello-app--taking-in nil
                scalpello-app--pending nil))))))

(defun scalpello-app--describe ()
  "Describe the page from the model; if it changed, say so, and let Emacs show it."
  (let ((page (scalpello-affresco-app-app-page scalpello-app--app scalpello-app--model)))
    (unless (equal page scalpello-app--page)
      (setq scalpello-app--page page)
      (run-hooks 'scalpello-app-changed-hook))))

(defun scalpello-app--deliver (buffer label data)
  "Bring DATA, an event with its LABEL, to the core of BUFFER."
  (scalpello-app--enter
   buffer
   (lambda ()
     (scalpello-affresco-app-app-heard scalpello-app--app scalpello-app--model
                                       label (scalpello-app--datum data)))))

(defun scalpello-app--send (buffer message)
  "Bring MESSAGE, the end of a plan, to the core of BUFFER."
  (scalpello-app--enter
   buffer
   (lambda ()
     (scalpello-affresco-app-app-pressed scalpello-app--app scalpello-app--model message))))

(defun scalpello-app--order (buffer o)
  "Carry out the order O of the core of BUFFER: say a word, or follow a plan."
  (pcase o
    (`(say ,s)
     (push s scalpello-app--said)
     (message "%s" s))
    (`(finish ,r)
     ;; the plan that opened it goes on with R; and it closes, once this step is taken in
     (let ((waiting scalpello-app--on-finish))
       (setq scalpello-app--on-finish nil)
       (push "finished" scalpello-app--said)
       (when waiting (funcall (car waiting) r))
       (run-at-time 0 nil (lambda () (when (buffer-live-p buffer) (kill-buffer buffer))))))
    (`(perform ,plan)
     ;; who started the plan is who asks, also for the questions it asks later, after a
     ;; service has answered: a person at the keyboard, the cage, an agent
     (let ((driven scalpello-app--driven)
           (agent scalpello-app--agent))
       (scalpello-plan-follow plan
                            (lambda (r give refuse)
                              (let ((scalpello-app--driven driven)
                                    (scalpello-app--agent agent))
                                (scalpello-app--ask buffer r give refuse)))
                            (lambda (m) (scalpello-app--send buffer m))
                            ;; affresco recovers every plan it performs: this is a slip
                            (lambda (why) (error "A plan stopped unrecovered: %s" why)))))
    (_ (error "The shell does not know this order: %S" o))))

;;;; Asking Emacs, for a page

(defun scalpello-app--minibuffer (reading give refuse)
  "Call READING, which reads in the minibuffer; GIVE what it read.
On C-g, REFUSE instead."
  (let ((answer (condition-case nil
                    (cons t (funcall reading))
                  (quit (cons nil "nothing was chosen")))))
    (if (car answer)
        (funcall give (scalpello-app--datum (cdr answer)))
      (funcall refuse (cdr answer)))))

(defconst scalpello-app--deepest-call 32
  "How many calls of a tavola may be followed one inside the other.")

(defun scalpello-app--ask (buffer r give refuse &optional depth)
  "Ask Emacs the request R for BUFFER; GIVE the answer as a Datum, or REFUSE.
A service answers when it is ready, by calling one of the two functions
it is given; a question is answered in the minibuffer, and C-g there
refuses it.  While the application is driven, the question waits for
`scalpello-app-answer' instead.  A call the tavola of BUFFER names
itself is followed as its plan, each request of which is asked here in
turn; DEPTH is how many calls R is inside of."
  (with-current-buffer buffer
    (if (eq (car-safe r) 'open)
        (scalpello-app--open buffer (cadr r) give refuse)
    (let ((expansion (and scalpello-app--tavola
                          (scalpello-affresco-tavola-expanded scalpello-app--tavola r)))
          (depth (or depth 0)))
      (cond
       ((null expansion) (scalpello-app--ask-emacs buffer r give refuse))
       ((>= depth scalpello-app--deepest-call)
        (funcall refuse (format "calls inside calls, %d deep: %S" depth r)))
       (t
        (let ((driven scalpello-app--driven)
              (agent scalpello-app--agent))
          (scalpello-plan-follow (car expansion)
                                 (lambda (r give refuse)
                                   (let ((scalpello-app--driven driven)
                                         (scalpello-app--agent agent))
                                     (scalpello-app--ask buffer r give refuse (1+ depth))))
                                 give refuse))))))))

(defun scalpello-app--open (buffer app give refuse)
  "Open APP for a plan of BUFFER: GIVE what it finishes with, or REFUSE.
It gets a buffer of its own, where a person sees it, and asks in the name of
BUFFER: the same tavola, what the person chose, the same roots."
  (with-current-buffer buffer
    (scalpello-app-start (generate-new-buffer-name (concat (buffer-name buffer) "›"))
                         app scalpello-app--services nil scalpello-app--roots
                         scalpello-app--tavola scalpello-app--given (cons give refuse))))

(defun scalpello-app--ask-emacs (buffer r give refuse)
  "Ask Emacs R for BUFFER, as it is, if it is permitted; GIVE or REFUSE."
  (with-current-buffer buffer
    (if (not (scalpello-app--permitted r))
        (funcall refuse (format "%s did not declare what this asks: %S"
                                (scalpello-affresco-tavola-Tavola.name scalpello-app--tavola) r))
    (pcase r
      (`(in-person ,what ,choices)
       (if scalpello-app--agent
           (funcall refuse (format "only a person can answer «%s»" what))
         (if scalpello-app--driven
             (setq scalpello-app--question (list what choices give refuse t))
           (scalpello-app--redraw)
           (scalpello-app--minibuffer
            (lambda () (completing-read (concat what ": ") choices nil t)) give refuse))))
      (`(choose ,what ,choices)
       (if scalpello-app--driven
           (setq scalpello-app--question (list what choices give refuse))
         ;; Emacs does the asking: the minibuffer, with completion and only the allowed
         ;; choices; the page behind it shows the model as it now is
         (scalpello-app--redraw)
         (scalpello-app--minibuffer
          (lambda () (completing-read (concat what ": ") choices nil t)) give refuse)))
      (`(enter ,what)
       (if scalpello-app--driven
           (setq scalpello-app--question (list what 'any give refuse))
         (scalpello-app--redraw)
         (scalpello-app--minibuffer (lambda () (read-string (concat what ": "))) give refuse)))
      (`(line ,declarations ,text)
       ;; the kernel checks the line; its plan asks here, as this application, request by request
       (let ((driven scalpello-app--driven)
             (agent scalpello-app--agent))
         (scalpello-line-carry declarations text
                               (lambda (r give refuse)
                                 (let ((scalpello-app--driven driven)
                                       (scalpello-app--agent agent))
                                   (scalpello-app--ask buffer r give refuse)))
                               (lambda (a) (funcall give (scalpello-app--datum a)))
                               refuse)))
      (_ (scalpello-plan-call scalpello-app--services r give refuse scalpello-app--roots))))))

(defun scalpello-app--permitted (r)
  "Whether the application of this buffer may ask R: always, unless it is a tavola.
A tavola may ask what its needs permit, as affresco/tavola.bot decides."
  (or (null scalpello-app--tavola)
      (scalpello-affresco-tavola-permitted?
       (scalpello-affresco-tavola-Tavola.needs scalpello-app--tavola) scalpello-app--given r)))

;;;; Listening: what the application subscribes to, offered by Emacs

;; A source is a function (ARGUMENTS EMIT): it arranges for EMIT to be
;; called with data each time something happens, and returns the
;; function that stops it.  Every source is something Emacs offers; this
;; file offers one itself, and an application's shell adds its own (a
;; process that talks, a file that changes).

(defvar-local scalpello-app--sources nil "Alist NAME → source function.")

(defvar-local scalpello-app--listening nil
  "Alist SUBSCRIPTION → the function that stops it.
A subscription is the datum the core declared: (listen LABEL SOURCE ARGUMENTS).")

(defun scalpello-app--on-revert (_arguments emit)
  "The source \"emacs/revert\": EMIT is called when the buffer is reverted.
In `special-mode' that is the key g; `revert-buffer' is Emacs's."
  (setq-local revert-buffer-function (lambda (&rest _) (funcall emit nil)))
  (let ((buffer (current-buffer)))
    (lambda ()
      (when (buffer-live-p buffer)
        (with-current-buffer buffer (kill-local-variable 'revert-buffer-function))))))

(defun scalpello-app--settle ()
  "Listen to what the core now declares, and to nothing else.
What it no longer declares is stopped; what is new is started.  A
source that ended by itself is not started again while it is still
declared: whether to listen again is for the core to say."
  (let ((wanted (scalpello-affresco-app-app-listening scalpello-app--app scalpello-app--model))
        (buffer (current-buffer))
        kept)
    (dolist (entry scalpello-app--listening)
      (if (member (car entry) wanted)
          (push entry kept)
        (funcall (cdr entry))))
    (dolist (subscription wanted)
      (unless (assoc subscription kept)
        (pcase-let ((`(listen ,label ,source ,arguments) subscription))
          (when (and scalpello-app--tavola
                     (not (scalpello-affresco-tavola-may-listen?
                           (scalpello-affresco-tavola-Tavola.needs scalpello-app--tavola)
                           scalpello-app--given subscription)))
            (user-error "%s did not declare what it listens to: %S"
                        (scalpello-affresco-tavola-Tavola.name scalpello-app--tavola) subscription))
          (let ((start (or (alist-get source scalpello-app--sources nil nil #'equal)
                           (user-error "Nobody offers «%s» to listen to" source))))
            (push (cons subscription
                        (funcall start arguments
                                 (lambda (data) (scalpello-app--deliver buffer label data))))
                  kept)))))
    (setq scalpello-app--listening kept)))

(defun scalpello-app--stop-listening ()
  "Stop every source of this buffer: it is being killed."
  (dolist (entry scalpello-app--listening)
    (funcall (cdr entry)))
  (setq scalpello-app--listening nil)
  (when scalpello-app--on-finish
    (let ((waiting scalpello-app--on-finish))
      (setq scalpello-app--on-finish nil)
      (funcall (cdr waiting) (format "%s was closed before it finished" (buffer-name))))))

;;;; Commands

(defun scalpello-app-start (name app services &optional sources roots tavola given on-finish)
  "Open the application APP in a buffer called NAME.
SERVICES is an alist from service name to a function of three
arguments: the list of arguments, the function to call with the answer
when it is ready, and the function to call instead with the reason if
there is none.  SOURCES is an alist from source name to a function of two
arguments: the list of arguments, and the function to call with each
event; it returns the function that stops it.  ROOTS is an alist from
the name of a root to its directory: the only places where the
application's files may be.  TAVOLA is the tavola the application comes
from, if it is one: then it may ask only what its needs permit, GIVEN
what the person chose (a function from a name to a datum).  ON-FINISH,
\(GIVE . REFUSE), is for a plan that opened it: GIVE gets what it finishes
with; REFUSE is called if it is closed before."
  (let ((buffer (get-buffer-create name)))
    (with-current-buffer buffer
      (scalpello-app--stop-listening)
      (scalpello-app-mode)
      (setq scalpello-app--app app
            scalpello-app--services services
            scalpello-app--roots roots
            scalpello-app--tavola tavola
            scalpello-app--given given
            scalpello-app--sources (append `(("emacs/revert" . scalpello-app--on-revert)
                                             ("files/watch" . ,(scalpello-asking-watch roots))
                                             ("process/lines" . scalpello-asking-lines)
                                             ("process/json" . scalpello-asking-json))
                                           sources)
            scalpello-app--said nil
            scalpello-app--question nil
            scalpello-app--on-finish on-finish)
      (add-hook 'kill-buffer-hook #'scalpello-app--stop-listening nil t)
      (scalpello-app--enter buffer (lambda () (scalpello-affresco-app-app-start app))))
    (pop-to-buffer-same-window buffer)
    buffer))

;;;; Look and press: the application without a keyboard

(defun scalpello-app-look (&optional buffer)
  "What is seen in the application of BUFFER (or of the current buffer).
A plist: :title, :rows (each one ID, TEXT and its keys as pairs
\(KEY . NAME)), :anywhere (the keys that hold on every row), :point (the
id of the row point is on), :said (the last word said, if it was said
since the last key) and :question
\(WHAT and the CHOICES, if a question awaits an answer).  It is the
page the core described, not the text read back from the buffer."
  (with-current-buffer (or buffer (current-buffer))
    (scalpello-app--redraw)
    (let ((keys (lambda (actions) (mapcar (lambda (a) (cons (nth 1 a) (nth 2 a))) actions)))
          (lines (nth 1 scalpello-app--page)))
      (list :title (when-let ((heading (or (cl-find 'heading-line lines :key #'caadr)
                                           (car lines))))
                     (scalpello-app--line-text heading))
            :rows (cl-loop for line in lines
                           when (scalpello-app--line-id line)
                           collect (list (scalpello-app--line-id line)
                                         (scalpello-app--line-text line)
                                         (funcall keys (nth 4 line))))
            :anywhere (funcall keys (nth 2 scalpello-app--page))
            :point (get-text-property (line-beginning-position) 'scalpello-key)
            :said (and (> (length scalpello-app--said) scalpello-app--said-before)
                       (car scalpello-app--said))
            :question (and scalpello-app--question
                           (list (nth 0 scalpello-app--question)
                                 (nth 1 scalpello-app--question)))))))

(cl-defun scalpello-app-press (key &optional row buffer)
  "Press KEY in the application of BUFFER, after going to the row ROW.
The key goes through the buffer's keymap, as if it came from the
keyboard: what holds is what would hold for a person, Emacs's own keys
included.  While a question waits, only C-g holds: it gives it up, as in
the minibuffer.  Return what is seen afterwards."
  (with-current-buffer (or buffer (current-buffer))
    (when scalpello-app--question
      ;; as in the minibuffer: C-g gives the question up, and the plan is told so
      (if (not (equal key "C-g"))
          (user-error "A question is pending: %s (answer it, or press C-g)"
                      (nth 0 scalpello-app--question))
        (let ((refuse (nth 3 scalpello-app--question))
              (scalpello-app--driven t))
          (setq scalpello-app--question nil)
          (funcall refuse "nothing was chosen"))
        (cl-return-from scalpello-app-press (scalpello-app-look))))
    (setq scalpello-app--said-before (length scalpello-app--said))
    ;; what holds is what is painted: if the page changed, it is painted first
    (scalpello-app--redraw)
    (when row
      (or (scalpello-app--go-to-row row)
          (user-error "There is no row «%s»" row)))
    (let ((command (key-binding (kbd key)))
          (scalpello-app--driven t))
      ;; in a buffer one only looks at, a key with nothing to do is bound to `undefined'
      (cond ((and (commandp command) (not (eq command 'undefined))) (call-interactively command))
            (t (user-error "Here %s does nothing" key))))
    (scalpello-app-look)))

(defun scalpello-app-answer (answer &optional buffer)
  "Give ANSWER to the pending question in the application of BUFFER.
Only one of the offered choices is accepted, as in the minibuffer; to a
question that wants words, any text.
Return what is seen afterwards."
  (with-current-buffer (or buffer (current-buffer))
    (pcase-let ((`(,what ,choices ,give ,_refuse ,in-person)
                 (or scalpello-app--question (user-error "No question is pending"))))
      (when (and in-person scalpello-app--agent)
        (user-error "Only a person can answer «%s»" what))
      (unless (or (eq choices 'any) (member answer choices))
        (user-error "«%s» is not among the choices of «%s»: %s"
                    answer what (string-join choices ", ")))
      (setq scalpello-app--question nil)
      (let ((scalpello-app--driven t))
        (funcall give (scalpello-app--datum answer))))
    (scalpello-app-look)))

(provide 'scalpello-app)
;;; scalpello-app.el ends here
