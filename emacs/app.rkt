#lang bottega
(require bottega/lib/text)
; Il piano delle applicazioni: la forma di un programma che ha un buffer suo.
;
; È l'architettura di Elm. Un'applicazione ha un modello (ciò che sa), dei messaggi (ciò che può
; accadere), e tre funzioni: da dove si comincia, come un messaggio cambia il modello, come il
; modello si mostra. Non tocca il mondo: quando le serve qualcosa restituisce delle richieste, che
; sono dati, e il guscio in Emacs le esegue e le riporta la risposta come un altro messaggio.
;
; Tutto ciò che passa fra il cuore e il guscio è un dato che si può leggere, stampare e rifare:
; le richieste, lo schermo, le risposte. Non c'è un'altra strada per uscire.
;
; Che cosa resta a Emacs, e qui non si rifà: muoversi e cercare nel buffer, chiudere la finestra,
; scegliere fra più risposte (il minibuffer), la riga dei messaggi, la rete e i segreti.

; --- ciò che il mondo risponde ---

; Un'espressione simbolica, come quelle di Lisp: niente, un testo, un numero, o una coppia. Una
; lista è una catena di coppie che finisce in niente. Il guscio traduce così ciò che riceve.
(data Dato
  (nulla)
  (stringa String)
  (numero Nat)
  (coppia Dato Dato))

; --- ciò che si chiede al mondo ---

; Ogni richiesta che aspetta una risposta porta un'etichetta: la risposta torna con quella.
(data Richiesta
  (chiama String String (List String))     ; etichetta, servizio, argomenti: un servizio del guscio
  (domanda String String (List String))    ; etichetta, che cosa si chiede, le scelte: il minibuffer
  (di String))                             ; una parola nella riga dei messaggi

; --- ciò che si mostra ---

; Un tasto, come lo scrive Emacs ("RET", "s", "g"), il suo nome per chi guarda, e il messaggio che
; manda. Il messaggio è un dato: un tasto mostrato ha sempre chi lo ascolta.
(record (Azione Msg)
  (tasto String)
  (nome String)
  (manda Msg))

; Una riga ha una chiave, che la riconosce da uno schermo al successivo (il guscio la usa per
; rimettere il punto dov'era), il suo testo, e i tasti che valgono quando il punto è lì.
(record (Riga Msg)
  (chiave String)
  (scritta String)
  (azioni (List (Azione Msg))))

(record (Schermo Msg)
  (titolo String)
  (righe (List (Riga Msg)))
  (ovunque (List (Azione Msg))))            ; i tasti che valgono su ogni riga

; --- l'applicazione ---

; Un passo: il modello nuovo, e che cosa chiedere al mondo.
(record (Passo M)
  (modello M)
  (richieste (List Richiesta)))

(record (App M Msg)
  (avvio (Passo M))
  (aggiorna (→ M Msg (Passo M)))
  (mostra (→ M (Schermo Msg)))
  (dal-mondo (→ String Dato Msg)))          ; una risposta, con la sua etichetta, diventa un messaggio

; --- ciò che il guscio chiama ---

(claim app-avvio (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Passo M))))
(define (app-avvio a) (App.avvio a))

(claim app-premuto (∀ ((M Type) (Msg Type)) (→ (App M Msg) M Msg (Passo M))))
(define (app-premuto a m msg) ((App.aggiorna a) m msg))

(claim app-risposta (∀ ((M Type) (Msg Type)) (→ (App M Msg) M String Dato (Passo M))))
(define (app-risposta a m etichetta d) ((App.aggiorna a) m ((App.dal-mondo a) etichetta d)))

(claim app-schermo (∀ ((M Type) (Msg Type)) (→ (App M Msg) M (Schermo Msg))))
(define (app-schermo a m) ((App.mostra a) m))

; Lo schermo come testo: il titolo, poi una riga per riga.
(claim scritte (∀ ((Msg Type)) (→ (List (Riga Msg)) String)))
(define (scritte rs)
  (match rs
    (nil "")
    ((:: r resto) (concat "\n" (concat (Riga.scritta r) (scritte resto))))))

(claim testo-dello-schermo (∀ ((Msg Type)) (→ (Schermo Msg) String)))
(define (testo-dello-schermo s) (concat (Schermo.titolo s) (scritte (Schermo.righe s))))
