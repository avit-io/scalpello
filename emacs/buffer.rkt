#lang bottega
(require bottega/lib/text "posizione.rkt")
; Il buffer: il testo su cui si lavora, che non è il file. Qui non c'è il testo (lo tiene Emacs),
; ma tutto ciò che di un buffer si sa senza leggerlo: il nome, la taglia, dove sono il punto e il
; segno, il modo, il file che visita, se è stato modificato.
;
; Il punto e il segno hanno un tipo che dipende dalla taglia: un buffer con il punto fuori dal
; testo non si può nemmeno scrivere.

(record Buffer
  (nome String)
  (taglia Nat)
  (punto (Pos taglia))
  (segno (Maybe (Pos taglia)))
  (modo String)                 ; il modo principale, per nome: "emacs-lisp-mode"
  (file (Maybe String))         ; il file che visita, se ne visita uno
  (modificato Bool))

; La regione c'è quando c'è il segno, e va dal segno al punto, in ordine.
(claim regione-di (Π ((b Buffer)) (Maybe (Regione (Buffer.taglia b)))))
(define (regione-di b)
  (match (Buffer.segno b)
    (nothing nothing)
    ((just s) (just (regione-fra (Buffer.taglia b) s (Buffer.punto b))))))

; --- al confine ---

; Da Emacs arrivano numeri: il punto e il segno come li conta Emacs, da 1. Diventano un Buffer solo
; se stanno dentro il testo; altrimenti nothing, e il guscio lo dice.
(claim osserva (→ String Nat Nat (Maybe Nat) String (Maybe String) Bool (Maybe Buffer)))
(define (osserva nome taglia punto segno modo file modificato)
  (match (posizione? taglia (∸ punto 1))
    (nothing nothing)
    ((just p)
     (match segno
       (nothing (just (buffer nome taglia p nothing modo file modificato)))
       ((just s)
        (match (posizione? taglia (∸ s 1))
          (nothing nothing)
          ((just q) (just (buffer nome taglia p (just q) modo file modificato)))))))))

; Un buffer di prova, scritto a mano: la prova che il punto sta dentro la calcola auto.
(claim prova Buffer)
(define prova (buffer "*scratch*" 12 (pos 3 auto) nothing "lisp-interaction-mode" nothing false))
