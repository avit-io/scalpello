#lang bottega
(require bottega/lib/text "posizione.rkt" "buffer.rkt")
; Le azioni sul buffer, i piani, i comandi.
;
; Il cuore non tocca Emacs: restituisce che cosa fare, e il guscio in Emacs Lisp lo fa. Un'azione
; porta un buffer da una taglia a un'altra, e il suo tipo lo dice: (Azione n m) parte da n caratteri
; e lascia m. Inserire una stringa aggiunge la sua lunghezza, cancellare una regione toglie la sua
; ampiezza, spostare il punto non cambia niente. Così una posizione usata da un'azione è sempre una
; posizione del buffer com'è in quel momento, non com'era all'inizio.

(data Azione : (→ Nat Nat Type)
  (vai-a     : (∀ ((n Nat)) (→ (Pos n) (Azione n n))))
  (segna     : (∀ ((n Nat)) (→ (Pos n) (Azione n n))))
  (inserisci : (∀ ((n Nat)) (Π ((s String)) (Azione n (+ n (string-length s))))))
  (cancella  : (∀ ((n Nat)) (Π ((r (Regione n))) (Azione n (∸ n (ampiezza n r)))))))

; Un piano: azioni in fila, ognuna comincia dove finisce la precedente.
(data Piano : (→ Nat Nat Type)
  (fatto : (∀ ((n Nat)) (Piano n n)))
  (poi   : (∀ ((a Nat) (b Nat) (c Nat)) (→ (Azione a b) (Piano b c) (Piano a c)))))

; Il tipo dice quanto sarà lungo il buffer alla fine: da 10 caratteri, dopo "ciao\n" in testa, 15.
; Con (Piano 10 14) il kernel rifiuterebbe il piano.
(claim ciao-in-testa (Piano 10 15))
(define ciao-in-testa (poi (vai-a (inizio 10)) (poi (inserisci "ciao\n") fatto)))

; Che cosa produce un comando: un piano sul buffer corrente, un file da aprire, una parola.
(data Esito : (→ Nat Type)
  (modifica : (∀ ((n Nat) (m Nat)) (→ (Piano n m) (Esito n))))
  (apri     : (∀ ((n Nat)) (→ String (Esito n))))
  (di       : (∀ ((n Nat)) (→ String (Esito n)))))

; Un comando guarda il buffer e decide. Il suo esito parte dalla taglia di quel buffer.
(claim Comando Type)
(define Comando (Π ((b Buffer)) (Esito (Buffer.taglia b))))

; --- verso Emacs: azioni grezze, senza indici ---

; Il guscio non sa niente di taglie: riceve una lista di azioni semplici, e le esegue in ordine.
; Gli scarti sono da (point-min).
(data Grezza
  (vai Nat)
  (segno-a Nat)
  (scrivi String)
  (togli Nat Nat)
  (apri-file String)
  (messaggio String))

(claim grezza (∀ ((n Nat) (m Nat)) (→ (Azione n m) Grezza)))
(define (grezza a)
  (match a
    ((vai-a p) (vai (Pos.scarto p)))
    ((segna p) (segno-a (Pos.scarto p)))
    ((inserisci s) (scrivi s))
    ((cancella r) (togli (Pos.scarto (Regione.da r)) (Pos.scarto (Regione.a r))))))

(claim appiattisci (∀ ((n Nat) (m Nat)) (→ (Piano n m) (List Grezza))))
(define (appiattisci p)
  (match p
    (fatto nil)
    ((poi a resto) (:: (grezza a) (appiattisci resto)))))

(claim esito-grezzo (∀ ((n Nat)) (→ (Esito n) (List Grezza))))
(define (esito-grezzo e)
  (match e
    ((modifica p) (appiattisci p))
    ((apri f) (:: (apri-file f) nil))
    ((di s) (:: (messaggio s) nil))))

; Un piano di n azioni dà n azioni grezze: il guscio non ne perde e non ne inventa.
(claim quante (∀ ((n Nat) (m Nat)) (→ (Piano n m) Nat)))
(define (quante p)
  (match p
    (fatto 0)
    ((poi _ resto) (add1 (quante resto)))))

(claim conserva (∀ ((n Nat) (m Nat)) (Π ((p (Piano n m))) (≡ (length (appiattisci p)) (quante p)))))
(define (conserva p)
  (match p
    (fatto refl)
    ((poi _ resto) (cong add1 (conserva resto)))))

; --- due comandi, per cominciare ---

; Scrive una riga in testa al buffer.
(claim intesta (→ String Comando))
(define (intesta riga b)
  (modifica (poi (vai-a (inizio (Buffer.taglia b)))
                 (poi (inserisci (concat riga "\n")) fatto))))

; Cancella la regione, se c'è; altrimenti lo dice.
(claim cancella-regione Comando)
(define (cancella-regione b)
  (match (regione-di b)
    (nothing (di "Nessuna regione: manca il segno"))
    ((just r) (modifica (poi (cancella r) fatto)))))

; Dal buffer osservato all'elenco di azioni grezze: ciò che il guscio chiama.
(claim esegui (→ Comando Buffer (List Grezza)))
(define (esegui c b) (esito-grezzo (c b)))
