#lang bottega
(require bottega/lib/text "../sdk/datum.rkt" "app.rkt")
; The fake world: running an application without Emacs and without a network.
;
; (session app world messages) starts the application, sends it the messages one after the
; other as if someone were pressing the keys, and has a hand-written world answer every
; request. It returns what would be seen in the end: the screen, and below, after a », every
; word said in the echo area. So a whole session becomes a fact the kernel checks.

; The world: to a request it answers a datum, or nothing.
(claim World Type)
(define World (→ Request (Maybe Datum)))

; A run: the model at this point, and what has been said so far (the last thing first).
(record (Run M)
  (model M)
  (said (List String)))

; What follows from a request: the run, and the new requests the answer gave rise to.
(record (Turn M)
  (run (Run M))
  (fresh (List Request)))

(claim with-answer (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Run M) String (Maybe Datum) (Turn M))))
(define (with-answer a c label r)
  (match r
    (nothing (turn c nil))
    ((just d)
     (turn (run (Step.model (app-answer a (Run.model c) label d)) (Run.said c))
           (Step.requests (app-answer a (Run.model c) label d))))))

(claim one-turn (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (Run M) Request (Turn M))))
(define (one-turn a world c r)
  (match r
    ((say s) (turn (run (Run.model c) (:: s (Run.said c))) nil))
    ((call label _ _) (with-answer a c label (world r)))
    ((ask label _ _) (with-answer a c label (world r)))))

; It exhausts the requests, and those born of them. The first argument is the fuel: a total
; language does not run forever, and an application that calls itself endlessly stops there.
(claim drain (∀ ((M Type) (Msg Type)) (→ Nat (App M Msg) World (Run M) (List Request) (Run M))))
(define (drain fuel a world c rs)
  (match* (fuel rs)
    ((zero _) c)
    (((add1 _) nil) c)
    (((add1 k) (:: r rest))
     (drain k a world (Turn.run (one-turn a world c r)) (++ rest (Turn.fresh (one-turn a world c r)))))))

(claim after-step (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (List String) (Step M) (Run M))))
(define (after-step a world said p)
  (drain 50 a world (run (Step.model p) said) (Step.requests p)))

(claim carry-on (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (Run M) (List Msg) (Run M))))
(define (carry-on a world c msgs)
  (match msgs
    (nil c)
    ((:: msg rest)
     (carry-on a world
               (after-step a world (Run.said c) (app-pressed a (Run.model c) msg))
               rest))))

(claim lined-up (→ (List String) String))        ; from the first thing said to the last
(define (lined-up said)
  (match said
    (nil "")
    ((:: s rest) (concat (lined-up rest) (concat "\n» " s)))))

(claim account (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Run M) String)))
(define (account a c)
  (concat (page-text (app-page a (Run.model c))) (lined-up (Run.said c))))

(claim session (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (List Msg) String)))
(define (session a world msgs)
  (account a (carry-on a world (after-step a world nil (app-start a)) msgs)))
