#lang bottega
(require "../sdk/datum.rkt")
; The boundary: from the data of the world to the values of a model.
;
; (A mestica, in the workshop, is a colour already worked and kept ready in its pot: not what the
; earth gives, but what was made of it. Here is what Emacs does not have, composed from what it
; has; sdk/ is what it has.)
;
; What a service answers is a Datum, and a Datum can be anything. An application reads it here,
; once: a reader takes a Datum and gives back a value of the model, or nothing if the Datum does
; not have the shape. Inside, a value is always what its type says.
;
; Whoever writes an application writes the reader of one item, by matching on its shape; the
; readers for "a text", "a number", "maybe one" and "a list of them" are here.

(claim text-from (→ Datum (Maybe String)))
(define (text-from d)
  (match d
    ((text s) (just s))
    (_ nothing)))

(claim number-from (→ Datum (Maybe Nat)))
(define (number-from d)
  (match d
    ((number n) (just n))
    (_ nothing)))

; Something that may be missing: none reads as "it is not there", which is not a failure.
(claim present (→ (Maybe A) (Maybe (Maybe A))))
(define (present x)
  (match x
    (nothing nothing)
    ((just a) (just (just a)))))

(claim optional (→ (→ Datum (Maybe A)) Datum (Maybe (Maybe A))))
(define (optional item d)
  (match d
    (none (just nothing))
    (_ (present (item d)))))

(claim together (→ (Maybe A) (Maybe (List A)) (Maybe (List A))))
(define (together x xs)
  (match* (x xs)
    (((just a) (just rest)) (just (:: a rest)))
    ((_ _) nothing)))

; A list from the world: every item must have the shape, or the list as a whole has not.
(claim all-of (→ (→ Datum (Maybe A)) Datum (Maybe (List A))))
(define (all-of item d)
  (match d
    (none (just nil))
    ((cell x rest) (together (item x) (all-of item rest)))
    (_ nothing)))

; --- facts ---

(claim two-texts
  (≡ (all-of text-from (cell (text "a") (cell (text "b") none)))
     (just (:: "a" (:: "b" nil)))))
(define two-texts auto)

; One item of the wrong shape, and there is no list: not a shorter one.
(claim one-wrong (≡ (all-of text-from (cell (text "a") (cell (number 2) none))) nothing))
(define one-wrong auto)

(claim missing-is-not-wrong (≡ (optional number-from none) (just nothing)))
(define missing-is-not-wrong auto)

(claim wrong-is-not-missing (≡ (optional number-from (text "many")) nothing))
(define wrong-is-not-missing auto)
