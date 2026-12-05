;;; scalpello-stacks.el --- Stacks on clusters: read, and change what is declared  -*- lexical-binding: t; -*-

;;; Commentary:
;; The model is in core/stacks.rkt, in bottega: stacks, components,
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
(require 'scalpello-app)                ; to translate Emacs values into Datum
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
  (with-temp-file file
    (insert (json-serialize object :null-object :null :false-object :false))
    (json-pretty-print-buffer)
    (goto-char (point-max))
    (insert "\n")))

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

(defun scalpello-stacks--live (cluster)
  "The Deployments of CLUSTER that belong to a stack: alist NAME → object."
  (let ((output (funcall scalpello-stacks-kubectl-function cluster
                         "get" "deployments" "--all-namespaces"
                         "-l" "app.kubernetes.io/part-of" "-o" "json")))
    (mapcar (lambda (o) (cons (scalpello-stacks--name o) o))
            (scalpello-stacks--in (scalpello-stacks--json output) "items"))))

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

(defun scalpello-stacks--raw-components (repo cluster)
  "What was read of CLUSTER, not yet in the model.
A list of (STACK NAME KIND DECLARED REQUESTED OBSERVED): what REPO
declares, what the cluster was asked for, and what is observed."
  (let ((live (scalpello-stacks--live cluster)))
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
   (scalpello-stacks--raw-components repo cluster)))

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

(defun scalpello-stacks--in-words (new)
  "The declared state NEW, said in a few words for the commit message."
  (if (stringp (nth 1 new))
      (format "paused (%s)" (nth 1 new))
    (format "%d replicas of %s" (nth 1 new) (nth 0 new))))

(defun scalpello-stacks-change (repo cluster name new)
  "Declare in REPO that on CLUSTER the component NAME must be NEW.
NEW is (IMAGE REPLICAS) or (IMAGE REASON-OF-THE-PAUSE).  The model
judges the change; if it does not pass, nothing is written and the
error names the rule, or the aspect this repository cannot express.
If it passes: write, read back what was written, and if it is what was
wanted, commit.  Return the commit message."
  (let* ((file (scalpello-stacks--file repo cluster name))
         (manifest (scalpello-stacks--read-file file))
         (old (scalpello-stacks--requested manifest))
         (environment (or (cdr (assoc cluster (scalpello-stacks-clusters repo))) "staging")))
    (pcase (scalpello-stacks-core-judge-data
            (scalpello-stacks-capabilities) environment
            (or (scalpello-stacks--label manifest "component") "")
            (scalpello-app--datum old) (scalpello-app--datum new))
      (`(permitted)
       (if (equal old new)
           (user-error "%s on %s is already so" name cluster)
         (scalpello-stacks--write file new)
         ;; translation validation: what was written must read back as what was wanted
         (let ((read-back (scalpello-stacks--requested (scalpello-stacks--read-file file))))
           (unless (equal read-back new)
             (scalpello-stacks--git repo "checkout" "--" file)
             (error "Wrote %S, read back %S: the adapter did not write what was wanted"
                    new read-back)))
         (let ((message (format "%s/%s: %s" cluster name (scalpello-stacks--in-words new))))
           (scalpello-stacks--git repo "add" "--" file)
           (scalpello-stacks--git repo "commit" "-q" "-m" message)
           message)))
      (`(forbidden ,why) (user-error "Forbidden: %s" why))
      (`(inexpressible ,why) (user-error "Cannot be written: %s" why)))))

;;;; The page: every stack on every cluster (core/stacks-view.rkt)

(defcustom scalpello-stacks-repository nil
  "The repository that declares the stacks, the one ArgoCD reads.
nil to be asked each time."
  :type '(choice directory (const nil))
  :group 'tools)

(defun scalpello-stacks-read-all (repo)
  "Everything REPO declares and its clusters show, as data for the page.
A list of (STACK PLEDGES PLACEMENTS): the pledges as the charter writes
them, and for each cluster its name, its environment and the components
of the stack there, each as `scalpello-stacks--raw-components' gives it."
  (let* ((charter (scalpello-stacks--charter repo))
         (per-cluster (mapcar (lambda (c)
                                (list (car c) (cdr c)
                                      (scalpello-stacks--raw-components repo (car c))))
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

;;;###autoload
(defun scalpello-stacks (repo)
  "Open the page of the stacks REPO declares, on every cluster at once."
  (interactive
   (list (or scalpello-stacks-repository
             (read-directory-name "Repository that declares the stacks: "))))
  (scalpello-app-start
   "*stacks*"
   (scalpello-stacks-view-core-fleet)
   `(("stacks/read"
      . ,(lambda (_arguments reply)
           (funcall reply
                    (condition-case err
                        (scalpello-stacks-read-all repo)
                      (error (error-message-string err)))))))))

(provide 'scalpello-stacks)
;;; scalpello-stacks.el ends here
