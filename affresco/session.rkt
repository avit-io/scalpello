#lang bottega
(require bottega/lib/text "../sdk/datum.rkt" "../sdk/request.rkt" "../mestica/plan.rkt" "app.rkt")
; The fake world: running an application without Emacs and without a network.
;
; (session app world messages) starts the application, sends it the messages one after the
; other as if someone were pressing the keys, and has a hand-written world answer every request
; of its plans. It returns what would be seen in the end: the screen, and below, after a », every
; word said in the echo area. So a whole session becomes a fact the kernel checks.

; The world: to a request it replies, a datum or a refusal; or it says nothing yet.
(claim World Type)
(define World (→ Request (Maybe Reply)))

; A world that never refuses, written as answers or silence.
(claim given (→ (Maybe Datum) (Maybe Reply)))
(define (given m)
  (match m
    (nothing nothing)
    ((just d) (just (gives d)))))

; A moment: the model at this point, and what has been said so far (the last thing first).
(record (Moment M)
  (model M)
  (said (List String)))

; A plan, with the world answering every request: the message it ends with, or nothing if the world
; did not answer and the plan is still waiting. A failure is a message too (see asking, in app.rkt).
(claim against (∀ ((A Type) (R Type))
                 (→ Nat (Cmd A) World (→ A (Maybe R)) (→ String (Maybe R)) (Maybe R))))
(define (against fuel c world ok ko)
  (match fuel
    (zero nothing)
    ((add1 f)
     (match c
       ((ret a) (ok a))
       ((fail why) (ko why))
       ((ask r) (match (world r)
                  (nothing nothing)
                  ((just (gives d)) (ok d))
                  ((just (refuses why)) (ko why))))
       ((bind c1 k) (against f c1 world (λ (a) (against f (k a) world ok ko)) ko))
       ((recover c1 h) (against f c1 world ok (λ (why) (against f (h why) world ok ko))))
       ((at-once cs) (against f (each cs) world ok ko))))))

(claim outcome-of (∀ ((Msg Type)) (→ (Cmd Msg) World (Maybe Msg))))
(define (outcome-of c world)
  (against 200 c world (λ (m) (just m)) (λ (_) nothing)))

(record (Turn M Msg)
  (moment (Moment M))
  (fresh (List (Order Msg))))

(claim with-message (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Moment M) (Maybe Msg) (Turn M Msg))))
(define (with-message a c m)
  (match m
    (nothing (turn c nil))
    ((just msg)
     (turn (moment (Step.model (app-pressed a (Moment.model c) msg)) (Moment.said c))
           (Step.orders (app-pressed a (Moment.model c) msg))))))

(claim one-turn (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (Moment M) (Order Msg) (Turn M Msg))))
(define (one-turn a world c o)
  (match o
    ((say s) (turn (moment (Moment.model c) (:: s (Moment.said c))) nil))
    ((perform p) (with-message a c (outcome-of p world)))))

; The orders are carried out one after the other, and those a message gives rise to wait their
; turn after the others. The first argument is the fuel: a total language does not run forever.
(claim drain (∀ ((M Type) (Msg Type)) (→ Nat (App M Msg) World (Moment M) (List (Order Msg)) (Moment M))))
(define (drain fuel a world c os)
  (match* (fuel os)
    ((zero _) c)
    (((add1 _) nil) c)
    (((add1 k) (:: o rest))
     (drain k a world (Turn.moment (one-turn a world c o)) (++ rest (Turn.fresh (one-turn a world c o)))))))

(claim after-step (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (List String) (Step M Msg) (Moment M))))
(define (after-step a world said p)
  (drain 50 a world (moment (Step.model p) said) (Step.orders p)))

(claim carry-on (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (Moment M) (List Msg) (Moment M))))
(define (carry-on a world c msgs)
  (match msgs
    (nil c)
    ((:: msg rest)
     (carry-on a world
               (after-step a world (Moment.said c) (app-pressed a (Moment.model c) msg))
               rest))))

(claim lined-up (→ (List String) String))        ; from the first thing said to the last
(define (lined-up said)
  (match said
    (nil "")
    ((:: s rest) (concat (lined-up rest) (concat "\n» " s)))))

(claim account (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Moment M) String)))
(define (account a c)
  (concat (page-text (app-page a (Moment.model c))) (lined-up (Moment.said c))))

(claim session (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (List Msg) String)))
(define (session a world msgs)
  (account a (carry-on a world (after-step a world nil (app-start a)) msgs)))
