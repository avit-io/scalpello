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
(data Datum
  (none)
  (text String)
  (number Nat)
  (cell Datum Datum))

; --- ciò che si chiede al mondo ---

; Ogni richiesta che aspetta una risposta porta un'etichetta: la risposta torna con quella.
(data Request
  (call String String (List String))     ; etichetta, servizio, argomenti: un servizio del guscio
  (ask String String (List String))    ; etichetta, che cosa si chiede, le scelte: il minibuffer
  (say String))                             ; una parola nella riga dei messaggi

; --- ciò che si mostra ---

; Un tasto, come lo scrive Emacs ("RET", "s", "g"), il suo nome per chi guarda, e il messaggio che
; manda. Il messaggio è un dato: un tasto mostrato ha sempre chi lo ascolta.
(record (Action Msg)
  (key String)
  (name String)
  (sends Msg))

; Una riga ha una chiave, che la riconosce da uno schermo al successivo (il guscio la usa per
; rimettere il punto dov'era), il suo testo, e i tasti che valgono quando il punto è lì.
(record (Row Msg)
  (id String)
  (caption String)
  (actions (List (Action Msg))))

(record (Screen Msg)
  (title String)
  (rows (List (Row Msg)))
  (anywhere (List (Action Msg))))            ; i tasti che valgono su ogni riga

; --- l'applicazione ---

; Un passo: il modello nuovo, e che cosa chiedere al mondo.
(record (Step M)
  (model M)
  (requests (List Request)))

(record (App M Msg)
  (start (Step M))
  (update (→ M Msg (Step M)))
  (render (→ M (Screen Msg)))
  (from-world (→ String Datum Msg)))          ; una risposta, con la sua etichetta, diventa un messaggio

; --- ciò che il guscio chiama ---

(claim app-start (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Step M))))
(define (app-start a) (App.start a))

(claim app-pressed (∀ ((M Type) (Msg Type)) (→ (App M Msg) M Msg (Step M))))
(define (app-pressed a m msg) ((App.update a) m msg))

(claim app-answer (∀ ((M Type) (Msg Type)) (→ (App M Msg) M String Datum (Step M))))
(define (app-answer a m label d) ((App.update a) m ((App.from-world a) label d)))

(claim app-screen (∀ ((M Type) (Msg Type)) (→ (App M Msg) M (Screen Msg))))
(define (app-screen a m) ((App.render a) m))

; Lo schermo come testo: il titolo, poi una riga per riga.
(claim captions (∀ ((Msg Type)) (→ (List (Row Msg)) String)))
(define (captions rs)
  (match rs
    (nil "")
    ((:: r rest) (concat "\n" (concat (Row.caption r) (captions rest))))))

(claim screen-text (∀ ((Msg Type)) (→ (Screen Msg) String)))
(define (screen-text s) (concat (Screen.title s) (captions (Screen.rows s))))
