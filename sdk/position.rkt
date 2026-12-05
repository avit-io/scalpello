#lang bottega
; The floor of the SDK: the positions of a buffer, and the regions.
;
; Emacs puts positions between characters and counts them from 1. Here they are counted from 0,
; as offsets from the start: (Pos n) is an offset in a buffer of n characters, holding the proof
; that it does not go past the end. The shell, in Emacs Lisp, adds (point-min) when it uses it.
;
; Whoever writes commands hardly sees this module: they use the named places of command.rkt. Here
; are the proofs, done once, and the tools that give a position without asking for more.

; --- deciding: a boolean, and the proof of what it says ---

; (decide b yes no): if b is true it calls yes with the proof (So b), otherwise no with the proof
; of (So (not b)). It is the way from a check that answers yes or no to a proof one can keep.
(claim decide (Π ((b Bool)) (→ (→ (So b) R) (→ (So (not b)) R) R)))
(define (decide b yes no)
  (match b
    (true (yes tt))
    (false (no tt))))

; --- a few facts about ≤? ---

(claim ≤?-reflexive (Π ((n Nat)) (So (≤? n n))))
(define (≤?-reflexive n)
  (match n
    (zero tt)
    ((add1 k) (≤?-reflexive k))))

; If a is not below b, then b is below a: two positions can always be put in order.
(claim ≤?-total (Π ((a Nat) (b Nat)) (→ (So (not (≤? a b))) (So (≤? b a)))))
(define (≤?-total a b h)
  (match* (a b)
    ((zero _) (match h (())))
    (((add1 _) zero) tt)
    (((add1 m) (add1 n)) (≤?-total m n h))))

; --- positions ---

(record (Pos (n Nat))
  (offset Nat)
  (inside (So (≤? offset n))))

; point-min and point-max: the start and the end are always there, in every buffer.
(claim at-start (Π ((n Nat)) (Pos n)))
(define (at-start n) (pos 0 tt))

(claim at-end (Π ((n Nat)) (Pos n)))
(define (at-end n) (pos n (≤?-reflexive n)))

; --- the tools: a position, with nothing to prove ---

(claim within-if (Π ((c Bool) (o Nat) (n Nat)) (→ (→ (So c) (So (≤? o n))) (So (≤? (if c o n) n)))))
(define (within-if c o n h)
  (match c
    (true (h tt))
    (false (≤?-reflexive n))))

; Any number, brought within the text: if it goes past the end, it is the end.
(claim within (Π ((n Nat) (o Nat)) (Pos n)))
(define (within n o) (pos (if (≤? o n) o n) (within-if (≤? o n) o n (λ (d) d))))

; k characters before, or after: at the start and at the end it stops.
(claim backward (Π ((n Nat) (k Nat)) (→ (Pos n) (Pos n))))
(define (backward n k p) (within n (∸ (Pos.offset p) k)))

(claim forward (Π ((n Nat) (k Nat)) (→ (Pos n) (Pos n))))
(define (forward n k p) (within n (+ (Pos.offset p) k)))

; --- regions ---

; The region lies between mark and point, and either of the two may come first. Here the ends
; are already in order, and the proof says so.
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

; Start and width give back the end: the region neither loses nor invents characters.
(claim recomposes (Π ((n Nat) (r (Region n)))
                    (≡ (+ (Pos.offset (Region.from r)) (width n r)) (Pos.offset (Region.to r)))))
(define (recomposes n r)
  (+-∸ (Pos.offset (Region.to r)) (Pos.offset (Region.from r))
       (≤-from (Pos.offset (Region.from r)) (Pos.offset (Region.to r)) (Region.order r))))

; Two facts, by computing: in a buffer of 10 characters, 11 brought within is 10, and 4 stays 4.
(claim beyond (≡ (Pos.offset (within 10 11)) 10))
(define beyond auto)
(claim inside (≡ (Pos.offset (within 10 4)) 4))
(define inside auto)
