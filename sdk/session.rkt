#lang bottega
(require bottega/lib/text "app.rkt")
; Il mondo finto: far girare un'applicazione senza Emacs e senza rete.
;
; (sessione app mondo messaggi) avvia l'applicazione, le manda i messaggi uno dopo l'altro come se
; qualcuno premesse i tasti, e a ogni richiesta fa rispondere un mondo scritto a mano. Restituisce
; ciò che alla fine si vedrebbe: lo schermo, e sotto, dopo un », ogni parola detta nella riga dei
; messaggi. Così una sessione intera diventa un fatto che il kernel controlla.

; Il mondo: a una richiesta risponde un dato, o niente.
(claim World Type)
(define World (→ Request (Maybe Datum)))

; Una corsa: il modello a questo punto, e ciò che è stato detto finora (l'ultima cosa in testa).
(record (Run M)
  (model M)
  (said (List String)))

; Che cosa segue da una richiesta: la corsa, e le richieste nuove che la risposta ha fatto nascere.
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

; Esaurisce le richieste, e quelle che ne nascono. Il primo argomento è il carburante: un
; linguaggio totale non gira per sempre, e un'applicazione che si richiama senza fine si ferma lì.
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

(claim prosegui (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (Run M) (List Msg) (Run M))))
(define (prosegui a world c msgs)
  (match msgs
    (nil c)
    ((:: msg rest)
     (prosegui a world
               (after-step a world (Run.said c) (app-pressed a (Run.model c) msg))
               rest))))

(claim lined-up (→ (List String) String))        ; dal primo detto all'ultimo
(define (lined-up said)
  (match said
    (nil "")
    ((:: s rest) (concat (lined-up rest) (concat "\n» " s)))))

(claim account (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Run M) String)))
(define (account a c)
  (concat (screen-text (app-screen a (Run.model c))) (lined-up (Run.said c))))

(claim session (∀ ((M Type) (Msg Type)) (→ (App M Msg) World (List Msg) String)))
(define (session a world msgs)
  (account a (prosegui a world (after-step a world nil (app-start a)) msgs)))
