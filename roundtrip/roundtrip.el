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
;;   - twice along the way the page of the stacks (core/stacks-view.bot) is
;;     opened, and must say the same; once it stays open while git changes
;;     and a cluster catches up, and must follow with no key pressed: told
;;     by the files, and then by the cluster
;;
;; Nothing here writes to a cluster except `roundtrip-sync', which plays ArgoCD:
;; it applies what git declares.  Scalpello itself only reads clusters and
;; writes git.
;;
;; In CI the clusters are two kind clusters and kubectl is the real one
;; (roundtrip.sh).  With `roundtrip-run-fake' they are pretend clusters (fake-cluster.el),
;; and the same steps run anywhere, in a second.

;;; Code:

(require 'cl-lib)
(require 'scalpello-stacks)

(defvar roundtrip-clusters '("kind-roundtrip-eu" "kind-roundtrip-us")
  "The kubectl contexts of the two clusters.")

(defvar roundtrip-image "registry.k8s.io/pause:3.9"
  "An image every cluster can pull, and that is ready as soon as it starts.")

(defvar roundtrip-newer-image "registry.k8s.io/pause:3.10"
  "The next version of `roundtrip-image'.")

(defvar roundtrip-patience 90 "How many times to look before giving up on a wait.")
(defvar roundtrip-rest 2 "Seconds between two looks.")

(defvar roundtrip--repo nil "The git repository of this run.")
(defvar roundtrip--failures 0)

;;;; The repository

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
    (scalpello-stacks--git repo "init" "-q")
    (scalpello-stacks--git repo "config" "user.name" "roundtrip")
    (scalpello-stacks--git repo "config" "user.email" "roundtrip@example.invalid")
    (with-temp-file (expand-file-name "stacks.eld" repo)
      (prin1 `(:clusters ,(mapcar (lambda (c) (cons c "production")) roundtrip-clusters)
               :stacks (("shop" ("sell" "api" "checkout"))))
             (current-buffer)))
    (dolist (cluster roundtrip-clusters)
      (make-directory (expand-file-name cluster repo))
      (pcase-dolist (`(,name ,kind ,replicas) '(("api" "service" 2) ("checkout" "service" 2) ("queue" "worker" 1)))
        (with-temp-file (scalpello-stacks--file repo cluster name)
          (insert (roundtrip--manifest name kind replicas))
          (json-pretty-print-buffer))))
    (scalpello-stacks--git repo "add" ".")
    (scalpello-stacks--git repo "commit" "-q" "-m" "shop, on two clusters")
    repo))

(defun roundtrip-sync (cluster)
  "Play ArgoCD: bring to CLUSTER what git declares for it."
  (funcall scalpello-stacks-kubectl-function cluster
           "apply" "-f" (expand-file-name cluster roundtrip--repo)))

;;;; Looking, waiting, checking

(defun roundtrip--health (cluster name)
  (cdr (assoc name (scalpello-stacks-health roundtrip--repo cluster))))

(defun roundtrip--warnings ()
  (cdr (assoc "shop" (scalpello-stacks-warnings roundtrip--repo))))

(defun roundtrip--commits ()
  (string-to-number (scalpello-stacks--git roundtrip--repo "rev-list" "--count" "HEAD")))

(defun roundtrip--wait (what look)
  "Call LOOK until it answers non-nil; fail the step WHAT if it never does."
  (let ((tries 0) seen)
    (while (and (not (setq seen (funcall look))) (< tries roundtrip-patience))
      (setq tries (1+ tries))
      (sleep-for roundtrip-rest))
    (roundtrip--check what seen)))

(defun roundtrip--check (what ok &optional found)
  (if ok
      (message "  ok    %s" what)
    (setq roundtrip--failures (1+ roundtrip--failures))
    (message "  FAIL  %s%s" what (if found (format "  — found: %S" found) ""))))

(defun roundtrip--refused (what wanted-reason change)
  "CHANGE must be refused for a reason matching WANTED-REASON, and write nothing."
  (let* ((before (roundtrip--commits))
         (reason (condition-case err (progn (funcall change) nil)
                   (user-error (cadr err)))))
    (roundtrip--check what
                 (and reason (string-match-p wanted-reason reason)
                      (= before (roundtrip--commits))
                      (string-empty-p (scalpello-stacks--git roundtrip--repo "status" "--porcelain")))
                 reason)))

