;;; scalpello-stacks.el --- Stacks on clusters: read, and change what is declared  -*- lexical-binding: t; -*-

;;; Commentary:
;; The model is in core/stacks.bot, in bottega: stacks, components,
;; declared and observed, the rules, the pledges, the capabilities of an
;; adapter.  Here is what touches the world, and is opaque to the model:
;;
;; - the cluster reader: it asks kubectl for the Deployments of a
;;   cluster and derives, for each component, what was requested of it
;;   and what is observed.  It only reads: a cluster is never written
;;   from here.
;; - the repository adapter: it knows the shape of the files ArgoCD
;;   reads.  This is the first and the simplest: a directory per
;;   cluster, a JSON file per component, the manifest as it is.  It
;;   declares its capabilities (image, replicas and pause for services
;;   and workers; nothing for jobs), and reads and writes those files.
;;
;; Changing means: let the model judge the change (the rules, and what
;; the adapter can express); write; read back what was written and
;; compare it with what was wanted; and only then commit.  Bringing the
;; commit to the clusters is ArgoCD's job.
;;
;; The conventions the reader expects on the manifests:
;;   app.kubernetes.io/part-of     the stack
;;   app.kubernetes.io/component   the kind: service or worker
;;   scalpello.avit.io/pause       the reason of the pause (with zero replicas)
;;
;; For beginners -- what reading this file teaches:
;;
;; - `json-parse-string' turns a JSON text into Emacs values: here
;;   objects become hash tables with string keys, arrays become vectors.
;;   `gethash' reads a key, `aref' a slot of the vector.
;; - `call-process' runs a program and collects its output: that is how
;;   Emacs talks to kubectl and to git, without remaking them.
;; - A variable holding a function (`scalpello-stacks-kubectl-function')
;;   lets the tests put a fake cluster in the place of kubectl.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'json)
(require 'filenotify)
(require 'scalpello-app)
(require 'scalpello-plan)                ; to follow plans, and translate Emacs values
(require 'scalpello-stacks-core)
(require 'scalpello-stacks-view-core)

(defconst scalpello-stacks-pause-annotation "scalpello.avit.io/pause"
  "The annotation that carries the reason of a declared pause.")

(defvar scalpello-stacks-kubectl-function #'scalpello-stacks--kubectl
  "Function that calls kubectl: (CONTEXT &rest ARGUMENTS) → what it prints.")

(defun scalpello-stacks--kubectl (context &rest arguments)
  "Call kubectl on CONTEXT with ARGUMENTS; return what it prints."
  (let ((errors (make-temp-file "kubectl-errors")))
    (unwind-protect
        (with-temp-buffer
          (let ((code (apply #'call-process "kubectl" nil (list t errors) nil
                             "--context" context arguments)))
            (unless (eql code 0)
              (error "kubectl %s: %s" (string-join arguments " ")
                     (with-temp-buffer (insert-file-contents errors) (string-trim (buffer-string)))))
            (buffer-string)))
      (delete-file errors))))

;;;; JSON: reading and writing without losing anything

(defun scalpello-stacks--json (text)
  "TEXT, JSON, as Emacs values: hash tables, vectors, :null, :false."
  (json-parse-string text :object-type 'hash-table :array-type 'array
                     :null-object :null :false-object :false))

(defun scalpello-stacks--read-file (file)
  "The JSON object written in FILE."
  (with-temp-buffer
    (insert-file-contents file)
    (scalpello-stacks--json (buffer-string))))

(defun scalpello-stacks--write-file (file object)
  "Write OBJECT to FILE as JSON, one key per line."
  (let ((coding-system-for-write 'utf-8-unix))
    (with-temp-file file
      ;; json-serialize gives UTF-8 bytes: decoded, the buffer holds characters
      (insert (decode-coding-string
               (json-serialize object :null-object :null :false-object :false) 'utf-8))
      (json-pretty-print-buffer)
      (goto-char (point-max))
      (insert "\n"))))

(defun scalpello-stacks--in (object &rest path)
  "Go down into OBJECT along PATH: keys (strings) and slots (numbers).
Return nil if a step is missing."
  (dolist (step path object)
    (setq object
          (cond ((and (hash-table-p object) (stringp step)) (gethash step object))
                ((and (vectorp object) (integerp step) (< step (length object))) (aref object step))
                (t nil)))))

;;;; From the manifest to the shape the model reads

(defun scalpello-stacks--requested (object)
  "What OBJECT, a Deployment, requests.
It is (IMAGE REPLICAS), or (IMAGE REASON) if it is paused."
  (let ((image (scalpello-stacks--in object "spec" "template" "spec" "containers" 0 "image"))
        (replicas (let ((n (scalpello-stacks--in object "spec" "replicas"))) (if (integerp n) n 1)))
        (pause (scalpello-stacks--in object "metadata" "annotations"
                                     scalpello-stacks-pause-annotation)))
    (if (and (stringp pause) (eql replicas 0))
        (list image pause)
      (list image replicas))))

(defun scalpello-stacks--observed (object)
  "What is observed of OBJECT, a live Deployment: (READY IMAGE)."
  (let* ((number (lambda (&rest path)
                   (let ((n (apply #'scalpello-stacks--in object path))) (if (integerp n) n 0))))
         (replicas (funcall number "spec" "replicas"))
         (settled (and (eql (funcall number "status" "updatedReplicas") replicas)
                       (eql (funcall number "status" "observedGeneration")
                            (funcall number "metadata" "generation")))))
    (list (funcall number "status" "readyReplicas")
          (if settled
              (scalpello-stacks--in object "spec" "template" "spec" "containers" 0 "image")
            "(updating)"))))

(defun scalpello-stacks--name (object)
  "The name of OBJECT, a manifest."
  (scalpello-stacks--in object "metadata" "name"))

(defun scalpello-stacks--label (object which)
  "The label app.kubernetes.io/WHICH of OBJECT."
  (scalpello-stacks--in object "metadata" "labels" (concat "app.kubernetes.io/" which)))

;;;; The cluster reader

(defconst scalpello-stacks--get
  '("get" "deployments" "--all-namespaces" "-l" "app.kubernetes.io/part-of" "-o" "json")
  "What is asked of kubectl to read the Deployments that belong to a stack.")

(defun scalpello-stacks--live-from (output)
  "The Deployments in OUTPUT, what kubectl printed: alist NAME → object."
  (mapcar (lambda (o) (cons (scalpello-stacks--name o) o))
          (scalpello-stacks--in (scalpello-stacks--json output) "items")))

(defun scalpello-stacks--live (cluster)
  "The Deployments of CLUSTER that belong to a stack: alist NAME → object.
It waits for kubectl: for the page, see `scalpello-stacks-read-all'."
  (scalpello-stacks--live-from
   (apply scalpello-stacks-kubectl-function cluster scalpello-stacks--get)))

;;;; The repository adapter: a directory per cluster, a JSON file per component

(defun scalpello-stacks-capabilities ()
  "What this adapter can write, kind by kind."
  (scalpello-stacks-core-capabilities-of '("image" "replicas" "pause")
                                         '("image" "replicas" "pause")
                                         '()))

(defun scalpello-stacks--file (repo cluster name)
  "The file in REPO that declares component NAME on CLUSTER."
  (expand-file-name (concat name ".json") (expand-file-name cluster repo)))

(defun scalpello-stacks--declared (repo cluster)
  "The manifests REPO declares for CLUSTER, in order of name."
  (mapcar #'scalpello-stacks--read-file
          (directory-files (expand-file-name cluster repo) t "\\.json\\'")))

(defun scalpello-stacks--write (file new)
  "Bring the declared state NEW into the manifest of FILE."
  (let* ((object (scalpello-stacks--read-file file))
         (metadata (gethash "metadata" object))
         (annotations (or (gethash "annotations" metadata)
                          (puthash "annotations" (make-hash-table :test 'equal) metadata))))
    (puthash "image" (nth 0 new)
             (scalpello-stacks--in object "spec" "template" "spec" "containers" 0))
    (if (stringp (nth 1 new))
        (progn (puthash "replicas" 0 (gethash "spec" object))
               (puthash scalpello-stacks-pause-annotation (nth 1 new) annotations))
      (puthash "replicas" (nth 1 new) (gethash "spec" object))
      (remhash scalpello-stacks-pause-annotation annotations))
    (when (zerop (hash-table-count annotations))
      (remhash "annotations" metadata))
    (scalpello-stacks--write-file file object)))

(defun scalpello-stacks--git (repo &rest arguments)
  "Call git in REPO with ARGUMENTS; return what it prints, or signal the error."
  (with-temp-buffer
    (let ((code (apply #'call-process "git" nil t nil "-C" (expand-file-name repo) arguments)))
      (unless (eql code 0)
        (error "git %s: %s" (string-join arguments " ") (string-trim (buffer-string))))
      (string-trim (buffer-string)))))

;;;; What the repository says of itself: the clusters, and what the stacks pledge

(defun scalpello-stacks--charter (repo)
  "The charter of REPO, written in stacks.eld.
It names the clusters, each with its environment, and what the stacks pledge."
  (with-temp-buffer
    (insert-file-contents (expand-file-name "stacks.eld" repo))
    (read (current-buffer))))

(defun scalpello-stacks-clusters (repo)
  "The clusters of REPO: alist NAME → ENVIRONMENT."
  (plist-get (scalpello-stacks--charter repo) :clusters))

;;;; Reading: git and cluster together, in the model

(defun scalpello-stacks--raw-components (repo cluster live)
  "What was read of CLUSTER, not yet in the model.
A list of (STACK NAME KIND DECLARED REQUESTED OBSERVED): what REPO
declares, what the cluster was asked for, and what is observed.  LIVE
is what the cluster has, as `scalpello-stacks--live-from' gives it."
  (progn
    (mapcar
     (lambda (manifest)
       (let* ((name (scalpello-stacks--name manifest))
              (alive (cdr (assoc name live)))
              (declared (scalpello-stacks--requested manifest)))
         (list (scalpello-stacks--label manifest "part-of")
               name
               (or (scalpello-stacks--label manifest "component") "")
               declared
               ;; ponytail: a component not yet on the cluster reads as zero replicas
               (if alive (scalpello-stacks--requested alive) (list (car declared) 0))
               (if alive (scalpello-stacks--observed alive) (list 0 "(absent)")))))
     (scalpello-stacks--declared repo cluster))))

(defun scalpello-stacks-components (repo cluster)
  "The components of CLUSTER in REPO: a list of pairs (STACK . COMPONENT).
Each component puts together what REPO declares, what the cluster was
asked for, and what is observed."
  (mapcar
   (lambda (raw)
     (pcase-let ((`(,stack ,name ,kind ,declared ,requested ,observed) raw))
       (pcase (scalpello-stacks-core-read-component
               name kind
               (scalpello-app--datum declared)
               (scalpello-app--datum requested)
               (scalpello-app--datum observed))
         (`(read ,component) (cons stack component))
         (`(unreadable ,why) (user-error "%s: %s" cluster why)))))
   (scalpello-stacks--raw-components repo cluster (scalpello-stacks--live cluster))))

(defun scalpello-stacks-health (repo cluster)
  "The health of every component of CLUSTER in REPO: alist NAME → word."
  (mapcar (lambda (c) (cons (scalpello-stacks-core-Component.name (cdr c))
                            (scalpello-stacks-core-health-in-words (cdr c))))
          (scalpello-stacks-components repo cluster)))

(defun scalpello-stacks-warnings (repo)
  "What the stacks of REPO do not guarantee: alist STACK → list of warnings.
Each stack is looked at on all the clusters together."
  (let* ((charter (scalpello-stacks--charter repo))
         (per-cluster (mapcar (lambda (c)
                                (list (car c) (cdr c) (scalpello-stacks-components repo (car c))))
                              (plist-get charter :clusters))))
    (mapcar
     (lambda (stack)
       (pcase-let ((`(,name . ,pledges) stack))
         (cons name
               (scalpello-stacks-core-warnings
                (scalpello-stacks-core-stack-of
                 name
                 (mapcar (lambda (p) (scalpello-stacks-core-pledge-of (car p) (cdr p))) pledges)
                 (mapcar (lambda (c)
                           (pcase-let ((`(,cluster ,environment ,components) c))
                             (scalpello-stacks-core-on-cluster
                              cluster environment
                              (mapcar #'cdr (cl-remove-if-not (lambda (x) (equal (car x) name))
                                                              components)))))
                         per-cluster))))))
     (plist-get charter :stacks))))

;;;; Changing: judge, write, read back, and only then commit

(defun scalpello-stacks--change-services (repo)
  "What the plan of a change may ask of REPO: each service a few lines of Emacs."
  (let ((file (lambda (cluster name) (scalpello-stacks--file repo cluster name)))
        (done (lambda (give) (funcall give nil))))
    `(("stacks/declared-now"
       . ,(lambda (at give _refuse)
            (pcase-let* ((`(,cluster ,name) at)
                         (manifest (scalpello-stacks--read-file (funcall file cluster name))))
              (funcall give
                       (list (or (cdr (assoc cluster (scalpello-stacks-clusters repo))) "staging")
                             (or (scalpello-stacks--label manifest "component") "")
                             (scalpello-stacks--requested manifest))))))
      ("stacks/write"
       . ,(lambda (arguments give _refuse)
            (pcase-let ((`(,new ,cluster ,name) arguments))
              (scalpello-stacks--write (funcall file cluster name) new)
              (funcall done give))))
      ("stacks/read-back"
       . ,(lambda (at give _refuse)
            (funcall give (scalpello-stacks--requested
                           (scalpello-stacks--read-file (apply file at))))))
      ("stacks/commit"
       . ,(lambda (arguments give _refuse)
            (pcase-let ((`(,message ,cluster ,name) arguments))
              (scalpello-stacks--git repo "add" "--" (funcall file cluster name))
              (scalpello-stacks--git repo "commit" "-q" "-m" message)
              (funcall done give))))
      ("stacks/undo"
       . ,(lambda (at give _refuse)
            (scalpello-stacks--git repo "checkout" "HEAD" "--" (apply file at)) ; the index too
            (funcall done give))))))

(defun scalpello-stacks-change (repo cluster name new)
  "Declare in REPO that on CLUSTER the component NAME must be NEW.
NEW is (IMAGE REPLICAS) or (IMAGE REASON-OF-THE-PAUSE).  The change is a
plan written in bottega (core/stacks.bot: changing): ask what is
declared now, judge, write, read back what was written, and commit only
if it is what was wanted; whatever fails after the writing began, undo
it.  Here every step it asks is done with what Emacs has.  If the plan
stops, the `user-error' says why: the rule, the aspect this repository
cannot express, or a writing that did not read back.  Return the commit
message."
  (scalpello-plan-now
   (scalpello-stacks-core-changing (scalpello-stacks-capabilities) cluster name
                                   (scalpello-plan-datum new)
                                   (scalpello-stacks-view-core-change-message
                                    cluster name (scalpello-plan-datum new)))
   (scalpello-stacks--change-services repo)))

;;;; The page: every stack on every cluster (core/stacks-view.bot)

(defcustom scalpello-stacks-repository nil
  "The repository that declares the stacks, the one ArgoCD reads.
nil to be asked each time."
  :type '(choice directory (const nil))
  :group 'tools)

(defvar scalpello-stacks-kubectl-async-function #'scalpello-stacks--kubectl-async
  "Function (CONTEXT ARGUMENTS CALLBACK) that calls kubectl without waiting.
CALLBACK gets (t . OUTPUT) when kubectl is done, or (nil . REASON).")

(defun scalpello-stacks--kubectl-async (context arguments callback)
  "Call kubectl on CONTEXT with ARGUMENTS; CALLBACK gets the outcome.
Emacs runs it as a process of its own and goes on; the sentinel calls
back.  A kubectl replaced in `scalpello-stacks-kubectl-function' (the
tests do) is asked directly, and answers at once."
  (if (not (eq scalpello-stacks-kubectl-function #'scalpello-stacks--kubectl))
      (funcall callback
               (condition-case err
                   (cons t (apply scalpello-stacks-kubectl-function context arguments))
                 (error (cons nil (error-message-string err)))))
    (let* ((output (generate-new-buffer " *kubectl*"))
           (errors (generate-new-buffer " *kubectl-errors*"))
           ;; a pipe of its own for what kubectl complains of, and nothing written in it but that
           (complaints (make-pipe-process :name "kubectl-errors" :buffer errors
                                          :noquery t :sentinel #'ignore)))
      (condition-case err
          (make-process
           :name "kubectl" :buffer output :stderr complaints :noquery t :connection-type 'pipe
           :command `("kubectl" "--context" ,context ,@arguments)
           :sentinel
           (lambda (process _event)
             (unless (process-live-p process)
               (let ((ok (eql (process-exit-status process) 0))
                     (text (with-current-buffer output (buffer-string)))
                     (complaint (with-current-buffer errors (string-trim (buffer-string)))))
                 (kill-buffer output)
                 (kill-buffer errors)
                 (funcall callback (if ok (cons t text) (cons nil complaint)))))))
        (error (kill-buffer output)
               (kill-buffer errors)
               (funcall callback (cons nil (error-message-string err))))))))

(defun scalpello-stacks--assemble (repo charter lives)
  "The data for the page: what REPO declares by CHARTER, and what is live.
LIVES is an alist CLUSTER → the Deployments read there.  The result is a
list of (STACK PLEDGES PLACEMENTS): the pledges as the charter writes
them, and for each cluster its name, its environment and the components
of the stack there, each as `scalpello-stacks--raw-components' gives it."
  (let ((per-cluster
         (mapcar (lambda (c)
                   (list (car c) (cdr c)
                         (scalpello-stacks--raw-components
                          repo (car c) (cdr (assoc (car c) lives)))))
                 (plist-get charter :clusters))))
    (mapcar
     (lambda (stack)
       (pcase-let ((`(,name . ,pledges) stack))
         (list name
               pledges
               (mapcar (lambda (c)
                         (pcase-let ((`(,cluster ,environment ,components) c))
                           (list cluster environment
                                 (mapcar #'cdr (cl-remove-if-not
                                                (lambda (x) (equal (car x) name))
                                                components)))))
                       per-cluster))))
     (plist-get charter :stacks))))

(defun scalpello-stacks-read-all (repo give refuse)
  "Read what REPO declares and what its clusters have, and GIVE it.
Every cluster is asked at once and none is waited for: GIVE is called
when the last has answered, with the data for the page; REFUSE instead,
with the reason, if something could not be read."
  (condition-case err
      (let* ((charter (scalpello-stacks--charter repo))
             (clusters (mapcar #'car (plist-get charter :clusters)))
             (awaited (length clusters))
             lives failure)
        (if (null clusters)
            (funcall give (scalpello-stacks--assemble repo charter nil))
          (dolist (cluster clusters)
            (funcall
             scalpello-stacks-kubectl-async-function cluster scalpello-stacks--get
             (lambda (outcome)
               (condition-case err
                   (if (car outcome)
                       (push (cons cluster (scalpello-stacks--live-from (cdr outcome))) lives)
                     (setq failure (or failure (format "%s: %s" cluster (cdr outcome)))))
                 (error (setq failure (or failure (format "%s: %s" cluster
                                                          (error-message-string err))))))
               (setq awaited (1- awaited))
               (when (zerop awaited)
                 (if failure
                     (funcall refuse failure)
                   (condition-case err
                       (funcall give (scalpello-stacks--assemble repo charter lives))
                     (error (funcall refuse (error-message-string err)))))))))))
    (error (funcall refuse (error-message-string err)))))

;;;; Listening to a cluster: a kubectl that stays, and tells

(defun scalpello-stacks--event (event)
  "What EVENT, one line of a watch, says: (NAME REQUESTED OBSERVED).
A Deployment that was deleted reads as asked for nothing and absent."
  (let ((object (gethash "object" event)))
    (if (equal (gethash "type" event) "DELETED")
        (list (scalpello-stacks--name object)
              (list (car (scalpello-stacks--requested object)) 0)
              (list 0 "(absent)"))
      (list (scalpello-stacks--name object)
            (scalpello-stacks--requested object)
            (scalpello-stacks--observed object)))))

(defun scalpello-stacks--take-events (emit)
  "Give EMIT every whole event at the start of the buffer, and remove it.
What is left is the beginning of an event still arriving."
  (goto-char (point-min))
  (while (condition-case nil
             (let ((event (json-parse-buffer :object-type 'hash-table :array-type 'array
                                             :null-object :null :false-object :false)))
               (delete-region (point-min) (point))
               (funcall emit (scalpello-stacks--event event))
               t)
           (json-end-of-file nil)
           (json-parse-error nil)))
  (goto-char (point-max)))

(defvar scalpello-stacks-watch-function #'scalpello-stacks--watch
  "Function (CONTEXT EMIT) that listens to a cluster; it returns what stops it.
EMIT gets (NAME REQUESTED OBSERVED) each time a Deployment of a stack
changes, and a string, the reason, if the listening ends by itself.")

(defun scalpello-stacks--watch (context emit)
  "Listen to CONTEXT with a kubectl that stays; EMIT gets each change.
Emacs keeps the process and calls the filter when it speaks: nothing is
asked again.  Return the function that stops it."
  (let* ((buffer (generate-new-buffer " *kubectl-watch*"))
         (stopped nil)
         (process
          (make-process
           :name "kubectl-watch" :buffer buffer :noquery t :connection-type 'pipe
           :command `("kubectl" "--context" ,context
                      "get" "deployments" "--all-namespaces" "-l" "app.kubernetes.io/part-of"
                      "--watch" "--output-watch-events" "-o" "json")
           :filter (lambda (process text)
                     (when (buffer-live-p (process-buffer process))
                       (with-current-buffer (process-buffer process)
                         (goto-char (point-max))
                         (insert text)
                         (scalpello-stacks--take-events emit))))
           :sentinel (lambda (process _event)
                       (unless (process-live-p process)
                         (let ((last-words (when (buffer-live-p buffer)
                                             (with-current-buffer buffer
                                               (string-trim (buffer-string))))))
                           (when (buffer-live-p buffer) (kill-buffer buffer))
                           (unless stopped
                             (funcall emit
                                      (if (or (null last-words) (string-empty-p last-words))
                                          (format "the watch on %s ended" context)
                                        (format "the watch on %s ended: %s"
                                                context last-words))))))))))
    (lambda ()
      (setq stopped t)
      (when (process-live-p process) (delete-process process)))))

;;;; Listening to what is declared: files, and Emacs knows when files change

(defvar scalpello-stacks-declared-watch-function #'scalpello-stacks--watch-declared
  "Function (REPO EMIT) that listens to what REPO declares.
It returns the function that stops it.
EMIT is called, with nil, each time a file of what is declared changes.")

(defun scalpello-stacks--watch-declared (repo emit)
  "Call EMIT with nil when REPO's charter or a manifest of a cluster changes.
The watching is Emacs's (`file-notify-add-watch'): the directory of the
repository, for the charter, and one directory per cluster.  Return the
function that stops it."
  (let* ((clusters (ignore-errors (mapcar #'car (scalpello-stacks-clusters repo))))
         (directories (cons (expand-file-name repo)
                            (mapcar (lambda (c) (expand-file-name c repo)) clusters)))
         (watches (delq nil
                        (mapcar (lambda (directory)
                                  (ignore-errors
                                    (file-notify-add-watch
                                     directory '(change) (lambda (_event) (funcall emit nil)))))
                                directories))))
    (lambda () (mapc #'file-notify-rm-watch watches))))

;;;###autoload
(defun scalpello-stacks (repo)
  "Open the page of the stacks REPO declares, on every cluster at once.
The page is read once, without waiting; then each cluster tells its own
changes, and the files of what is declared tell theirs, and the page
follows.  g reads everything again."
  (interactive
   (list (or scalpello-stacks-repository
             (read-directory-name "Repository that declares the stacks: "))))
  (scalpello-app-start
   "*stacks*"
   (scalpello-stacks-view-core-fleet-for (scalpello-stacks-capabilities))
   `(("stacks/read" . ,(lambda (_arguments give refuse)
                          (scalpello-stacks-read-all repo give refuse)))
     ;; c on a component: the same plan as `scalpello-stacks-change', asked from the page
     ,@(scalpello-stacks--change-services repo))
   `(("stacks/declared"
      . ,(lambda (_arguments emit)
           (funcall scalpello-stacks-declared-watch-function repo emit)))
     ("stacks/watch"
      . ,(lambda (arguments emit)
           (let ((cluster (car arguments)))
             (funcall scalpello-stacks-watch-function cluster
                      (lambda (told)
                        (funcall emit (if (stringp told) told (cons cluster told)))))))))))

(provide 'scalpello-stacks)
;;; scalpello-stacks.el ends here
