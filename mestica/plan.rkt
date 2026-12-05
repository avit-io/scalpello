#lang bottega
(require bottega/lib/text "../sdk/datum.rkt" "../sdk/request.rkt")
; The plan: what to ask of the world, in which order, and what to do with each answer.
;
; Emacs runs requests one at a time and calls back; it has no word for «this, then that, unless
; it fails». This is that word, the one of the old disegno: a plan is data, built from a few
; constructors, and running it never happens here. The shell in Emacs runs it (scalpello-plan), the
; fake world runs it in a session (affresco/session.rkt), and here it is followed against a list
; of answers, to say what it does with them.
;
; What is proved about a plan is how it is made: which requests it makes, in which order, and when
; it stops, for every answer the world may give. Never that the world gives it. (Principles:
; «What is proved, and what is not».)

; §plan
(data Cmd : (→ Type (Type 1))
  (ret     : (→ A (Cmd A)))                                   ; done: this is the result
  (fail    : (→ String (Cmd A)))                              ; stopped: why
  (ask     : (→ Request (Cmd Datum)))                         ; a request; its answer is a datum
  (bind    : (∀ ((A Type)) (→ (Cmd A) (→ A (Cmd B)) (Cmd B))))  ; then, with the answer, what follows
  (recover : (→ (Cmd A) (→ String (Cmd A)) (Cmd A)))          ; if it stops, what to do instead
  (at-once : (→ (List (Cmd A)) (Cmd (List A)))))              ; all at once: their values, in order
; §

; The answer, as something else: chooses no step.
(claim as (∀ ((A Type) (B Type)) (→ (→ A B) (Cmd A) (Cmd B))))
(define (as f c) (bind c (λ (a) (ret (f a)))))

; One, then the other, whatever the first answered.
(claim then (∀ ((A Type) (B Type)) (→ (Cmd A) (Cmd B) (Cmd B))))
(define (then a b) (bind a (λ (_) b)))

; The answer, read as words: if it is not a text, the plan stops there.
(claim worded (→ (Cmd Datum) (Cmd String)))
(define (worded c)
  (bind c (λ (d) (match d
                   ((text s) (ret s))
                   (_ (fail "an answer in words was expected"))))))

; The answer, read into a value: if it does not have the shape, the plan stops, saying what was
; expected. The readers of sdk/request.rkt are written once; here they meet the plan.
(claim read-as (∀ ((A Type)) (→ (→ Datum (Maybe A)) String (Cmd Datum) (Cmd A))))
(define (read-as reader what c)
  (bind c (λ (d) (match (reader d)
                   (nothing (fail (concat "the answer is not " what)))
                   ((just a) (ret a))))))

; Every plan of a list, one after the other: their values, in order.
(claim each (∀ ((A Type)) (→ (List (Cmd A)) (Cmd (List A)))))
(define (each cs)
  (match cs
    (nil (ret nil))
    ((:: c rest) (bind c (λ (a) (as (λ (more) (:: a more)) (each rest)))))))

; §guard
; The answer is looked at before going on: if the check says no, the plan stops there, with why.
(claim guard (∀ ((A Type) (B Type)) (→ (Cmd A) (→ A Bool) String (→ A (Cmd B)) (Cmd B))))
(define (guard c ok? why k) (bind c (λ (a) (if (ok? a) (k a) (fail why)))))
; §

; --- following a plan against the answers of the world ---

(data Ending : (→ Type Type)
  (done    : (→ A (Ending A)))
  (stopped : (→ String (Ending A)))
  (pending : (Ending A)))                    ; the answers ran out before the plan did

; What a plan did with some answers: how it ended, what it asked, in order, and what was left.
(record (Trace A)
  (outcome (Ending A))
  (asked (List Request))
  (left (List Reply)))

(claim asked-first (∀ ((A Type)) (→ Request (Trace A) (Trace A))))
(define (asked-first r t) (trace (Trace.outcome t) (:: r (Trace.asked t)) (Trace.left t)))

