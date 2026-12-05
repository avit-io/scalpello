;;; giro.el --- The whole loop: declare in git, sync, observe, change  -*- lexical-binding: t; -*-

;;; Commentary:
;; One run of everything, end to end, on clusters that exist.
;;
;; A git repository declares a work, "shop", on two production clusters:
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
;;     that it no longer promises to sell
;;
;; Nothing here writes to a cluster except `giro-sync', which plays ArgoCD:
;; it applies what git declares.  Scalpello itself only reads clusters and
;; writes git.
;;
;; In CI the clusters are two kind clusters and kubectl is the real one
;; (giro.sh).  With `giro-run-fake' they are pretend clusters (fake-cluster.el),
;; and the same steps run anywhere, in a second.

;;; Code:

(require 'cl-lib)
(require 'scalpello-opere)

(defvar giro-clusters '("kind-giro-eu" "kind-giro-us")
  "The kubectl contexts of the two clusters.")

(defvar giro-image "registry.k8s.io/pause:3.9"
  "An image every cluster can pull, and that is ready as soon as it starts.")

(defvar giro-newer-image "registry.k8s.io/pause:3.10"
  "The next version of `giro-image'.")

(defvar giro-patience 90 "How many times to look before giving up on a wait.")
(defvar giro-rest 2 "Seconds between two looks.")

(defvar giro--repo nil "The git repository of this run.")
(defvar giro--failures 0)

;;;; The repository

(defun giro--manifest (name kind replicas)
  "The Deployment of component NAME, of KIND, with REPLICAS copies, as JSON text."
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
                             (spec . ((containers . [((name . ,name) (image . ,giro-image))])))))))))))

(defun giro--make-repo ()
  "A new git repository declaring shop on every cluster.  Returns its directory."
  (let ((repo (make-temp-file "giro-repo-" t)))
    (scalpello-opere--git repo "init" "-q")
    (scalpello-opere--git repo "config" "user.name" "giro")
    (scalpello-opere--git repo "config" "user.email" "giro@example.invalid")
    (with-temp-file (expand-file-name "opere.eld" repo)
      (prin1 `(:cluster ,(mapcar (lambda (c) (cons c "production")) giro-clusters)
               :opere (("shop" ("sell" "api" "checkout"))))
             (current-buffer)))
    (dolist (cluster giro-clusters)
      (make-directory (expand-file-name cluster repo))
      (pcase-dolist (`(,name ,kind ,replicas) '(("api" "service" 2) ("checkout" "service" 2) ("queue" "worker" 1)))
        (with-temp-file (scalpello-opere--file repo cluster name)
          (insert (giro--manifest name kind replicas))
          (json-pretty-print-buffer))))
    (scalpello-opere--git repo "add" ".")
    (scalpello-opere--git repo "commit" "-q" "-m" "shop, on two clusters")
    repo))

(defun giro-sync (cluster)
  "Play ArgoCD: bring to CLUSTER what git declares for it."
  (funcall scalpello-opere-kubectl-funzione cluster
           "apply" "-f" (expand-file-name cluster giro--repo)))

;;;; Looking, waiting, checking

(defun giro--health (cluster name)
  (cdr (assoc name (scalpello-opere-salute giro--repo cluster))))

(defun giro--warnings ()
  (cdr (assoc "shop" (scalpello-opere-avvisi giro--repo))))

(defun giro--commits ()
  (string-to-number (scalpello-opere--git giro--repo "rev-list" "--count" "HEAD")))

(defun giro--wait (what look)
  "Call LOOK until it answers non-nil; fail the step WHAT if it never does."
  (let ((tries 0) seen)
    (while (and (not (setq seen (funcall look))) (< tries giro-patience))
      (setq tries (1+ tries))
      (sleep-for giro-rest))
    (giro--check what seen)))

(defun giro--check (what ok &optional found)
  (if ok
      (message "  ok    %s" what)
    (setq giro--failures (1+ giro--failures))
    (message "  FAIL  %s%s" what (if found (format "  — found: %S" found) ""))))

(defun giro--refused (what wanted-reason change)
  "CHANGE must be refused for a reason matching WANTED-REASON, and write nothing."
  (let* ((before (giro--commits))
         (reason (condition-case err (progn (funcall change) nil)
                   (user-error (cadr err)))))
    (giro--check what
                 (and reason (string-match-p wanted-reason reason)
                      (= before (giro--commits))
                      (string-empty-p (scalpello-opere--git giro--repo "status" "--porcelain")))
                 reason)))