;;;; The page

(defun roundtrip--row (row)
  "The text of ROW in the page of the stacks, the current buffer."
  (or (nth 1 (assoc row (plist-get (scalpello-app-look) :rows))) ""))

(defun roundtrip--listen-until (done)
  "Let Emacs hear its processes and its files until DONE answers non-nil, or patience ends.
Nothing is asked here: a filter, a sentinel or a file notification must bring the news."
  (let ((deadline (time-add (current-time) (* roundtrip-patience (max roundtrip-rest 1)))))
    (while (and (not (funcall done)) (time-less-p (current-time) deadline))
      (read-event nil nil 0.1)
      (accept-process-output nil 0.1))
    (funcall done)))

(defun roundtrip--open-page ()
  "Open the page of the stacks and return its buffer, once the clusters have answered.
The page does not wait for them: here we do, letting Emacs hear its processes."
  (let ((buffer (let ((inhibit-message t)) (scalpello-stacks roundtrip--repo))))
    (with-current-buffer buffer
      (roundtrip--listen-until
       (lambda () (not (equal (plist-get (scalpello-app-look) :title) "Stacks: reading...")))))
    buffer))

(defun roundtrip--page-follows (what row caption)
  "With the page open, wait until ROW reads like CAPTION: no key is pressed.
The clusters and the files tell their changes, and the page must follow.
WHAT names the step."
  (roundtrip--check what
                    (roundtrip--listen-until
                     (lambda () (string-match-p caption (roundtrip--row row))))
                    (roundtrip--row row)))

