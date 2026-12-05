#lang bottega
(require bottega/lib/text "../emacs/comando.rkt" "../emacs/prova.rkt")
; I comandi di Scalpello scritti sull'SDK. Ognuno è una lista di modifiche, e sotto ha i suoi
; esempi: fatti che il kernel controlla facendo girare il comando su un buffer finto.

; §avvolgi
; Mette la regione fra parentesi.
(claim avvolgi Comando)
(define avvolgi
  (list (inserisci-a inizio-regione "(")
        (inserisci-a fine-regione ")")))

(claim avvolge (≡ (prova avvolgi "ciao |mondo|") "ciao (mondo)"))
(define avvolge auto)
; §

; §senza-segno
; Senza il segno non c'è regione, e il comando lo dice invece di fare qualcosa a metà.
(claim avvolge-solo-una-regione
  (≡ (prova avvolgi "ciao |mondo") "rifiutato: manca il segno: non c'è una regione"))
(define avvolge-solo-una-regione auto)
; §

; §altri
; Scrive una riga in testa al buffer.
(claim intesta (→ String Comando))
(define (intesta riga) (list (inserisci-a in-testa (concat riga "\n"))))

(claim intesta-in-cima (≡ (prova (intesta "titolo") "uno\nd|ue") "titolo\nuno\ndue"))
(define intesta-in-cima auto)

; Commenta la riga del punto, alla maniera di Lisp.
(claim commenta-riga Comando)
(define commenta-riga (list (inserisci-a inizio-riga ";; ")))

(claim commenta-la-sua-riga (≡ (prova commenta-riga "(uno)\n(d|ue)\n(tre)") "(uno)\n;; (due)\n(tre)"))
(define commenta-la-sua-riga auto)

; Cancella la regione.
(claim cancella-regione Comando)
(define cancella-regione (list (cancella-fra inizio-regione fine-regione)))

(claim cancella-solo-quella (≡ (prova cancella-regione "ab|cd|ef") "abef"))
(define cancella-solo-quella auto)

; Cancella il carattere prima del punto: un luogo detto a partire da un altro.
(claim cancella-indietro Comando)
(define cancella-indietro (list (cancella-fra (prima 1 qui) qui)))

(claim cancella-uno (≡ (prova cancella-indietro "abc|def") "abdef"))
(define cancella-uno auto)
(claim in-testa-non-fa-niente (≡ (prova cancella-indietro "|abc") "abc"))
(define in-testa-non-fa-niente auto)
; §