;;;; The loop

(defun giro-run ()
  "Run the whole loop.  Returns the number of failed steps."
  (setq giro--failures 0
        giro--repo (giro--make-repo))
  (pcase-let ((`(,eu ,us) giro-clusters))
    (message "1. git declares, the clusters have nothing yet")
    (giro--check "api on eu is to be synced" (equal (giro--health eu "api") "unsynced")
                 (giro--health eu "api"))

    (message "2. sync: the clusters converge")
    (mapc #'giro-sync giro-clusters)
    (dolist (cluster giro-clusters)
      (dolist (name '("api" "checkout" "queue"))
        (giro--wait (format "%s on %s is aligned" name cluster)
                    (lambda () (equal (giro--health cluster name) "aligned")))))
    (giro--check "the stack warns of nothing" (null (giro--warnings)) (giro--warnings))

    (message "3. what is forbidden is not written")
    (giro--refused "one replica of a service in production" "at least 2 replicas"
                   (lambda () (scalpello-opere-cambia giro--repo eu "api" (list giro-image 1))))
    (giro--refused "a `latest' image" "latest"
                   (lambda () (scalpello-opere-cambia giro--repo eu "api" '("registry.k8s.io/pause:latest" 2))))
    (giro--refused "a pause with no reason" "at least 2 replicas"
                   (lambda () (scalpello-opere-cambia giro--repo eu "api" (list giro-image ""))))

    (message "4. a change: written, read back, committed; then synced")
    (let ((before (giro--commits)))
      (scalpello-opere-cambia giro--repo eu "api" (list giro-image 3))
      (giro--check "one commit more" (= (giro--commits) (1+ before)) (giro--commits)))
    (giro--check "git is ahead of the cluster" (equal (giro--health eu "api") "unsynced")
                 (giro--health eu "api"))
    (giro-sync eu)
    (giro--wait "three replicas of api on eu, aligned"
                (lambda () (equal (giro--health eu "api") "aligned")))
    (giro--check "us was not touched" (equal (giro--health us "api") "aligned") (giro--health us "api"))

    (message "5. a newer image")
    (scalpello-opere-cambia giro--repo us "api" (list giro-newer-image 2))
    (giro-sync us)
    (giro--wait "api on us runs the newer image, aligned"
                (lambda () (equal (giro--health us "api") "aligned")))

    (message "6. a declared pause on one cluster: the other holds")
    (scalpello-opere-cambia giro--repo eu "checkout" (list giro-image "maintenance"))
    (giro-sync eu)
    (giro--wait "checkout on eu is still, as declared"
                (lambda () (equal (giro--health eu "checkout") "resting")))
    (giro--check "no warning: us still sells" (null (giro--warnings)) (giro--warnings))

    (message "7. a pause on both: allowed, and the stack warns")
    (scalpello-opere-cambia giro--repo us "checkout" (list giro-image "maintenance"))
    (giro--check "warned before the sync, from what git declares"
                 (equal (giro--warnings) '("does not undertake «sell»: paused checkout"))
                 (giro--warnings))
    (giro-sync us)
    (giro--wait "checkout on us is still"
                (lambda () (equal (giro--health us "checkout") "resting")))

    (message "8. back to work")
    (scalpello-opere-cambia giro--repo eu "checkout" (list giro-image 2))
    (giro-sync eu)
    (giro--wait "checkout on eu is aligned again"
                (lambda () (equal (giro--health eu "checkout") "aligned")))
    (giro--check "the pledge holds again" (null (giro--warnings)) (giro--warnings)))
  (message "%s" (if (zerop giro--failures) "The loop closed." (format "%d steps failed." giro--failures)))
  giro--failures)

(defun giro-run-and-exit ()
  "Run the loop on the real clusters, and exit with its outcome."
  (kill-emacs (if (zerop (giro-run)) 0 1)))

(defun giro-run-fake ()
  "Run the loop on pretend clusters.  Returns the number of failed steps."
  (require 'fake-cluster)
  (fake-cluster-reset)
  (let ((scalpello-opere-kubectl-funzione #'fake-cluster-kubectl)
        (giro-rest 0)
        (giro-patience 10))
    (giro-run)))

(provide 'giro)
;;; giro.el ends here
