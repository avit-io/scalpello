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
(claim decide (Π ((b Bool)) (→ (→ (So b) R) (→ (So (not b)) R) R)))
(define (decide b yes no)
  (match b
    (true (yes tt))
    (false (no tt))))

; --- qualche fatto su ≤? ---

(claim ≤?-reflexive (Π ((n Nat)) (So (≤? n n))))
(define (≤?-reflexive n)
  (match n
    (zero tt)
    ((add1 k) (≤?-reflexive k))))

; Se a non sta sotto b, allora b sta sotto a: due posizioni si possono sempre mettere in ordine.
(claim ≤?-total (Π ((a Nat) (b Nat)) (→ (So (not (≤? a b))) (So (≤? b a)))))
(define (≤?-total a b h)
  (match* (a b)
    ((zero _) (match h (())))
    (((add1 _) zero) tt)
    (((add1 m) (add1 n)) (≤?-total m n h))))

; --- posizioni ---

(record (Pos (n Nat))
  (offset Nat)
  (inside (So (≤? offset n))))

; point-min e point-max: l'inizio e la fine ci sono sempre, in ogni buffer.
(claim at-start (Π ((n Nat)) (Pos n)))
(define (at-start n) (pos 0 tt))

(claim at-end (Π ((n Nat)) (Pos n)))
(define (at-end n) (pos n (≤?-reflexive n)))

; --- gli attrezzi: una posizione, senza niente da dimostrare ---

(claim within-if (Π ((c Bool) (o Nat) (n Nat)) (→ (→ (So c) (So (≤? o n))) (So (≤? (if c o n) n)))))
(define (within-if c o n h)
  (match c
    (true (h tt))
    (false (≤?-reflexive n))))

; Un numero qualunque, portato dentro il testo: se va oltre la fine, è la fine.
(claim within (Π ((n Nat) (o Nat)) (Pos n)))
(define (within n o) (pos (if (≤? o n) o n) (within-if (≤? o n) o n (λ (d) d))))

; k caratteri prima, o dopo: all'inizio e alla fine ci si ferma.
(claim backward (Π ((n Nat) (k Nat)) (→ (Pos n) (Pos n))))
(define (backward n k p) (within n (∸ (Pos.offset p) k)))

(claim forward (Π ((n Nat) (k Nat)) (→ (Pos n) (Pos n))))
(define (forward n k p) (within n (+ (Pos.offset p) k)))

; --- regioni ---

; La regione sta fra il segno e il punto, e il primo dei due può essere l'uno o l'altro. Qui gli
; estremi sono già in ordine, e la prova lo dice.
(record (Region (n Nat))
  (from (Pos n))
  (to (Pos n))
  (order (So (≤? (Pos.offset from) (Pos.offset to)))))

(claim region-between (Π ((n Nat) (p (Pos n)) (q (Pos n))) (Region n)))
(define (region-between n p q)
  (decide (≤? (Pos.offset p) (Pos.offset q))
          (λ (o) (region p q o))
          (λ (no) (region q p (≤?-total (Pos.offset p) (Pos.offset q) no)))))

(claim width (Π ((n Nat) (r (Region n))) Nat))
(define (width n r) (∸ (Pos.offset (Region.to r)) (Pos.offset (Region.from r))))

; L'inizio e l'ampiezza ridanno la fine: la regione non perde e non inventa caratteri.
(claim recomposes (Π ((n Nat) (r (Region n)))
                    (≡ (+ (Pos.offset (Region.from r)) (width n r)) (Pos.offset (Region.to r)))))
(define (recomposes n r)
  (+-∸ (Pos.offset (Region.to r)) (Pos.offset (Region.from r))
       (≤-from (Pos.offset (Region.from r)) (Pos.offset (Region.to r)) (Region.order r))))

; Due fatti, calcolando: in un buffer di 10 caratteri, 11 portato dentro è 10, e 4 resta 4.
(claim beyond (≡ (Pos.offset (within 10 11)) 10))
(define beyond auto)
(claim inside (≡ (Pos.offset (within 10 4)) 4))
(define inside auto)
