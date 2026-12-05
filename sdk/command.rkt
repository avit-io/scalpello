#lang bottega
(require bottega/lib/text "position.rkt")
; The surface of the SDK: what a command is written with.
;
; A command is data: a list of edits, and each edit says where with a place that has a name
; (here, line-start, region-end...). No numbers and no proofs: finding the places, putting them
; in order and checking that the edits do not step on each other is the SDK's job, in this module.
;
; All the places of a command speak of the buffer as it was when observed. That is why the
; edits do not shift one another: the SDK orders them from the bottom towards the top, and the
; shell carries them out that way.

; --- what the shell observes ---

; What must be known of a buffer to find the places. The shell fills it in, from Emacs; the
; positions have a type that depends on the size, so a view with point outside the text does
; not exist.
(record View
  (size Nat)
  (point (Pos size))
  (mark (Maybe (Pos size)))
  (line (Region size)))          ; the line of point, without its newline

; From Emacs's numbers (offsets from 0) to a view. It never refuses: every number is brought within.
(claim observe (→ Nat Nat (Maybe Nat) Nat Nat View))
(define (observe n point mark line-from line-to)
  (view n
         (within n point)
         (match mark
           (nothing nothing)
           ((just s) (just (within n s))))
         (region-between n (within n line-from) (within n line-to))))

; --- the places ---

(data Place
  (here)                    ; point
  (at-top)               ; the start of the buffer
  (at-bottom)               ; the end
  (line-start)            ; of the line of point
  (line-end)
  (region-start)         ; the region goes from mark to point: these are its two ends, in order
  (region-end)
  (before Nat Place)        ; k characters before a place; at the start of the buffer it stops
  (after Nat Place)         ; k characters after; at the end it stops
  ; A place the SDK does not know. Here the SDK asks for help: it wants a position of that buffer,
  ; that is an offset and the proof that it lies in the text. With (chosen (λ (v) TODO)) bottega shows what is missing.
  (chosen (Π ((v View)) (Pos (View.size v)))))

; Where a place lies in a view. nothing only if the place is an end of the region and the mark is missing.
(claim locate (Π ((v View) (l Place)) (Maybe (Pos (View.size v)))))
(define (locate v l)
  (match l
    (here (just (View.point v)))
    (at-top (just (at-start (View.size v))))
    (at-bottom (just (at-end (View.size v))))
    (line-start (just (Region.from (View.line v))))
    (line-end (just (Region.to (View.line v))))
    (region-start
     (match (View.mark v)
       (nothing nothing)
       ((just s) (just (Region.from (region-between (View.size v) s (View.point v)))))))
    (region-end
     (match (View.mark v)
       (nothing nothing)
       ((just s) (just (Region.to (region-between (View.size v) s (View.point v)))))))
    ((before k m)
     (match (locate v m)
       (nothing nothing)
       ((just p) (just (backward (View.size v) k p)))))
    ((after k m)
     (match (locate v m)
       (nothing nothing)
       ((just p) (just (forward (View.size v) k p)))))
    ((chosen f) (just (f v)))))

; --- the edits, and the commands ---

(data Edit
  (insert-at Place String)
  (delete-between Place Place)               ; the two places in any order
  (replace-between Place Place String))

(claim Command Type)
(define Command (List Edit))

; --- from the command to what the shell carries out ---

; A touch: a span of the observed buffer, and the text that takes its place. Inserting is
; touching an empty span; deleting is putting the empty text in its place.
(record (Touch (n Nat))
  (span (Region n))
  (new String))

(claim start-of (Π ((n Nat)) (→ (Touch n) Nat)))
(define (start-of n r) (Pos.offset (Region.from (Touch.span r))))
(claim end-of (Π ((n Nat)) (→ (Touch n) Nat)))
(define (end-of n r) (Pos.offset (Region.to (Touch.span r))))

(claim between (Π ((v View) (l1 Place) (l2 Place) (s String)) (Maybe (Touch (View.size v)))))
(define (between v l1 l2 s)
  (match (locate v l1)
    (nothing nothing)
    ((just p)
     (match (locate v l2)
       (nothing nothing)
       ((just q) (just (touch (region-between (View.size v) p q) s)))))))

