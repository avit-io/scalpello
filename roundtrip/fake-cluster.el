;;; fake-cluster.el --- A pretend kubectl, to run the loop without a cluster  -*- lexical-binding: t; -*-

;;; Commentary:
;; Stands in for kubectl where Emacs runs programs for the tavole
;; (`scalpello-asking-run-function', and `scalpello-asking-json-function'
;; for a program that stays and tells).  It knows the three things the
;; loop asks of a cluster:
;;
;;   apply -f DIR        takes the manifests of DIR as the new requested state
;;   get …               answers with every Deployment, as kubectl -o json prints them
;;   get … --watch …     tells each Deployment that is applied, as kubectl's watch does
;;
;; A real cluster takes a while and tells every step of the way; this one
;; is at once where it was asked to be, and tells that.  Any other program
;; runs for real: git, above all.  The real kubectl is used in CI, on kind.

;;; Code:

(require 'cl-lib)
(require 'json)
(require 'scalpello-asking)

(defvar fake-cluster--state (make-hash-table :test 'equal)
  "Context name → hash table from Deployment name to its object.")

(defvar fake-cluster--listeners nil
  "Alist CONTEXT → the function to tell of each change, for those who listen.")

(defvar fake-cluster-gets 0 "How many times a cluster was read with get, watches aside.")

(defun fake-cluster-reset ()
  "Forget every cluster, and whoever was listening."
  (clrhash fake-cluster--state)
  (setq fake-cluster--listeners nil
        fake-cluster-gets 0))

(defun fake-cluster--json (text)
  (json-parse-string text :object-type 'hash-table :array-type 'array
                     :null-object :null :false-object :false))

(defun fake-cluster--in (object &rest path)
  "Go down into OBJECT along PATH: keys and slots; nil if a step is missing."
  (dolist (step path object)
    (setq object (cond ((and (hash-table-p object) (stringp step)) (gethash step object))
                       ((and (vectorp object) (integerp step) (< step (length object))) (aref object step))
                       (t nil)))))

(defun fake-cluster--number (object &rest path)
  (let ((n (apply #'fake-cluster--in object path)))
    (if (integerp n) n 0)))

(defun fake-cluster--deployments (context)
  (or (gethash context fake-cluster--state)
      (puthash context (make-hash-table :test 'equal) fake-cluster--state)))

(defun fake-cluster--settle (object generation)
  "OBJECT as it is once there: every replica it asks for ready, at GENERATION."
  (let ((status (make-hash-table :test 'equal))
        (wanted (fake-cluster--number object "spec" "replicas")))
    (puthash "readyReplicas" wanted status)
    (puthash "updatedReplicas" wanted status)
    (puthash "observedGeneration" generation status)
    (puthash "generation" generation (gethash "metadata" object))
    (puthash "status" status object)
    object))

;;;; Listening

(defun fake-cluster--event (object)
  "OBJECT, applied, as kubectl's watch tells it, in the shape of parse-json."
  (scalpello-asking--json
   (let ((event (make-hash-table :test 'equal)))
     (puthash "type" "MODIFIED" event)
     (puthash "object" object event)
     event)))

(defun fake-cluster--tell (context object)
  "Tell whoever listens to CONTEXT that OBJECT was applied."
  (dolist (entry fake-cluster--listeners)
    (when (equal (car entry) context)
      (funcall (cdr entry) (fake-cluster--event object)))))

(defun fake-cluster-hang-up (context)
  "End every listening to CONTEXT, as a cluster that stops answering would."
  (dolist (entry fake-cluster--listeners)
    (when (equal (car entry) context)
      (setq fake-cluster--listeners (delq entry fake-cluster--listeners))
      (funcall (cdr entry) (cons "end" "")))))

(defun fake-cluster-json (arguments emit)
  "Stand in for `scalpello-asking-json-function': a kubectl watch listens here."
  (pcase arguments
    (`("kubectl" "--context" ,context "get" . ,_)
     (let ((entry (cons context emit)))
       (push entry fake-cluster--listeners)
       (lambda () (setq fake-cluster--listeners (delq entry fake-cluster--listeners)))))
    (_ (scalpello-asking--json-values arguments emit))))

;;;; kubectl

(defun fake-cluster--apply (context dir)
  "Take the manifests in DIR as what CONTEXT is asked for."
  (let ((deployments (fake-cluster--deployments context)))
    (dolist (file (directory-files dir t "\\.json\\'"))
      (let* ((new (fake-cluster--json (with-temp-buffer (insert-file-contents file) (buffer-string))))
             (name (fake-cluster--in new "metadata" "name"))
             (old (gethash name deployments))
             (changed (not (and old (equal (json-serialize (gethash "spec" old))
                                           (json-serialize (gethash "spec" new)))
                                (equal (fake-cluster--in old "metadata" "annotations")
                                       (fake-cluster--in new "metadata" "annotations")))))
             (generation (+ (if old (fake-cluster--number old "metadata" "generation") 0)
                            (if changed 1 0))))
        (puthash name (fake-cluster--settle new generation) deployments)
        (when changed (fake-cluster--tell context new))))
    "applied\n"))

(defun fake-cluster--get (context)
  "Every Deployment of CONTEXT as kubectl -o json prints them."
  (setq fake-cluster-gets (1+ fake-cluster-gets))
  (let (items)
    (maphash (lambda (_name object) (push object items)) (fake-cluster--deployments context))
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

(defvar fake-cluster-refusing nil
  "Context → why it does not answer: a cluster that cannot be read.")

(defun fake-cluster-run (program arguments directory give refuse)
  "Stand in for `scalpello-asking-run-function'.
kubectl is pretended; any other program runs."
  (pcase (cons program arguments)
    (`("kubectl" "--context" ,context . ,args)
     (let ((why (cdr (assoc context fake-cluster-refusing))))
       (if why
           (funcall give (list 1 (concat why "\n")))
         (funcall give (list 0 (apply #'fake-cluster-kubectl context args))))))
    (_ (scalpello-asking--run program arguments directory give refuse))))

(provide 'fake-cluster)
;;; fake-cluster.el ends here
