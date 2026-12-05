#lang bottega
(require bottega/lib/text)

; The core of the harpoon: a few files per project, no duplicates, in the order they arrived.
; Here is only what gets computed; opening files and saving the lists is left to Emacs Lisp
; (lisp/scalpello-harpoon.el), which calls these compiled functions.

(claim contains? (→ String (List String) Bool))
(define (contains? f fs)
  (match fs
    (nil false)
    ((:: g gs) (or (same? f g) (contains? f gs)))))

; Adding: at the end, and only if not there already.
(claim add (→ String (List String) (List String)))
(define (add f fs)
  (if (contains? f fs) fs (++ fs (:: f nil))))

; The slot of a file, counting from 1 like the keys M-1...M-4; nothing if it is not there.
(claim slot (→ String (List String) (Maybe Nat)))
(define (slot f fs)
  (match fs
    (nil nothing)
    ((:: g gs) (if (same? f g)
                   (just 1)
                   (match (slot f gs)
                     (nothing nothing)
                     ((just n) (just (add1 n))))))))

; --- what is proved ---

; In an empty harpoon, the first file goes to the first slot.
(claim first-slot (Π ((f String)) (≡ (add f nil) (:: f nil))))
(define (first-slot f) refl)

; The harpoon never grows by more than one slot, whatever the file and whatever the list.
(claim ≤?-reflexive (Π ((n Nat)) (So (≤? n n))))
(define (≤?-reflexive n)
  (match n
    (zero tt)
    ((add1 k) (≤?-reflexive k))))

(claim ≤?-one-more (Π ((n Nat)) (So (≤? n (add1 n)))))
(define (≤?-one-more n)
  (match n
    (zero tt)
    ((add1 k) (≤?-one-more k))))

(claim appended (Π ((xs (List A)) (f A)) (≡ (length (++ xs (:: f nil))) (add1 (length xs)))))
(define (appended xs f)
  (match xs
    (nil refl)
    ((:: _ ys) (cong add1 (appended ys f)))))

; The motive of the transport: «z does not go past m».
(claim not-beyond (→ Nat Nat Type))
(define (not-beyond m z) (So (≤? z m)))

(claim at-most-one-if (Π ((c Bool) (fs (List String)) (f String))
                        (So (≤? (length (if c fs (++ fs (:: f nil)))) (add1 (length fs))))))
(define (at-most-one-if c fs f)
  (match c
    (true (≤?-one-more (length fs)))
    (false (transport (sym (appended fs f))
                      (not-beyond (add1 (length fs)))
                      (≤?-reflexive (length fs))))))

(claim at-most-one (Π ((f String) (fs (List String)))
                     (So (≤? (length (add f fs)) (add1 (length fs))))))
(define (at-most-one f fs) (at-most-one-if (contains? f fs) fs f))

; A fact, checked by computing.
(claim already-there (≡ (add "init.el" (:: "init.el" (:: "lisp/a.el" nil)))
                  (:: "init.el" (:: "lisp/a.el" nil))))
(define already-there auto)
