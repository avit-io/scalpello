#lang bottega
(require bottega/lib/text "../sdk/command.rkt" "../sdk/fake-buffer.rkt")
; I comandi di Scalpello scritti sull'SDK. Ognuno è una lista di modifiche, e sotto ha i suoi
; esempi: fatti che il kernel controlla facendo girare il comando su un buffer finto.

; §avvolgi
; Mette la regione fra parentesi.
(claim wrap Command)
(define wrap
  (list (insert-at region-start "(")
        (insert-at region-end ")")))

(claim wraps (≡ (run-on wrap "hello |world|") "hello (world)"))
(define wraps auto)
; §

; §senza-segno
; Senza il segno non c'è regione, e il comando lo dice invece di fare qualcosa a metà.
(claim wraps-only-a-region
  (≡ (run-on wrap "hello |world") "refused: no mark: there is no region"))
(define wraps-only-a-region auto)
; §

; §altri
; Scrive una riga in testa al buffer.
(claim head-with (→ String Command))
(define (head-with row) (list (insert-at at-top (concat row "\n"))))

(claim heads-on-top (≡ (run-on (head-with "title") "uno\nd|ue") "title\nuno\ndue"))
(define heads-on-top auto)

; Commenta la riga del punto, alla maniera di Lisp.
(claim comment-line Command)
(define comment-line (list (insert-at line-start ";; ")))

(claim comments-its-line (≡ (run-on comment-line "(uno)\n(d|ue)\n(tre)") "(uno)\n;; (due)\n(tre)"))
(define comments-its-line auto)

; Cancella la regione.
(claim delete-region Command)
(define delete-region (list (delete-between region-start region-end)))

(claim deletes-only-that (≡ (run-on delete-region "ab|cd|ef") "abef"))
(define deletes-only-that auto)

; Cancella il carattere prima del punto: un luogo detto a partire da un altro.
(claim delete-backward Command)
(define delete-backward (list (delete-between (before 1 here) here)))

(claim deletes-one (≡ (run-on delete-backward "abc|def") "abdef"))
(define deletes-one auto)
(claim at-top-does-nothing (≡ (run-on delete-backward "|abc") "abc"))
(define at-top-does-nothing auto)
; §
