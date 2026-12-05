#lang bottega
(require bottega/lib/text)

; Il cuore dell'arpione: pochi file per progetto, senza doppioni, nell'ordine in cui sono arrivati.
; Qui c'è solo ciò che si calcola; aprire i file e salvare le liste resta a Emacs Lisp
; (lisp/scalpello-arpione.el), che chiama queste funzioni compilate.

(claim contains? (→ String (List String) Bool))
(define (contains? f fs)
  (match fs
    (nil false)
    ((:: g gs) (or (same? f g) (contains? f gs)))))

; Aggiungere: in coda, e solo se non c'è già.
(claim add (→ String (List String) (List String)))
(define (add f fs)
  (if (contains? f fs) fs (++ fs (:: f nil))))

; Il posto di un file, contando da 1 come i tasti M-1…M-4; nothing se non c'è.
(claim slot (→ String (List String) (Maybe Nat)))
(define (slot f fs)
  (match fs
    (nil nothing)
    ((:: g gs) (if (same? f g)
                   (just 1)
                   (match (slot f gs)
                     (nothing nothing)
                     ((just n) (just (add1 n))))))))

; --- che cosa è dimostrato ---

; In un arpione vuoto, il primo file va al primo posto.
(claim first-slot (Π ((f String)) (≡ (add f nil) (:: f nil))))
(define (first-slot f) refl)

; L'arpione non cresce mai di più di un posto, qualunque sia il file e qualunque la lista.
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

; Il motivo del trasporto: «z non va oltre m».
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

; Un fatto, controllato calcolando.
(claim already-there (≡ (add "init.el" (:: "init.el" (:: "lisp/a.el" nil)))
                  (:: "init.el" (:: "lisp/a.el" nil))))
(define already-there auto)
