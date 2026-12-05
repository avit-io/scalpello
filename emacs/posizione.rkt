#lang bottega
; Il pavimento dell'SDK: le posizioni di un buffer, e le regioni.
;
; Emacs mette le posizioni fra i caratteri e le conta da 1. Qui si contano da 0, come scarti
; dall'inizio: (Pos n) è uno scarto in un buffer di n caratteri, con dentro la prova che non va oltre
; la fine. Il guscio, in Emacs Lisp, aggiunge (point-min) quando la usa.
;
; Chi scrive comandi quasi non vede questo modulo: usa i luoghi con un nome di comando.rkt. Qui
; stanno le prove, fatte una volta, e gli attrezzi che danno una posizione senza chiederne altre.

; --- decidere: un booleano, e la prova di quello che dice ---

; (decidi b sì no): se b è vero chiama sì con la prova (So b), altrimenti no con la prova di
; (So (not b)). È il modo di passare da un controllo che risponde sì o no a una prova da tenere.
(claim decidi (Π ((b Bool)) (→ (→ (So b) R) (→ (So (not b)) R) R)))
(define (decidi b sì no)
  (match b
    (true (sì tt))
    (false (no tt))))

; --- qualche fatto su ≤? ---

(claim ≤?-riflessivo (Π ((n Nat)) (So (≤? n n))))
(define (≤?-riflessivo n)
  (match n
    (zero tt)
    ((add1 k) (≤?-riflessivo k))))

; Se a non sta sotto b, allora b sta sotto a: due posizioni si possono sempre mettere in ordine.
(claim ≤?-totale (Π ((a Nat) (b Nat)) (→ (So (not (≤? a b))) (So (≤? b a)))))
(define (≤?-totale a b h)
  (match* (a b)
    ((zero _) (match h (())))
    (((add1 _) zero) tt)
    (((add1 m) (add1 n)) (≤?-totale m n h))))

; --- posizioni ---

(record (Pos (n Nat))
  (scarto Nat)
  (dentro (So (≤? scarto n))))

; point-min e point-max: l'inizio e la fine ci sono sempre, in ogni buffer.
(claim inizio (Π ((n Nat)) (Pos n)))
(define (inizio n) (pos 0 tt))

(claim fine (Π ((n Nat)) (Pos n)))
(define (fine n) (pos n (≤?-riflessivo n)))

; --- gli attrezzi: una posizione, senza niente da dimostrare ---

(claim entro-se (Π ((c Bool) (o Nat) (n Nat)) (→ (→ (So c) (So (≤? o n))) (So (≤? (if c o n) n)))))
(define (entro-se c o n h)
  (match c
    (true (h tt))
    (false (≤?-riflessivo n))))

; Un numero qualunque, portato dentro il testo: se va oltre la fine, è la fine.
(claim entro (Π ((n Nat) (o Nat)) (Pos n)))
(define (entro n o) (pos (if (≤? o n) o n) (entro-se (≤? o n) o n (λ (d) d))))

; k caratteri prima, o dopo: all'inizio e alla fine ci si ferma.
(claim indietro (Π ((n Nat) (k Nat)) (→ (Pos n) (Pos n))))
(define (indietro n k p) (entro n (∸ (Pos.scarto p) k)))

(claim avanti (Π ((n Nat) (k Nat)) (→ (Pos n) (Pos n))))
(define (avanti n k p) (entro n (+ (Pos.scarto p) k)))

; --- regioni ---

; La regione sta fra il segno e il punto, e il primo dei due può essere l'uno o l'altro. Qui gli
; estremi sono già in ordine, e la prova lo dice.
(record (Regione (n Nat))
  (da (Pos n))
  (a (Pos n))
  (ordine (So (≤? (Pos.scarto da) (Pos.scarto a)))))

(claim regione-fra (Π ((n Nat) (p (Pos n)) (q (Pos n))) (Regione n)))
(define (regione-fra n p q)
  (decidi (≤? (Pos.scarto p) (Pos.scarto q))
          (λ (o) (regione p q o))
          (λ (no) (regione q p (≤?-totale (Pos.scarto p) (Pos.scarto q) no)))))

(claim ampiezza (Π ((n Nat) (r (Regione n))) Nat))
(define (ampiezza n r) (∸ (Pos.scarto (Regione.a r)) (Pos.scarto (Regione.da r))))

; L'inizio e l'ampiezza ridanno la fine: la regione non perde e non inventa caratteri.
(claim ricompone (Π ((n Nat) (r (Regione n)))
                    (≡ (+ (Pos.scarto (Regione.da r)) (ampiezza n r)) (Pos.scarto (Regione.a r)))))
(define (ricompone n r)
  (+-∸ (Pos.scarto (Regione.a r)) (Pos.scarto (Regione.da r))
       (≤-from (Pos.scarto (Regione.da r)) (Pos.scarto (Regione.a r)) (Regione.ordine r))))

; Due fatti, calcolando: in un buffer di 10 caratteri, 11 portato dentro è 10, e 4 resta 4.
(claim oltre (≡ (Pos.scarto (entro 10 11)) 10))
(define oltre auto)
(claim dentro (≡ (Pos.scarto (entro 10 4)) 4))
(define dentro auto)
