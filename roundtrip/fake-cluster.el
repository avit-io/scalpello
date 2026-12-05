;;; fake-cluster.el --- A pretend kubectl, to run the loop without a cluster  -*- lexical-binding: t; -*-

;;; Commentary:
;; Stands in for kubectl in `scalpello-stacks-kubectl-function'.  It knows two
;; verbs, the two the loop uses:
;;
;;   apply -f DIR   takes the manifests of DIR as the new requested state
;;   get …          answers with every Deployment, after letting each one
;;                  move one replica closer to what was requested
;;
;; So convergence takes a few reads, as on a real cluster, and the loop can
;; be run and debugged anywhere.  The real kubectl is used in CI, on kind.

;;; Code:

(require 'cl-lib)
(require 'scalpello-stacks)

(defvar fake-cluster--state (make-hash-table :test 'equal)
  "Context name → hash table from Deployment name to its object.")

(defvar fake-cluster--listeners nil
  "Alist CONTEXT → the function to tell of each change, for those who listen.")

(defun fake-cluster-reset ()
  "Forget every cluster, and whoever was listening."
  (clrhash fake-cluster--state)
  (setq fake-cluster--listeners nil))

(defun fake-cluster-watch (context emit)
  "Stand in for `scalpello-stacks-watch-function': EMIT is told what is applied to CONTEXT.
A real cluster tells every step of the way; this one tells where it will
arrive.  Return the function that stops the listening."
  (let ((entry (cons context emit)))
    (push entry fake-cluster--listeners)
    (lambda () (setq fake-cluster--listeners (delq entry fake-cluster--listeners)))))

(defun fake-cluster-hang-up (context)
  "End every listening to CONTEXT, as a cluster that stops answering would."
  (dolist (entry fake-cluster--listeners)
    (when (equal (car entry) context)
      (setq fake-cluster--listeners (delq entry fake-cluster--listeners))
      (funcall (cdr entry) (format "the watch on %s ended" context)))))

(defun fake-cluster--tell (context object)
  "Tell whoever listens to CONTEXT that OBJECT was applied, and will converge."
  (let* ((requested (scalpello-stacks--requested object))
         (ready (if (stringp (nth 1 requested)) 0 (nth 1 requested))))
    (dolist (entry fake-cluster--listeners)
      (when (equal (car entry) context)
        (funcall (cdr entry)
                 (list (scalpello-stacks--name object) requested
                       (list ready (car requested))))))))

(defun fake-cluster--deployments (context)
  (or (gethash context fake-cluster--state)
      (puthash context (make-hash-table :test 'equal) fake-cluster--state)))

(defun fake-cluster--number (object &rest path)
  (let ((n (apply #'scalpello-stacks--in object path)))
    (if (integerp n) n 0)))

(defun fake-cluster--apply (context dir)
  "Take the manifests in DIR as what CONTEXT is asked for."
  (let ((deployments (fake-cluster--deployments context)))
    (dolist (file (directory-files dir t "\\.json\\'"))
      (let* ((new (scalpello-stacks--read-file file))
             (name (scalpello-stacks--name new))
             (old (gethash name deployments))
             (changed (not (and old (equal (scalpello-stacks--requested old)
                                           (scalpello-stacks--requested new))))))
        ;; the cluster keeps what it observed, and counts the generations of the spec
        (puthash "status" (if old (gethash "status" old) (make-hash-table :test 'equal)) new)
        (puthash "generation"
                 (+ (if old (fake-cluster--number old "metadata" "generation") 0) (if changed 1 0))
                 (gethash "metadata" new))
        (puthash name new deployments)
        (when changed (fake-cluster--tell context new))))
    "applied\n"))

(defun fake-cluster--step (object)
  "Let OBJECT move one replica towards what it was asked for."
  (let* ((status (gethash "status" object))
         (wanted (fake-cluster--number object "spec" "replicas"))
         (ready (fake-cluster--number object "status" "readyReplicas")))
    (puthash "readyReplicas" (cond ((< ready wanted) (1+ ready))
                                   ((> ready wanted) (1- ready))
                                   (t ready))
             status)
    (puthash "updatedReplicas" wanted status)
    (puthash "observedGeneration" (fake-cluster--number object "metadata" "generation") status)))

(defun fake-cluster--get (context)
  "Every Deployment of CONTEXT as kubectl would print it, one step later."
  (let (items)
    (maphash (lambda (_name object)
               (fake-cluster--step object)
               (push object items))
             (fake-cluster--deployments context))
    (json-serialize (let ((list (make-hash-table :test 'equal)))
                      (puthash "items" (vconcat (nreverse items)) list)
                      list)
                    :null-object :null :false-object :false)))

(defun fake-cluster-kubectl (context &rest args)
  "A kubectl that only knows `apply -f DIR' and `get'."
  (pcase args
    (`("apply" "-f" ,dir) (fake-cluster--apply context dir))
    (`("get" . ,_) (fake-cluster--get context))
    (_ (error "The fake kubectl does not know: %S" args))))

(provide 'fake-cluster)
;;; fake-cluster.el ends here
