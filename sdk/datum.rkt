#lang bottega
(require bottega/lib/text)
; What Emacs speaks: Lisp data.
;
; A symbolic expression: nothing, a text, a number, or a cell. A list is a chain of cells that
; ends in nothing. It is the one substance everything from the world arrives in: what a service
; answers, what a process tells, what a file holds. The shell translates Emacs's own values this
; way, one for one (nil, a string, a natural number, a cons).
(data Datum
  (none)
  (text String)
  (number Nat)
  (cell Datum Datum))

; A Lisp list of data.
(claim items-datum (→ (List Datum) Datum))
(define (items-datum ds)
  (match ds
    (nil none)
    ((:: d rest) (cell d (items-datum rest)))))

; Two data are the same if they are built the same way: Emacs's `equal'.
(claim same-datum? (→ Datum Datum Bool))
(define (same-datum? a b)
  (match* (a b)
    ((none none) true)
    (((text x) (text y)) (same? x y))
    (((number m) (number n)) (nat=? m n))
    (((cell x1 y1) (cell x2 y2)) (if (same-datum? x1 x2) (same-datum? y1 y2) false))
    ((_ _) false)))
