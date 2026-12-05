#lang bottega
(require bottega/lib/text "app.rkt")
; Il mondo finto: far girare un'applicazione senza Emacs e senza rete.
;
; (sessione app mondo messaggi) avvia l'applicazione, le manda i messaggi uno dopo l'altro come se
; qualcuno premesse i tasti, e a ogni richiesta fa rispondere un mondo scritto a mano. Restituisce
; ciò che alla fine si vedrebbe: lo schermo, e sotto, dopo un », ogni parola detta nella riga dei
; messaggi. Così una sessione intera diventa un fatto che il kernel controlla.

; Il mondo: a una richiesta risponde un dato, o niente.
(claim Mondo Type)
(define Mondo (→ Richiesta (Maybe Dato)))

; Una corsa: il modello a questo punto, e ciò che è stato detto finora (l'ultima cosa in testa).
(record (Corsa M)
  (modello M)
  (detti (List String)))

; Che cosa segue da una richiesta: la corsa, e le richieste nuove che la risposta ha fatto nascere.
(record (Giro M)
  (corsa (Corsa M))
  (nuove (List Richiesta)))

(claim con-risposta (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Corsa M) String (Maybe Dato) (Giro M))))
(define (con-risposta a c etichetta r)
  (match r
    (nothing (giro c nil))
    ((just d)
     (giro (corsa (Passo.modello (app-risposta a (Corsa.modello c) etichetta d)) (Corsa.detti c))
           (Passo.richieste (app-risposta a (Corsa.modello c) etichetta d))))))

(claim un-giro (∀ ((M Type) (Msg Type)) (→ (App M Msg) Mondo (Corsa M) Richiesta (Giro M))))
(define (un-giro a mondo c r)
  (match r
    ((di s) (giro (corsa (Corsa.modello c) (:: s (Corsa.detti c))) nil))
    ((chiama etichetta _ _) (con-risposta a c etichetta (mondo r)))
    ((domanda etichetta _ _) (con-risposta a c etichetta (mondo r)))))

; Esaurisce le richieste, e quelle che ne nascono. Il primo argomento è il carburante: un
; linguaggio totale non gira per sempre, e un'applicazione che si richiama senza fine si ferma lì.
(claim smaltisci (∀ ((M Type) (Msg Type)) (→ Nat (App M Msg) Mondo (Corsa M) (List Richiesta) (Corsa M))))
(define (smaltisci carburante a mondo c rs)
  (match* (carburante rs)
    ((zero _) c)
    (((add1 _) nil) c)
    (((add1 k) (:: r resto))
     (smaltisci k a mondo (Giro.corsa (un-giro a mondo c r)) (++ resto (Giro.nuove (un-giro a mondo c r)))))))

(claim dopo-il-passo (∀ ((M Type) (Msg Type)) (→ (App M Msg) Mondo (List String) (Passo M) (Corsa M))))
(define (dopo-il-passo a mondo detti p)
  (smaltisci 50 a mondo (corsa (Passo.modello p) detti) (Passo.richieste p)))

(claim prosegui (∀ ((M Type) (Msg Type)) (→ (App M Msg) Mondo (Corsa M) (List Msg) (Corsa M))))
(define (prosegui a mondo c msgs)
  (match msgs
    (nil c)
    ((:: msg resto)
     (prosegui a mondo
               (dopo-il-passo a mondo (Corsa.detti c) (app-premuto a (Corsa.modello c) msg))
               resto))))

(claim in-fila (→ (List String) String))        ; dal primo detto all'ultimo
(define (in-fila detti)
  (match detti
    (nil "")
    ((:: s resto) (concat (in-fila resto) (concat "\n» " s)))))

(claim racconto (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Corsa M) String)))
(define (racconto a c)
  (concat (testo-dello-schermo (app-schermo a (Corsa.modello c))) (in-fila (Corsa.detti c))))

(claim sessione (∀ ((M Type) (Msg Type)) (→ (App M Msg) Mondo (List Msg) String)))
(define (sessione a mondo msgs)
  (racconto a (prosegui a mondo (dopo-il-passo a mondo nil (app-avvio a)) msgs)))