(claim touch-of (Π ((v View) (m Edit)) (Maybe (Touch (View.size v)))))
(define (touch-of v m)
  (match m
    ((insert-at l s) (between v l l s))
    ((delete-between l1 l2) (between v l1 l2 ""))
    ((replace-between l1 l2 s) (between v l1 l2 s))))

; All, or none: if a place cannot be found, the command is not carried out halfway.
(claim and-then (Π ((n Nat)) (→ (Maybe (Touch n)) (Maybe (List (Touch n))) (Maybe (List (Touch n))))))
(define (and-then n r rs)
  (match* (r rs)
    (((just x) (just xs)) (just (:: x xs)))
    ((_ _) nothing)))

(claim touches-of (Π ((v View) (ms (List Edit))) (Maybe (List (Touch (View.size v))))))
(define (touches-of v ms)
  (match ms
    (nil (just nil))
    ((:: m rest) (and-then (View.size v) (touch-of v m) (touches-of v rest)))))

; The order of execution: from the bottom towards the top, so a touch does not shift those that remain.
; x goes before e if it starts further on; at the same start, first whoever removes a span and
; then whoever inserts, and between two insertions at the same place first the one written later
; (so in the text they appear in the order they are written).
(claim goes-first? (Π ((n Nat)) (→ (Touch n) (Touch n) Bool)))
(define (goes-first? n x e)
  (or (<? (start-of n e) (start-of n x))
      (and (nat=? (start-of n e) (start-of n x))
           (≤? (end-of n e) (end-of n x)))))

(claim insert-touch (Π ((n Nat)) (→ (Touch n) (List (Touch n)) (List (Touch n)))))
(define (insert-touch n x rs)
  (match rs
    (nil (:: x nil))
    ((:: e rest) (if (goes-first? n x e) (:: x (:: e rest)) (:: e (insert-touch n x rest))))))

(claim sort-touches (Π ((n Nat)) (→ (List (Touch n)) (List (Touch n)) (List (Touch n)))))
(define (sort-touches n so-far rs)
  (match rs
    (nil so-far)
    ((:: x rest) (sort-touches n (insert-touch n x so-far) rest))))

; No touch touches the span of another: each one ends before the one carried out before it
; begins.
(claim apart-from? (Π ((n Nat)) (→ (Touch n) (List (Touch n)) Bool)))
(define (apart-from? n r rs)
  (match rs
    (nil true)
    ((:: s rest) (and (≤? (end-of n s) (start-of n r)) (apart-from? n s rest)))))

(claim apart? (Π ((n Nat)) (→ (List (Touch n)) Bool)))
(define (apart? n rs)
  (match rs
    (nil true)
    ((:: r rest) (apart-from? n r rest))))

; A plan: touches in order of execution, with the proof that they do not step on each other.
; Only plans reach the shell.
(record (Plan (n Nat))
  (touches (List (Touch n)))
  (in-order (So (apart? n touches))))

(claim make-plan (Π ((n Nat)) (→ (List (Touch n)) (Maybe (Plan n)))))
(define (make-plan n rs)
  (decide (apart? n (sort-touches n nil rs))
          (λ (ok) (just (plan (sort-touches n nil rs) ok)))
          (λ (_) nothing)))

; What the shell can do: retouch a span, say a word.
(data Raw
  (retouch Nat Nat String)
  (message String))

(claim raws (Π ((n Nat)) (→ (List (Touch n)) (List Raw))))
(define (raws n rs)
  (match rs
    (nil nil)
    ((:: r rest) (:: (retouch (start-of n r) (end-of n r) (Touch.new r)) (raws n rest)))))

; The command, on that view: the retouches to carry out, or the reason why it cannot be done.
(claim execute (→ Command View (List Raw)))
(define (execute c v)
  (match (touches-of v c)
    (nothing (:: (message "no mark: there is no region") nil))
    ((just rs)
     (match (make-plan (View.size v) rs)
       (nothing (:: (message "two edits touch the same span") nil))
       ((just p) (raws (View.size v) (Plan.touches p)))))))
