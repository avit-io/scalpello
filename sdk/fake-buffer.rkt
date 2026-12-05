#lang bottega
(require bottega/lib/text "position.rkt" "command.rkt")
; Il buffer finto: provare un comando senza Emacs.
;
; (prova comando "ciao |mondo|") esegue il comando su un testo scritto a mano e restituisce il
; testo che ne viene. Nel testo, | segna il punto; due | segnano la regione, con il segno al primo
; e il punto al secondo. Così un esempio diventa un fatto che il kernel controlla:
;
;   (claim esempio (≡ (prova avvolgi "ciao |mondo|") "ciao (mondo)"))
;   (define esempio auto)
;
; Se il comando fa un'altra cosa, l'errore mostra il testo che ha prodotto davvero.
; Il guscio di Emacs e questo modulo usano lo stesso `esegui': ciò che si prova qui è ciò che gira.

(claim join (→ (List String) String))
(define (join ps)
  (match ps
    (nil "")
    ((:: p rest) (concat p (join rest)))))

(claim first-of (→ (List String) String))
(define (first-of ps)
  (match ps
    (nil "")
    ((:: p _) p)))

(claim last-of (→ (List String) String))
(define (last-of ps)
  (match ps
    (nil "")
    ((:: p nil) p)
    ((:: _ rest) (last-of rest))))

; La vista di un testo con il punto a p: la riga del punto si trova cercando gli a capo intorno.
(claim view-at (→ String Nat (Maybe Nat) View))
(define (view-at t p mark)
  (observe (string-length t)
           p
           mark
           (∸ p (string-length (last-of (split (substring t 0 p) "\n"))))
           (+ p (string-length (first-of (split (substring t p (string-length t)) "\n"))))))

; Dai pezzi fra i | alla vista: nessun | il punto è in testa, uno è il punto, due sono segno e punto.
(claim view-of-parts (→ (List String) String View))
(define (view-of-parts ps t)
  (match ps
    (nil (view-at t 0 nothing))
    ((:: _ nil) (view-at t 0 nothing))
    ((:: a (:: _ nil)) (view-at t (string-length a) nothing))
    ((:: a (:: b (:: _ _)))
     (view-at t (+ (string-length a) (string-length b)) (just (string-length a))))))

(claim text-of (→ String String))
(define (text-of marked) (join (split marked "|")))

(claim view-of (→ String View))
(define (view-of marked) (view-of-parts (split marked "|") (text-of marked)))

; I ritocchi, sul testo: arrivano già dal fondo verso la testa, quindi gli scarti restano buoni.
(claim apply-to (→ (List Raw) String String))
(define (apply-to gs t)
  (match gs
    (nil t)
    ((:: (retouch from to new) rest)
     (apply-to rest (concat (substring t 0 from) (concat new (substring t to (string-length t))))))
    ((:: (message s) _) (concat "refused: " s))))

(claim run-on (→ Command String String))
(define (run-on c marked) (apply-to (execute c (view-of marked)) (text-of marked)))
