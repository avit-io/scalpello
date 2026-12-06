;;; scalpello-plan.el --- Following a plan in Emacs  -*- lexical-binding: t; -*-

;;; Commentary:
;; A plan (mestica/plan.bot) is data: (ret A), (fail WHY), (ask R),
;; (bind PLAN K), (recover PLAN H), where K and H are functions.  This
;; file follows one, as the semantics in bottega says, in
;; continuation-passing style: GIVE is what to do with the value a part
;; ends with, REFUSE what to do when it stops.  A request may be
;; answered at once or much later; either way it calls one of the two,
;; and the plan goes on from there.  What the next step is was decided
;; in bottega; here it is only carried out.
;;
;; What is asked is asked of Emacs: a service (a function of the shell,
;; which answers when it is ready) or a question in the minibuffer.
;; Who asks is given from outside, so the same plan can be followed for
;; a page (scalpello-app.el) or from a plain command (the change of a
;; stack, scalpello-stacks.el).
;;
;; The laws in mestica/plan.bot are about the plan and every answer
;; the world may give.  That a service does what its name says is not
;; among them: it is trusted, or checked while running.

;;; Code:

(require 'cl-lib)
(require 'scalpello-asking)

(defun scalpello-plan-datum (x)
  "X, an Emacs Lisp value, as a Datum of bottega (sdk/datum.bot)."
  (cond ((null x) '(none))
        ((stringp x) (list 'text x))
        ((natnump x) (list 'number x))
        ((consp x) (list 'cell (scalpello-plan-datum (car x)) (scalpello-plan-datum (cdr x))))
        (t (list 'text (format "%s" x)))))

(defun scalpello-plan-lisp (d)
  "D, a Datum of bottega, as the Emacs Lisp value it stands for."
  (pcase d
    (`(none) nil)
    (`(text ,s) s)
    (`(number ,n) n)
    (`(cell ,a ,b) (cons (scalpello-plan-lisp a) (scalpello-plan-lisp b)))
    (_ (error "This is not a datum: %S" d))))

(defun scalpello-plan-follow (plan ask give refuse)
  "Follow PLAN; then GIVE its value, or REFUSE with why it stopped.
ASK is called with each request, a function to give its answer (a
Datum) and one to refuse it with a reason; and with each application
the plan opens, (open APP), to give what it finishes with.

It is the semantics of mestica/plan.bot, with what follows each part
kept as a list of frames instead of nested functions: (bind . K) and
\(recover . H).  A request answered at once does not deepen the Lisp
stack, so a plan may ask as many things as it needs; one answered later
picks up the frames where they were."
  (scalpello-plan--drive plan nil ask give refuse))

(defun scalpello-plan--drive (plan frames ask give refuse)
  "Go on with PLAN, then FRAMES, until it ends or waits for an answer."
  (let ((going t))
    (while going
      (pcase plan
        (`(ret ,a)
         ;; to the next bind; a recover has nothing to do with a value
         (while (and frames (eq (caar frames) 'recover)) (pop frames))
         (if frames
             (setq plan (funcall (cdr (pop frames)) a))
           (setq going nil)
           (funcall give a)))
        (`(fail ,why)
         (while (and frames (eq (caar frames) 'bind)) (pop frames))
         (if frames
             (setq plan (funcall (cdr (pop frames)) why))
           (setq going nil)
           (funcall refuse why)))
        (`(bind ,first ,next) (push (cons 'bind next) frames) (setq plan first))
        (`(recover ,first ,instead) (push (cons 'recover instead) frames) (setq plan first))
        (`(at-once ,cs)
         ;; every part started at once, each with frames of its own; when the last has its
         ;; value, the values go on in order; the first that stops stops them all
         (if (null cs)
             (setq plan '(ret nil))
           (let* ((results (make-vector (length cs) nil))
                  (left (length cs))
                  (over nil) (starting t) (outcome nil) (saved frames)
                  (finish (lambda (o)
                            (setq over t)
                            (if starting (setq outcome o)
                              (scalpello-plan--drive o saved ask give refuse)))))
             (cl-loop for c in cs for i from 0
                      do (let ((i i))
                           (scalpello-plan--drive
                            c nil ask
                            (lambda (a)
                              (unless over
                                (aset results i a)
                                (when (zerop (cl-decf left))
                                  (funcall finish (list 'ret (append results nil))))))
                            (lambda (why) (unless over (funcall finish (list 'fail why)))))))
             (setq starting nil)
             (if outcome (setq plan outcome) (setq going nil)))))
        ((or `(ask ,r) (and `(open ,_) r))
         ;; a request, or an application to open (affresco/app.bot): ASK carries out both; the
         ;; answer to a request is a datum, what an application finishes with is its value.
         ;; Answered while ASK is still running: go on in this loop; answered later: start
         ;; a loop of its own, from the same frames
         (let ((asking t) (outcome nil) (saved frames))
           (funcall ask r
                    (lambda (a) (if asking (setq outcome (list 'ret a))
                                  (scalpello-plan--drive (list 'ret a) saved ask give refuse)))
                    (lambda (why) (if asking (setq outcome (list 'fail why))
                                    (scalpello-plan--drive (list 'fail why) saved ask give refuse))))
           (setq asking nil)
           (if outcome (setq plan outcome) (setq going nil))))
        (_ (error "This is not a plan: %S" plan))))))

(defun scalpello-plan--guarded (thunk give refuse)
  "Call THUNK with a GIVE and a REFUSE that remember they were called.
An error signalled before either refuses with its message; after, it
belongs to whoever went on, and is signalled again."
  (let ((answered nil))
    (condition-case err
        (funcall thunk
                 (lambda (data) (setq answered t) (funcall give (scalpello-plan-datum data)))
                 (lambda (why) (setq answered t) (funcall refuse why)))
      (error (if answered
                 (signal (car err) (cdr err))
               (funcall refuse (error-message-string err)))))))

(defun scalpello-plan-call (services r give refuse &optional roots)
  "Carry out the request R; GIVE its answer as a Datum, or REFUSE.
The requests of the SDK (files inside ROOTS, processes, letters) are
carried out by scalpello-asking.el.  A request (call SERVICE ARGUMENTS)
goes to SERVICES, an alist from service name to a function of three
arguments: the arguments as Lisp values, the function to call with the
answer when it is ready, and the function to call instead with the
reason.  A service that signals an error before answering refuses with
its message."
  (pcase r
    (`(call ,service ,arguments)
     (let ((function (alist-get service services nil nil #'equal)))
       (if (not function)
           (funcall refuse (format "nobody answers the service «%s»" service))
         (scalpello-plan--guarded
          (lambda (g f) (funcall function (mapcar #'scalpello-plan-lisp arguments) g f))
          give refuse))))
    (_ (scalpello-plan--guarded
        (lambda (g f)
          (unless (scalpello-asking roots r g f)
            (funcall f (format "here nobody can answer %S" r))))
        give refuse))))

(defun scalpello-plan-now (plan services &optional roots)
  "Follow PLAN with SERVICES and ROOTS that all answer at once; return its value.
If it stops, signal a `user-error' with the reason."
  (let (outcome)
    (scalpello-plan-follow plan
                           (lambda (r give refuse) (scalpello-plan-call services r give refuse roots))
                           (lambda (a) (setq outcome (cons 'given a)))
                           (lambda (why) (setq outcome (cons 'refused why))))
    (pcase outcome
      (`(given . ,a) a)
      (`(refused . ,why) (user-error "%s" why))
      (_ (error "The plan is still waiting for an answer")))))

(provide 'scalpello-plan)
;;; scalpello-plan.el ends here
