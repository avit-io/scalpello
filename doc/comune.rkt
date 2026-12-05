#lang racket/base
;; Piccoli attrezzi condivisi dalle pagine della documentazione.

(require racket/file
         racket/list
         racket/runtime-path
         racket/string
         scribble/manual
         scribble/core
         scribble/decode)

(provide tabella
         decisione
         tasto
         garzoncello
         bottega
         logo
         brano)

;; Un brano di un file sorgente, così com'è: le righe fra «; §nome» e il «; §» che lo chiude.
;; Il testo delle pagine non può allontanarsi dal codice: se il brano non c'è, il sito non si costruisce.
(define (brano file nome)
  (define righe (file->lines file))
  (define dopo (member (string-append "; §" nome) righe))
  (unless dopo (error 'brano "~a non ha un brano §~a" file nome))
  (define-values (dentro _) (splitf-at (cdr dopo) (λ (r) (not (string-prefix? r "; §")))))
  (verbatim (string-join dentro "\n")))

;; Il logo a puntini, disegnato da tools/logo.rkt.
(define-runtime-path file-logo "logo.svg")
(define (logo)
  (centered (image file-logo #:scale 0.75)))

;; Una tabella con intestazione in grassetto e bordo sotto la prima riga.
(define (tabella intestazione . righe)
  (tabular #:style 'boxed
           #:sep (hspace 2)
           #:row-properties '(bottom-border ())
           (cons (map bold intestazione) righe)))

;; Un tasto o una sequenza di tasti.
(define (tasto . testo)
  (apply tt testo))

;; I due vicini di Scalpello. Un capitolo di garzoncello si cita per numero e titolo:
;; ponytail: link al sito intero; ai capitoli quando i nomi delle pagine saranno stabili.
(define (garzoncello [capitolo #f] [titolo #f])
  (define testo
    (if capitolo
        (format "garzoncello, cap. ~a «~a»" capitolo titolo)
        "garzoncello"))
  (hyperlink "https://avit-io.github.io/garzoncello/" (italic testo)))

(define (bottega)
  (hyperlink "https://github.com/avit-io/bottega" (italic "bottega")))

;; Una decisione architetturale in forma breve.
(define (decisione #:numero n
                   #:titolo titolo
                   #:stato stato
                   #:contesto contesto
                   #:scelta scelta
                   #:alternative alternative
                   #:conseguenze conseguenze)
  (list
   (section #:tag (format "D~a" n) (format "D~a — ~a" n titolo))
   (para (italic (format "Decisione ~a." stato)))
   (para contesto)
   (para (italic "La scelta. ") scelta)
   (para (italic "Le strade lasciate. ") alternative)
   (para (italic "Che cosa costa. ") conseguenze)))