; It is followed as Emacs runs it: with what to do when a part is done, and when it stops. The fuel
; bounds how many steps are taken; a plan that needs more is pending.
(claim follow (∀ ((A Type) (R Type))
                (→ Nat (Cmd A) (List Reply)
                   (→ A (List Reply) (Trace R))
                   (→ String (List Reply) (Trace R))
                   (Trace R))))
(define (follow fuel c answers ok ko)
  (match fuel
    (zero (trace pending nil answers))
    ((add1 f)
     (match c
       ((ret a) (ok a answers))
       ((fail why) (ko why answers))
       ((ask r) (match answers
                  (nil (trace pending (list r) nil))
                  ((:: (gives d) rest) (asked-first r (ok d rest)))
                  ((:: (refuses why) rest) (asked-first r (ko why rest)))))
       ((bind c1 k) (follow f c1 answers (λ (a more) (follow f (k a) more ok ko)) ko))
       ((recover c1 h) (follow f c1 answers ok (λ (why more) (follow f (h why) more ok ko))))
       ; at once, in Emacs; here, one after the other: what is asked is the same, and the laws
       ; speak of what is asked, not of when it is answered
       ((at-once cs) (follow f (each cs) answers ok ko))))))

; §run
(claim finished (∀ ((A Type)) (→ A (List Reply) (Trace A))))
(define (finished a more) (trace (done a) nil more))

(claim halted (∀ ((A Type)) (→ String (List Reply) (Trace A))))
(define (halted why more) (trace (stopped why) nil more))

; A plan, with these answers: what it does.
(claim run (∀ ((A Type)) (→ (Cmd A) (List Reply) (Trace A))))
(define (run c answers) (follow 1000 c answers finished halted))
; §

; --- laws ---

; §laws
; A guard that says no stops the plan with its reason, and nothing is asked after the answer it
; looked at. For every request, every check, every answer the check refuses, every reason, and
; whatever would have followed.
(claim after-the-answer (∀ ((B Type)) (→ Request (→ Datum (Cmd B)) String Datum (List Reply) Bool Type)))
(define (after-the-answer r k why d rest b)
  (≡ (asked-first r (follow 999 (if b (k d) (fail why)) rest finished halted))
     (trace (stopped why) (list r) rest)))

(claim a-refusal-stops
  (∀ ((B Type))
    (Π ((r Request) (ok? (→ Datum Bool)) (why String) (k (→ Datum (Cmd B)))
        (d Datum) (rest (List Reply)))
      (→ (≡ (ok? d) false)
         (≡ (run (guard (ask r) ok? why k) (:: (gives d) rest))
            (trace (stopped why) (list r) rest))))))
(define (a-refusal-stops r ok? why k d rest no)
  (transport (sym no) (after-the-answer r k why d rest) refl))

; And when Emacs itself refuses, the guard has nothing to look at: the plan stops with Emacs's
; reason, and nothing more is asked.
(claim a-failure-stops
  (∀ ((B Type))
    (Π ((r Request) (ok? (→ Datum Bool)) (why String) (k (→ Datum (Cmd B)))
        (because String) (rest (List Reply)))
      (≡ (run (guard (ask r) ok? why k) (:: (refuses because) rest))
         (trace (stopped because) (list r) rest)))))
(define (a-failure-stops r ok? why k because rest) refl)

; --- facts ---

(claim a-request (Cmd Datum))
(define a-request (ask (call "files/read" (list (text "notes")))))

; With no answer, a plan waits on its first request.
(claim waits (≡ (Trace.outcome (run a-request nil)) pending))
(define waits auto)

; A failure recovered: the recovery answers instead.
(claim recovered
  (≡ (Trace.outcome (run (recover (the (Cmd Datum) (fail "no")) (λ (why) (ret (text why)))) nil))
     (done (text "no"))))
(define recovered auto)
; §
