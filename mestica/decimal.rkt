#lang bottega
(require bottega/lib/text)
; Decimal numbers, as Prometheus writes them: «12», «0.6666», «1.6e-05».
;
; bottega has natural numbers and Emacs has floats; a value read here is exact. A decimal is
; DIGITS / 10^SCALE, and what the applications need of it is a whole number: the requests in a
; minute, rounded up; the failures in a thousand, rounded; the milliseconds, rounded. The rounding
; is the ordinary one (a half goes up), the same on every machine. «NaN», «+Inf» and negatives
; are not measures: they read as nothing.

(record Decimal
  (digits Nat)
  (scale Nat)
  (unit Nat))                      ; 10^scale, kept: what is computed with it needs no power

(claim pow10 (→ Nat Nat))
(define (pow10 n)
  (match n
    (zero 1)
    ((add1 k) (* (pow10 k) 10))))

(claim digit (→ String (Maybe Nat)))
(define (digit c)
  (if (same? c "0") (just 0) (if (same? c "1") (just 1) (if (same? c "2") (just 2)
  (if (same? c "3") (just 3) (if (same? c "4") (just 4) (if (same? c "5") (just 5)
  (if (same? c "6") (just 6) (if (same? c "7") (just 7) (if (same? c "8") (just 8)
  (if (same? c "9") (just 9) nothing)))))))))))

; Character by character: the digits so far, whether the point was seen, how many digits after it,
; whether there was any digit at all. One step for each character; a character that cannot be
; there ends the reading with nothing.
(record Scanning
  (acc Nat)
  (dot Bool)
  (scale Nat)
  (any Bool))

(claim after-digit (→ Scanning Nat Scanning))
(define (after-digit st d)
  (scanning (+ (* (Scanning.acc st) 10) d) (Scanning.dot st)
            (if (Scanning.dot st) (add1 (Scanning.scale st)) (Scanning.scale st)) true))

(claim next-char (→ String Scanning (Maybe Scanning)))
(define (next-char c st)
  (if (same? c ".")
      (if (Scanning.dot st) nothing (just (scanning (Scanning.acc st) true (Scanning.scale st) (Scanning.any st))))
      (match (digit c)
        (nothing nothing)
        ((just d) (just (after-digit st d))))))

(claim finish (→ Scanning (Maybe Decimal)))
(define (finish st)
  (if (Scanning.any st)
      (just (decimal (Scanning.acc st) (Scanning.scale st) (pow10 (Scanning.scale st))))
      nothing))

(claim scan (→ Nat String Nat (Maybe Scanning) (Maybe Decimal)))
(define (scan fuel s i m)
  (match m
    (nothing nothing)
    ((just st) (match fuel
                 (zero (finish st))
                 ((add1 f) (scan f s (add1 i) (next-char (substring s i (add1 i)) st)))))))

(claim plain-decimal (→ String (Maybe Decimal)))
(define (plain-decimal s) (scan (string-length s) s 0 (just (scanning 0 false 0 false))))

; An exponent moves the point.
(claim shifted (→ Decimal Bool Nat Decimal))
(define (shifted m down e)
  (if down
      (decimal (Decimal.digits m) (+ (Decimal.scale m) e) (* (Decimal.unit m) (pow10 e)))
      (decimal (* (Decimal.digits m) (pow10 e)) (Decimal.scale m) (Decimal.unit m))))

(claim with-exponent (→ (Maybe Decimal) String (Maybe Decimal)))
(define (with-exponent m e)
  (match* (m (plain-decimal (if (same? (substring e 0 1) "-") (substring e 1 (string-length e))
                         (if (same? (substring e 0 1) "+") (substring e 1 (string-length e)) e))))
    (((just d) (just x)) (if (nat=? (Decimal.scale x) 0)
                             (just (shifted d (same? (substring e 0 1) "-") (Decimal.digits x)))
                             nothing))
    ((_ _) nothing)))

