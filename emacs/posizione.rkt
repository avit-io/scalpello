#lang bottega
; Le posizioni di un buffer, e le regioni.
;
; Emacs mette le posizioni fra i caratteri e le conta da 1: un buffer di n caratteri ne ha n+1, da 1
; (prima del primo carattere) a n+1 (dopo l'ultimo). Qui si contano da 0, come scarti dall'inizio:
; (Pos n) è uno scarto che non va oltre la fine, e la prova sta dentro la posizione. Il guscio, in
; Emacs Lisp, aggiunge (point-min) quando la usa.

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

; Al confine: da Emacs arriva un numero, e diventa una posizione solo se lo è.
(claim posizione? (Π ((n Nat) (o Nat)) (Maybe (Pos n))))
(define (posizione? n o)
  (decidi (≤? o n)
          (λ (d) (just (pos o d)))
          (λ (_) nothing)))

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

; Un fatto, calcolando: in un buffer di 10 caratteri, 11 non è una posizione.
(claim oltre (≡ (posizione? 10 11) nothing))
(define oltre auto)
