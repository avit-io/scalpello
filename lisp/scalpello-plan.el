;;; scalpello-plan.el --- Following a plan in Emacs  -*- lexical-binding: t; -*-

;;; Commentary:
;; A plan (mestica/plan.rkt) is data: (ret A), (fail WHY), (ask R),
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
;; The laws in mestica/plan.rkt are about the plan and every answer
;; the world may give.  That a service does what its name says is not
;; among them: it is trusted, or checked while running.

;;; Code:

(defun scalpello-plan-datum (x)
  "X, an Emacs Lisp value, as a Datum of bottega (sdk/datum.rkt)."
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
Datum) and one to refuse it with a reason."
  (pcase plan
    (`(ret ,a) (funcall give a))
    (`(fail ,why) (funcall refuse why))
    (`(ask ,r) (funcall ask r give refuse))
    (`(bind ,first ,next)
     (scalpello-plan-follow first ask
                            (lambda (a) (scalpello-plan-follow (funcall next a) ask give refuse))
                            refuse))
    (`(recover ,first ,instead)
     (scalpello-plan-follow first ask give
                            (lambda (why)
                              (scalpello-plan-follow (funcall instead why) ask give refuse))))
    (_ (error "This is not a plan: %S" plan))))

(defun scalpello-plan-call (services r give refuse)
  "Ask the service of the request R, among SERVICES; GIVE its answer or REFUSE.
SERVICES is an alist from service name to a function of three arguments:
the arguments as Lisp values, the function to call with the answer when
it is ready, and the function to call instead with the reason.  A
service that signals an error before answering refuses with its message."
  (pcase r
    (`(call ,service ,arguments)
     (let ((function (alist-get service services nil nil #'equal)))
       (if (not function)
           (funcall refuse (format "nobody answers the service «%s»" service))
         ;; a service that signals an error refuses with it, as Emacs worded it; but only
         ;; if it had not answered yet: an error after that belongs to whoever went on
         (let ((answered nil))
           (condition-case err
               (funcall function (mapcar #'scalpello-plan-lisp arguments)
                        (lambda (data)
                          (setq answered t)
                          (funcall give (scalpello-plan-datum data)))
                        (lambda (why)
                          (setq answered t)
                          (funcall refuse why)))
             (error (if answered
                        (signal (car err) (cdr err))
                      (funcall refuse (error-message-string err)))))))))
    (_ (funcall refuse (format "here nobody can answer %S" r)))))

(defun scalpello-plan-now (plan services)
  "Follow PLAN with SERVICES that all answer at once, and return its value.
If it stops, signal a `user-error' with the reason."
  (let (outcome)
    (scalpello-plan-follow plan
                           (lambda (r give refuse) (scalpello-plan-call services r give refuse))
                           (lambda (a) (setq outcome (cons 'given a)))
                           (lambda (why) (setq outcome (cons 'refused why))))
    (pcase outcome
      (`(given . ,a) a)
      (`(refused . ,why) (user-error "%s" why))
      (_ (error "The plan is still waiting for an answer")))))

(provide 'scalpello-plan)
;;; scalpello-plan.el ends here