; §read
(claim decimal-from (→ String (Maybe Decimal)))
(define (decimal-from s)
  (match (split s "e")
    ((:: m nil) (plain-decimal m))
    ((:: m (:: e nil)) (with-exponent (plain-decimal m) e))
    (_ nothing)))
; §

; --- whole numbers out of it ---

; (A product is written with the known number second: the kernel unfolds a product on its first
; factor, and a thousand times a number it does not know is a thousand additions.)

; Powers of two. (The prelude's pow2 is native in the kernel, but in Emacs Lisp it is its
; definition, which doubles by adding a power to itself: 2^160 calls.)
(claim two-to (→ Nat Nat))
(define (two-to n)
  (match n
    (zero 1)
    ((add1 k) (* (two-to k) 2))))

; Division, by halving: the largest q with q × d ≤ n, bit by bit from the 160th.
(claim div-from (→ Nat Nat Nat Nat Nat))
(define (div-from i n d acc)
  (match i
    (zero (if (≤? (* (+ acc 1) d) n) (+ acc 1) acc))
    ((add1 k) (div-from k n d (if (≤? (* (+ acc (two-to i)) d) n) (+ acc (two-to i)) acc)))))

; The highest bit of N, among the first 160. (The bits are counted from N itself, not from a fixed
; 160: the kernel then does not unfold the division for a number it does not know.)
(claim top-bit (→ Nat Nat Nat))
(define (top-bit i n)
  (match i
    (zero 0)
    ((add1 k) (if (≤? (two-to i) n) i (top-bit k n)))))

(claim div-floor (→ Nat Nat Nat))
(define (div-floor n d) (if (nat=? d 0) 0 (div-from (top-bit 160 n) n d 0)))

(claim div-ceiling (→ Nat Nat Nat))
(define (div-ceiling n d) (div-floor (+ n (∸ d 1)) d))

(claim div-round (→ Nat Nat Nat))
(define (div-round n d) (div-floor (+ (* n 2) d) (* d 2)))

; §whole
; K times the decimal, rounded up; K times it, rounded; K times A over B, rounded.
(claim times-up (→ Nat Decimal Nat))
(define (times-up k x) (div-ceiling (* (Decimal.digits x) k) (Decimal.unit x)))

(claim times-round (→ Nat Decimal Nat))
(define (times-round k x) (div-round (* (Decimal.digits x) k) (Decimal.unit x)))

(claim ratio-round (→ Nat Decimal Decimal Nat))
(define (ratio-round k a b)
  (div-round (* (* (Decimal.digits a) (Decimal.unit b)) k)
             (* (Decimal.digits b) (Decimal.unit a))))

(claim positive? (→ Decimal Bool))
(define (positive? x) (not (nat=? (Decimal.digits x) 0)))
; §

; --- facts, on what Prometheus writes ---

(claim two-thirds (≡ (decimal-from "0.6666") (just (decimal 6666 4 10000))))
(define two-thirds auto)

(claim per-minute (≡ (times-up 60 (decimal 6666 4 10000)) 40))
(define per-minute auto)

(claim milliseconds (≡ (times-round 1000 (decimal 84 2 100)) 840))
(define milliseconds auto)

(claim per-thousand (≡ (ratio-round 1000 (decimal 108 3 1000) (decimal 15 1 10)) 72))
(define per-thousand auto)

(claim small (≡ (decimal-from "1.6e-05") (just (decimal 16 6 1000000))))
(define small auto)

(claim not-a-number (≡ (decimal-from "NaN") nothing))
(define not-a-number auto)

(claim not-a-measure (≡ (decimal-from "+Inf") nothing))
(define not-a-measure auto)

(claim a-half-goes-up (≡ (times-round 1 (decimal 5 1 10)) 1))
(define a-half-goes-up auto)

(claim divided (≡ (div-floor 1000 7) 142))
(define divided auto)
