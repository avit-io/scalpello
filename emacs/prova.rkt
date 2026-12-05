#lang bottega
(require bottega/lib/text "posizione.rkt" "comando.rkt")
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

(claim unisci (→ (List String) String))
(define (unisci ps)
  (match ps
    (nil "")
    ((:: p resto) (concat p (unisci resto)))))

(claim primo (→ (List String) String))
(define (primo ps)
  (match ps
    (nil "")
    ((:: p _) p)))

(claim ultimo (→ (List String) String))
(define (ultimo ps)
  (match ps
    (nil "")
    ((:: p nil) p)
    ((:: _ resto) (ultimo resto))))

; La vista di un testo con il punto a p: la riga del punto si trova cercando gli a capo intorno.
(claim vista-a (→ String Nat (Maybe Nat) Vista))
(define (vista-a t p segno)
  (osserva (string-length t)
           p
           segno
           (∸ p (string-length (ultimo (split (substring t 0 p) "\n"))))
           (+ p (string-length (primo (split (substring t p (string-length t)) "\n"))))))

; Dai pezzi fra i | alla vista: nessun | il punto è in testa, uno è il punto, due sono segno e punto.
(claim vista-dei-pezzi (→ (List String) String Vista))
(define (vista-dei-pezzi ps t)
  (match ps
    (nil (vista-a t 0 nothing))
    ((:: _ nil) (vista-a t 0 nothing))
    ((:: a (:: _ nil)) (vista-a t (string-length a) nothing))
    ((:: a (:: b (:: _ _)))
     (vista-a t (+ (string-length a) (string-length b)) (just (string-length a))))))

(claim testo-di (→ String String))
(define (testo-di segnato) (unisci (split segnato "|")))

(claim vista-di (→ String Vista))
(define (vista-di segnato) (vista-dei-pezzi (split segnato "|") (testo-di segnato)))

; I ritocchi, sul testo: arrivano già dal fondo verso la testa, quindi gli scarti restano buoni.
(claim applica (→ (List Grezza) String String))
(define (applica gs t)
  (match gs
    (nil t)
    ((:: (ritocca da a nuovo) resto)
     (applica resto (concat (substring t 0 da) (concat nuovo (substring t a (string-length t))))))
    ((:: (messaggio s) _) (concat "rifiutato: " s))))

(claim prova (→ Comando String String))
(define (prova c segnato) (applica (esegui c (vista-di segnato)) (testo-di segnato)))
