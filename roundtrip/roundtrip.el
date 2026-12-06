;;; roundtrip.el --- The whole loop: declare in git, sync, observe, change  -*- lexical-binding: t; -*-

;;; Commentary:
;; One run of everything, end to end, on clusters that exist.
;;
;; A git repository declares a stack, "shop", on two production clusters:
;; api and checkout (services) and queue (a worker).  Then, step by step:
;;
;;   - before any sync, every component is "unsynced"
;;   - after the sync the clusters converge, and nothing is warned about
;;   - a forbidden change (one replica in production, a `latest' image) is
;;     refused, and nothing is written
;;   - an allowed change is written, read back, committed; git is ahead of
;;     the cluster until the sync, then the cluster converges
;;   - checkout is paused on one cluster: the other holds, no warning
;;   - checkout is paused on both: the change is allowed, and the stack warns
;;     that it no longer undertakes to sell
;;
;; All of it is seen and done on the page of the tavola stacks (tavole/stacks,
;; core/stacks-view.bot), open for the whole run, as a person would: it is
;; read once, and then it follows with no key pressed, told by the files of
;; git and by the clusters; a change is c on a component, the answers to its
;; questions, and yes.
;;
;; Nothing here writes to a cluster except `roundtrip-sync', which plays ArgoCD:
;; it applies what git declares.  Scalpello itself only reads clusters and
;; writes git.
;;
;; In CI the clusters are two kind clusters and kubectl is the real one
;; (roundtrip.sh).  With `roundtrip-run-fake' they are pretend clusters (fake-cluster.el),
;; and the same steps run anywhere, in a few seconds.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'json)
(require 'scalpello-app)
(require 'scalpello-tavole)

(defvar roundtrip-clusters '("kind-roundtrip-eu" "kind-roundtrip-us")
  "The kubectl contexts of the two clusters.")

(defvar roundtrip-image "registry.k8s.io/pause:3.9"
  "An image every cluster can pull, and that is ready as soon as it starts.")

(defvar roundtrip-newer-image "registry.k8s.io/pause:3.10"
  "The next version of `roundtrip-image'.")

(defvar roundtrip-patience 90 "How many seconds to wait, at most, for what must happen.")

(defvar roundtrip-kubectl-function #'roundtrip--kubectl
  "Function (CONTEXT &rest ARGUMENTS) that runs kubectl, for `roundtrip-sync'.")

(defvar roundtrip--repo nil "The git repository of this run.")
(defvar roundtrip--failures 0)

(defun roundtrip--run (program &rest arguments)
  "Run PROGRAM with ARGUMENTS; return what it prints, or signal what went wrong."
  (with-temp-buffer
    (let ((code (apply #'call-process program nil t nil arguments)))
      (unless (eql code 0)
        (error "%s %s: %s" program (string-join arguments " ") (string-trim (buffer-string))))
      (string-trim (buffer-string)))))

(defun roundtrip--kubectl (context &rest arguments)
  (apply #'roundtrip--run "kubectl" "--context" context arguments))

(defun roundtrip--git (repo &rest arguments)
  (apply #'roundtrip--run "git" "-C" (expand-file-name repo) arguments))

;;;; The repository

(defun roundtrip--file (repo cluster name)
  "The file in REPO that declares component NAME on CLUSTER."
  (expand-file-name (concat name ".json") (expand-file-name cluster repo)))

(defun roundtrip--manifest (name kind replicas)
  "The Deployment of component NAME, of KIND, with REPLICAS replicas, as JSON text."
  ;; `json-serialize' wants symbols for keys, also for those with dots and slashes
  (let ((labels `((,(intern "app.kubernetes.io/name") . ,name)
                  (,(intern "app.kubernetes.io/part-of") . "shop")
                  (,(intern "app.kubernetes.io/component") . ,kind))))
    (json-serialize
     `((apiVersion . "apps/v1")
       (kind . "Deployment")
       (metadata . ((name . ,name) (namespace . "default") (labels . ,labels)))
       (spec . ((replicas . ,replicas)
                (selector . ((matchLabels . ((,(intern "app.kubernetes.io/name") . ,name)))))
                (template . ((metadata . ((labels . ,labels)))
                             (spec . ((containers . [((name . ,name) (image . ,roundtrip-image))])))))))))))

(defun roundtrip--make-repo ()
  "A new git repository declaring shop on every cluster.  Returns its directory."
  (let ((repo (make-temp-file "roundtrip-repo-" t)))
    (roundtrip--git repo "init" "-q")
    (roundtrip--git repo "config" "user.name" "roundtrip")
    (roundtrip--git repo "config" "user.email" "roundtrip@example.invalid")
    (with-temp-file (expand-file-name "stacks.eld" repo)
      (prin1 `(:clusters ,(mapcar (lambda (c) (cons c "production")) roundtrip-clusters)
               :stacks (("shop" ("sell" "api" "checkout"))))
             (current-buffer)))
    (dolist (cluster roundtrip-clusters)
      (make-directory (expand-file-name cluster repo))
      (pcase-dolist (`(,name ,kind ,replicas) '(("api" "service" 2) ("checkout" "service" 2) ("queue" "worker" 1)))
        (with-temp-file (roundtrip--file repo cluster name)
          (insert (roundtrip--manifest name kind replicas))
          (json-pretty-print-buffer))))
    (roundtrip--git repo "add" ".")
    (roundtrip--git repo "commit" "-q" "-m" "shop, on two clusters")
    repo))

(defun roundtrip-sync (cluster)
  "Play ArgoCD: bring to CLUSTER what git declares for it."
  (funcall roundtrip-kubectl-function cluster "apply" "-f" (expand-file-name cluster roundtrip--repo)))

(defun roundtrip--commits ()
  (string-to-number (roundtrip--git roundtrip--repo "rev-list" "--count" "HEAD")))

;;;; The page: the tavola stacks

(defun roundtrip--listen-until (done)
  "Let Emacs hear its processes and its files until DONE answers non-nil.
At most `roundtrip-patience' seconds.  Nothing is asked here: a filter, a
sentinel or a file notification must bring the news."
  (let ((deadline (time-add (current-time) roundtrip-patience)))
    (while (and (not (funcall done)) (time-less-p (current-time) deadline))
      (read-event nil nil 0.05)
      (accept-process-output nil 0.05))
    (funcall done)))

(defun roundtrip--hang ()
  "Hang the tavola stacks of this repository, alone, if it is not hung."
  (unless (assoc "stacks" scalpello-tavole)
    (push (cons "stacks" (scalpello-tavole--load (expand-file-name "tavole/stacks" scalpello-tavole--scalpello)))
          scalpello-tavole)))

(defun roundtrip--open-page ()
  "Open the tavola stacks on `roundtrip--repo'; return its buffer once read.
The page does not wait for the clusters: here we do, letting Emacs hear
its processes."
  (roundtrip--hang)
  (let* ((scalpello-tavole-roots `(("stacks" ("repository" . ,roundtrip--repo))))
         (buffer (save-window-excursion (let ((inhibit-message t)) (scalpello-tavola-open "stacks")))))
    (with-current-buffer buffer
      (roundtrip--listen-until
       (lambda () (not (equal (plist-get (scalpello-app-look) :title) "Stacks: reading...")))))
    buffer))

(defun roundtrip--row (row)
  "The text of ROW on the page, the current buffer."
  (or (nth 1 (assoc row (plist-get (scalpello-app-look) :rows))) ""))

(defun roundtrip--health (cluster name)
  "The health of NAME on CLUSTER, as the page shows it.
A word, or - where it does not run."
  (nth (1+ (cl-position cluster roundtrip-clusters :test #'equal))
       (split-string (roundtrip--row (concat "shop/" name)))))

(defun roundtrip--warnings ()
  "What the page says the stack does not guarantee."
  (scalpello-app-look)                  ; painted as it now is
  (cl-loop for line in (split-string (buffer-string) "\n")
           when (string-match "\\`  \\(does not .*\\)" line)
           collect (match-string 1 line)))

(defun roundtrip--change (cluster name aspect value)
  "On the page, as a person would: c on NAME, CLUSTER, ASPECT, VALUE, and yes.
Return what the page said in the end."
  (scalpello-app-press "c" (concat "shop/" name))
  (scalpello-app-answer cluster)
  (scalpello-app-answer aspect)
  (scalpello-app-answer value)
  (when (plist-get (scalpello-app-look) :question)
    (scalpello-app-answer "yes"))
  ;; git runs as a process of its own: the word comes when it is done
  (roundtrip--listen-until (lambda () (plist-get (scalpello-app-look) :said)))
  (plist-get (scalpello-app-look) :said))

;;;; Checking

(defun roundtrip--check (what ok &optional found)
  (if ok
      (message "  ok    %s" what)
    (setq roundtrip--failures (1+ roundtrip--failures))
    (message "  FAIL  %s%s" what (if found (format "  — found: %S" found) ""))))

(defun roundtrip--wait (what look &optional found)
  "Listen until LOOK answers non-nil; fail the step WHAT if it never does.
FOUND, a function, says what was seen instead."
  (roundtrip--check what (roundtrip--listen-until look) (and found (funcall found))))

(defun roundtrip--healthy (what cluster name word)
  (roundtrip--wait what (lambda () (equal (roundtrip--health cluster name) word))
                   (lambda () (roundtrip--row (concat "shop/" name)))))

(defun roundtrip--refused (what wanted-reason change)
  "CHANGE must be refused for a reason matching WANTED-REASON, and write nothing."
  (let* ((before (roundtrip--commits))
         (reason (funcall change)))
    (roundtrip--check what
                      (and reason (string-match-p wanted-reason reason)
                           (= before (roundtrip--commits))
                           (string-empty-p (roundtrip--git roundtrip--repo "status" "--porcelain")))
                      reason)))

(defun roundtrip--declared (what cluster name aspect value)
  "Change ASPECT of NAME on CLUSTER to VALUE: one commit more, or WHAT fails."
  (let ((before (roundtrip--commits))
        (said (let ((inhibit-message t)) (roundtrip--change cluster name aspect value))))
    (roundtrip--check what
                      (and said (string-prefix-p "declared in git: " said)
                           (= (roundtrip--commits) (1+ before)))
                      said)))

(defun roundtrip--states-shown (what row)
  "RET on ROW must show its state on every cluster; RET again closes it."
  (let ((opened (let ((inhibit-message t)) (scalpello-app-press "RET" row))))
    (roundtrip--check what
                      (cl-every (lambda (cluster) (assoc (concat row "@" cluster) (plist-get opened :rows)))
                                roundtrip-clusters)
                      (mapcar #'car (plist-get opened :rows)))
    (let ((inhibit-message t)) (scalpello-app-press "RET" row))))

;;;; The loop

(defun roundtrip-run ()
  "Run the whole loop.  Returns the number of failed steps."
  (setq roundtrip--failures 0
        roundtrip--repo (roundtrip--make-repo))
  (with-current-buffer (roundtrip--open-page)
    (unwind-protect
        (pcase-let ((`(,eu ,us) roundtrip-clusters))
          (message "1. git declares, the clusters have nothing yet")
          (roundtrip--check "api on eu is to be synced" (equal (roundtrip--health eu "api") "unsynced")
                            (roundtrip--row "shop/api"))

          (message "2. sync: the clusters converge, and the page follows them")
          (mapc #'roundtrip-sync roundtrip-clusters)
          (dolist (cluster roundtrip-clusters)
            (dolist (name '("api" "checkout" "queue"))
              (roundtrip--healthy (format "%s on %s is aligned" name cluster) cluster name "aligned")))
          (roundtrip--check "the stack warns of nothing" (null (roundtrip--warnings)) (roundtrip--warnings))
          (roundtrip--check "the title" (equal (plist-get (scalpello-app-look) :title) "1 stack: every pledge holds")
                            (plist-get (scalpello-app-look) :title))
          (roundtrip--states-shown "RET shows api on every cluster" "shop/api")

          (message "3. what is forbidden is not written")
          (roundtrip--refused "one replica of a service in production" "at least 2 replicas"
                              (lambda () (roundtrip--change eu "api" "replicas" "1")))
          (roundtrip--refused "a `latest' image" "latest"
                              (lambda () (roundtrip--change eu "api" "image" "registry.k8s.io/pause:latest")))
          (roundtrip--refused "a pause with no reason" "at least 2 replicas"
                              (lambda () (roundtrip--change eu "api" "pause" "")))

          (message "4. a change: written, read back, committed; then synced")
          ;; no key is pressed: the page hears the files of what is declared change, and then the
          ;; cluster catch up
          (roundtrip--declared "three replicas of api on eu, declared" eu "api" "replicas" "3")
          (roundtrip--healthy "the page hears that git changed: api on eu is unsynced" eu "api" "unsynced")
          (roundtrip--check "us was not touched" (equal (roundtrip--health us "api") "aligned")
                            (roundtrip--row "shop/api"))
          (roundtrip-sync eu)
          (roundtrip--healthy "the page follows the cluster until it is aligned" eu "api" "aligned")

          (message "5. a newer image")
          (roundtrip--declared "a newer image of api on us, declared" us "api" "image" roundtrip-newer-image)
          (roundtrip--healthy "git is ahead of us" us "api" "unsynced")
          (roundtrip-sync us)
          (roundtrip--healthy "api on us runs the newer image, aligned" us "api" "aligned")

          (message "6. a declared pause on one cluster: the other holds")
          (roundtrip--declared "checkout paused on eu, declared" eu "checkout" "pause" "maintenance")
          (roundtrip--healthy "git says checkout on eu is to be paused" eu "checkout" "unsynced")
          (roundtrip-sync eu)
          (roundtrip--healthy "checkout on eu is still, as declared" eu "checkout" "resting")
          (roundtrip--check "no warning: us still sells" (null (roundtrip--warnings)) (roundtrip--warnings))

          (message "7. a pause on both: allowed, and the stack warns")
          (roundtrip--declared "checkout paused on us, declared" us "checkout" "pause" "maintenance")
          (roundtrip--wait "warned before the sync, from what git declares"
                           (lambda () (equal (roundtrip--warnings) '("does not undertake «sell»: paused checkout")))
                           #'roundtrip--warnings)
          (roundtrip-sync us)
          (roundtrip--healthy "checkout on us is still" us "checkout" "resting")
          (roundtrip--check "the title says it" (equal (plist-get (scalpello-app-look) :title) "1 warning, on 1 stack")
                            (plist-get (scalpello-app-look) :title))
          (roundtrip--states-shown "RET shows checkout on every cluster" "shop/checkout")

          (message "8. back to work")
          (roundtrip--declared "two replicas of checkout on eu, declared" eu "checkout" "replicas" "2")
          (roundtrip-sync eu)
          (roundtrip--healthy "checkout on eu is aligned again" eu "checkout" "aligned")
          (roundtrip--wait "the pledge holds again" (lambda () (null (roundtrip--warnings))) #'roundtrip--warnings))
      (kill-buffer)))
  (message "%s" (if (zerop roundtrip--failures) "The loop closed." (format "%d steps failed." roundtrip--failures)))
  roundtrip--failures)

(defun roundtrip-run-and-exit ()
  "Run the loop on the real clusters, and exit with its outcome."
  (kill-emacs (if (zerop (roundtrip-run)) 0 1)))

(declare-function fake-cluster-reset "fake-cluster" ())
(declare-function fake-cluster-kubectl "fake-cluster" (context &rest args))
(declare-function fake-cluster-run "fake-cluster" (program arguments directory give refuse))
(declare-function fake-cluster-json "fake-cluster" (arguments emit))

(defun roundtrip-run-fake ()
  "Run the loop on pretend clusters.  Returns the number of failed steps."
  (require 'fake-cluster)
  (fake-cluster-reset)
  (let ((scalpello-asking-run-function #'fake-cluster-run)
        (scalpello-asking-json-function #'fake-cluster-json)
        (roundtrip-kubectl-function #'fake-cluster-kubectl)
        (roundtrip-patience 10))
    (roundtrip-run)))

(provide 'roundtrip)
;;; roundtrip.el ends here
