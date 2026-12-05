#lang bottega
(require bottega/lib/text)
; What is known of something that lives elsewhere, at this moment.
;
; Emacs has processes, callbacks, buffers that are reverted; it has no word for "asked, and not
; yet answered". This is that word, worked from nothing but a type.
;
; An answer does not come at once, and may not come. An application says so in its model, with
; this type, instead of pretending that asking and knowing are one step: the page then shows the
; waiting, the failure, and what is known but old, each as what it is.
(data Remote : (→ Type Type)
  (waiting : (Remote A))                      ; asked, and no answer yet
  (unread : (→ String (Remote A)))            ; it could not be read: why
  (fresh : (→ A (Remote A)))                  ; read
  (stale : (→ A String (Remote A))))          ; read before; since then something went wrong: why

; It arrived.
(claim now (→ A (Remote A) (Remote A)))
(define (now a _before) (fresh a))

; Something went wrong: what was known is kept, as old.
(claim lost (→ String (Remote A) (Remote A)))
(define (lost why before)
  (match before
    ((fresh a) (stale a why))
    ((stale a _) (stale a why))
    (_ (unread why))))

; What is known, old or not.
(claim known (→ (Remote A) (Maybe A)))
(define (known r)
  (match r
    ((fresh a) (just a))
    ((stale a _) (just a))
    (_ nothing)))

; A change to what is known leaves it as fresh, or as old, as it was.
(claim amend (→ (→ A A) (Remote A) (Remote A)))
(define (amend f r)
  (match r
    ((fresh a) (fresh (f a)))
    ((stale a why) (stale (f a) why))
    (_ r)))

; --- facts ---

(claim old-is-kept (≡ (lost "no answer" (fresh 3)) (stale 3 "no answer")))
(define old-is-kept auto)

(claim nothing-to-keep (≡ (known (lost "no answer" (the (Remote Nat) waiting))) nothing))
(define nothing-to-keep auto)
