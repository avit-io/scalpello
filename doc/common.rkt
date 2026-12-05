#lang racket/base
;; Small tools shared by the pages of the documentation. The site is in Italian, so the words these
;; functions print are Italian; their names are not.

(require racket/file
         racket/list
         racket/runtime-path
         racket/string
         scribble/manual
         scribble/core
         scribble/decode)

(provide headed-table
         decision
         key
         garzoncello
         bottega
         logo
         excerpt)

;; An excerpt of a source file, as it is: the lines between «; §name» and the «; §» that closes it.
;; The text of the pages cannot drift away from the code: if the excerpt is missing, the site does
;; not build.
(define (excerpt file name)
  (define lines (file->lines file))
  (define after (member (string-append "; §" name) lines))
  (unless after (error 'excerpt "~a has no excerpt §~a" file name))
  (define-values (inside _) (splitf-at (cdr after) (λ (l) (not (string-prefix? l "; §")))))
  (verbatim (string-join inside "\n")))

;; The stippled logo, drawn by tools/logo.rkt.
(define-runtime-path logo-file "logo.svg")
(define (logo)
  (centered (image logo-file #:scale 0.75)))

;; A table with a bold header and a border under the first row.
(define (headed-table header . rows)
  (tabular #:style 'boxed
           #:sep (hspace 2)
           #:row-properties '(bottom-border ())
           (cons (map bold header) rows)))

;; A key or a sequence of keys.
(define (key . text)
  (apply tt text))

;; Scalpello's two neighbours. A chapter of garzoncello is cited by number and title:
;; ponytail: a link to the whole site; to the chapters once the page names are stable.
(define (garzoncello [chapter #f] [title #f])
  (define text
    (if chapter
        (format "garzoncello, cap. ~a «~a»" chapter title)
        "garzoncello"))
  (hyperlink "https://avit-io.github.io/garzoncello/" (italic text)))

(define (bottega)
  (hyperlink "https://github.com/avit-io/bottega" (italic "bottega")))

;; An architectural decision in short form.
(define (decision #:number n
                  #:title title
                  #:status status
                  #:context context
                  #:choice choice
                  #:alternatives alternatives
                  #:consequences consequences)
  (list
   (section #:tag (format "D~a" n) (format "D~a — ~a" n title))
   (para (italic (format "Decisione ~a." status)))
   (para context)
   (para (italic "La scelta. ") choice)
   (para (italic "Le strade lasciate. ") alternatives)
   (para (italic "Che cosa costa. ") consequences)))
