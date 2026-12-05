#lang bottega
(require bottega/lib/text)

; Il cuore dell'arpione: pochi file per progetto, senza doppioni, nell'ordine in cui sono arrivati.
; Qui c'è solo ciò che si calcola; aprire i file e salvare le liste resta a Emacs Lisp
; (lisp/scalpello-arpione.el), che chiama queste funzioni compilate.

(claim contiene? (→ String (List String) Bool))
(define (contiene? f fs)
  (match fs
    (nil false)
    ((:: g gs) (or (same? f g) (contiene? f gs)))))

; Aggiungere: in coda, e solo se non c'è già.
(claim aggiungi (→ String (List String) (List String)))
(define (aggiungi f fs)
  (if (contiene? f fs) fs (++ fs (:: f nil))))

; Il posto di un file, contando da 1 come i tasti M-1…M-4; nothing se non c'è.
(claim posto (→ String (List String) (Maybe Nat)))
(define (posto f fs)
  (match fs
    (nil nothing)
    ((:: g gs) (if (same? f g)
                   (just 1)
                   (match (posto f gs)
                     (nothing nothing)
                     ((just n) (just (add1 n))))))))

; --- che cosa è dimostrato ---

; In un arpione vuoto, il primo file va al primo posto.
(claim primo-posto (Π ((f String)) (≡ (aggiungi f nil) (:: f nil))))
(define (primo-posto f) refl)

; L'arpione non cresce mai di più di un posto, qualunque sia il file e qualunque la lista.
(claim ≤?-riflessivo (Π ((n Nat)) (So (≤? n n))))
(define (≤?-riflessivo n)
  (match n
    (zero tt)
    ((add1 k) (≤?-riflessivo k))))

(claim ≤?-uno-in-più (Π ((n Nat)) (So (≤? n (add1 n)))))
(define (≤?-uno-in-più n)
  (match n
    (zero tt)
    ((add1 k) (≤?-uno-in-più k))))

(claim in-coda (Π ((xs (List A)) (f A)) (≡ (length (++ xs (:: f nil))) (add1 (length xs)))))
(define (in-coda xs f)
  (match xs
    (nil refl)
    ((:: _ ys) (cong add1 (in-coda ys f)))))

; Il motivo del trasporto: «z non va oltre m».
(claim non-oltre (→ Nat Nat Type))
(define (non-oltre m z) (So (≤? z m)))

(claim al-più-uno-se (Π ((c Bool) (fs (List String)) (f String))
                        (So (≤? (length (if c fs (++ fs (:: f nil)))) (add1 (length fs))))))
(define (al-più-uno-se c fs f)
  (match c
    (true (≤?-uno-in-più (length fs)))
    (false (transport (sym (in-coda fs f))
                      (non-oltre (add1 (length fs)))
                      (≤?-riflessivo (length fs))))))

(claim al-più-uno (Π ((f String) (fs (List String)))
                     (So (≤? (length (aggiungi f fs)) (add1 (length fs))))))
(define (al-più-uno f fs) (al-più-uno-se (contiene? f fs) fs f))

; Un fatto, controllato calcolando.
(claim già-c-è (≡ (aggiungi "init.el" (:: "init.el" (:: "lisp/a.el" nil)))
                  (:: "init.el" (:: "lisp/a.el" nil))))
(define già-c-è auto)