(defun roundtrip--page (what title row caption)
  "Open the page of the stacks; check its TITLE and that ROW reads like CAPTION.
RET on the row must then show its state on every cluster.  WHAT names the step."
  (save-window-excursion
    (with-current-buffer (roundtrip--open-page)
      (unwind-protect
          (let ((seen (scalpello-app-look)))
            (message "%s" (buffer-substring-no-properties (point-min) (point-max)))
            (roundtrip--check (format "%s: the title" what)
                              (equal (plist-get seen :title) title) (plist-get seen :title))
            (roundtrip--check (format "%s: %s" what row)
                              (string-match-p caption (or (nth 1 (assoc row (plist-get seen :rows))) ""))
                              (nth 1 (assoc row (plist-get seen :rows))))
            (let ((opened (let ((inhibit-message t)) (scalpello-app-press "RET" row))))
              (roundtrip--check (format "%s: RET shows %s on every cluster" what row)
                                (cl-every (lambda (cluster)
                                            (assoc (concat row "@" cluster) (plist-get opened :rows)))
                                          roundtrip-clusters)
                                (mapcar #'car (plist-get opened :rows)))))
        (kill-buffer)))))

;;;; The loop

(defun roundtrip-run ()
  "Run the whole loop.  Returns the number of failed steps."
  (setq roundtrip--failures 0
        roundtrip--repo (roundtrip--make-repo))
  (pcase-let ((`(,eu ,us) roundtrip-clusters))
    (message "1. git declares, the clusters have nothing yet")
    (roundtrip--check "api on eu is to be synced" (equal (roundtrip--health eu "api") "unsynced")
                 (roundtrip--health eu "api"))

    (message "2. sync: the clusters converge")
    (mapc #'roundtrip-sync roundtrip-clusters)
    (dolist (cluster roundtrip-clusters)
      (dolist (name '("api" "checkout" "queue"))
        (roundtrip--wait (format "%s on %s is aligned" name cluster)
                    (lambda () (equal (roundtrip--health cluster name) "aligned")))))
    (roundtrip--check "the stack warns of nothing" (null (roundtrip--warnings)) (roundtrip--warnings))
    (roundtrip--page "the page" "1 stack: every pledge holds" "shop/api" "\\`api +aligned +aligned\\'")

    (message "3. what is forbidden is not written")
    (roundtrip--refused "one replica of a service in production" "at least 2 replicas"
                   (lambda () (scalpello-stacks-change roundtrip--repo eu "api" (list roundtrip-image 1))))
    (roundtrip--refused "a `latest' image" "latest"
                   (lambda () (scalpello-stacks-change roundtrip--repo eu "api" '("registry.k8s.io/pause:latest" 2))))
    (roundtrip--refused "a pause with no reason" "at least 2 replicas"
                   (lambda () (scalpello-stacks-change roundtrip--repo eu "api" (list roundtrip-image ""))))

    (message "4. a change: written, read back, committed; then synced")
    ;; the page stays open through it all, and no key is pressed: it hears the files of what is
    ;; declared change, and then the cluster catch up
    (save-window-excursion
      (with-current-buffer (roundtrip--open-page)
        (unwind-protect
            (let ((before (roundtrip--commits)))
              (let ((inhibit-message t))
                (scalpello-stacks-change roundtrip--repo eu "api" (list roundtrip-image 3)))
              (roundtrip--check "one commit more" (= (roundtrip--commits) (1+ before)) (roundtrip--commits))
              (roundtrip--page-follows "the page hears that git changed: api on eu is unsynced"
                                       "shop/api" "\\`api +unsynced +aligned\\'")
              (roundtrip--check "git is ahead of the cluster"
                                (equal (roundtrip--health eu "api") "unsynced")
                                (roundtrip--health eu "api"))
              (roundtrip-sync eu)
              (roundtrip--page-follows "the page follows the cluster until it is aligned"
                                       "shop/api" "\\`api +aligned +aligned\\'"))
          (kill-buffer))))
    (roundtrip--wait "three replicas of api on eu, aligned"
                (lambda () (equal (roundtrip--health eu "api") "aligned")))
    (roundtrip--check "us was not touched" (equal (roundtrip--health us "api") "aligned") (roundtrip--health us "api"))

    (message "5. a newer image")
    (scalpello-stacks-change roundtrip--repo us "api" (list roundtrip-newer-image 2))
    (roundtrip-sync us)
    (roundtrip--wait "api on us runs the newer image, aligned"
                (lambda () (equal (roundtrip--health us "api") "aligned")))

    (message "6. a declared pause on one cluster: the other holds")
    (scalpello-stacks-change roundtrip--repo eu "checkout" (list roundtrip-image "maintenance"))
    (roundtrip-sync eu)
    (roundtrip--wait "checkout on eu is still, as declared"
                (lambda () (equal (roundtrip--health eu "checkout") "resting")))
    (roundtrip--check "no warning: us still sells" (null (roundtrip--warnings)) (roundtrip--warnings))

    (message "7. a pause on both: allowed, and the stack warns")
    (scalpello-stacks-change roundtrip--repo us "checkout" (list roundtrip-image "maintenance"))
    (roundtrip--check "warned before the sync, from what git declares"
                 (equal (roundtrip--warnings) '("does not undertake «sell»: paused checkout"))
                 (roundtrip--warnings))
    (roundtrip-sync us)
    (roundtrip--wait "checkout on us is still"
                (lambda () (equal (roundtrip--health us "checkout") "resting")))
    (roundtrip--page "the page" "1 warning, on 1 stack" "shop/checkout" "\\`checkout +resting +resting\\'")

    (message "8. back to work")
    (scalpello-stacks-change roundtrip--repo eu "checkout" (list roundtrip-image 2))
    (roundtrip-sync eu)
    (roundtrip--wait "checkout on eu is aligned again"
                (lambda () (equal (roundtrip--health eu "checkout") "aligned")))
    (roundtrip--check "the pledge holds again" (null (roundtrip--warnings)) (roundtrip--warnings)))
  (message "%s" (if (zerop roundtrip--failures) "The loop closed." (format "%d steps failed." roundtrip--failures)))
  roundtrip--failures)

(defun roundtrip-run-and-exit ()
  "Run the loop on the real clusters, and exit with its outcome."
  (kill-emacs (if (zerop (roundtrip-run)) 0 1)))

(defun roundtrip-run-fake ()
  "Run the loop on pretend clusters.  Returns the number of failed steps."
  (require 'fake-cluster)
  (fake-cluster-reset)
  (let ((scalpello-stacks-kubectl-function #'fake-cluster-kubectl)
        (scalpello-stacks-watch-function #'fake-cluster-watch)
        (roundtrip-rest 0)
        (roundtrip-patience 10))
    (roundtrip-run)))

(provide 'roundtrip)
;;; roundtrip.el ends here
