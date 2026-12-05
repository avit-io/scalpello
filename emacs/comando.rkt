#lang bottega
(require bottega/lib/text "posizione.rkt")
; La superficie dell'SDK: con che cosa si scrive un comando.
;
; Un comando è un dato: una lista di modifiche, e ogni modifica dice dove con un luogo che ha un
; nome (qui, inizio-riga, fine-regione…). Niente numeri e niente prove: a trovare i posti, a
; metterli in ordine e a controllare che le modifiche non si pestino pensa l'SDK, in questo modulo.
;
; Tutti i luoghi di un comando parlano del buffer com'era quando è stato osservato. Per questo le
; modifiche non si spostano l'una con l'altra: l'SDK le ordina dal fondo verso la testa, e il guscio
; le esegue così.

; --- ciò che il guscio osserva ---

; Quello che di un buffer serve sapere per trovare i luoghi. Lo riempie il guscio, da Emacs; i
; posti hanno un tipo che dipende dalla taglia, quindi una vista con il punto fuori dal testo non
; esiste.
(record Vista
  (taglia Nat)
  (punto (Pos taglia))
  (segno (Maybe (Pos taglia)))
  (riga (Regione taglia)))          ; la riga del punto, senza il suo a capo

; Dai numeri di Emacs (scarti da 0) a una vista. Non rifiuta mai: ogni numero è portato dentro.
(claim osserva (→ Nat Nat (Maybe Nat) Nat Nat Vista))
(define (osserva n punto segno riga-da riga-a)
  (vista n
         (entro n punto)
         (match segno
           (nothing nothing)
           ((just s) (just (entro n s))))
         (regione-fra n (entro n riga-da) (entro n riga-a))))

; --- i luoghi ---

(data Luogo
  (qui)                    ; il punto
  (in-testa)               ; l'inizio del buffer
  (in-fondo)               ; la fine
  (inizio-riga)            ; della riga del punto
  (fine-riga)
  (inizio-regione)         ; la regione va dal segno al punto: questi sono i suoi due capi, in ordine
  (fine-regione)
  (prima Nat Luogo)        ; k caratteri prima di un luogo; all'inizio del buffer ci si ferma
  (dopo Nat Luogo)         ; k caratteri dopo; alla fine ci si ferma
  ; Un luogo che l'SDK non conosce. Qui l'SDK chiede aiuto: vuole una posizione di quel buffer, cioè
  ; uno scarto e la prova che sta nel testo. Con (scelto (λ (v) TODO)) bottega mostra che cosa manca.
  (scelto (Π ((v Vista)) (Pos (Vista.taglia v)))))

; Dove sta un luogo in una vista. nothing solo se il luogo è un capo della regione e il segno manca.
(claim dove (Π ((v Vista) (l Luogo)) (Maybe (Pos (Vista.taglia v)))))
(define (dove v l)
  (match l
    (qui (just (Vista.punto v)))
    (in-testa (just (inizio (Vista.taglia v))))
    (in-fondo (just (fine (Vista.taglia v))))
    (inizio-riga (just (Regione.da (Vista.riga v))))
    (fine-riga (just (Regione.a (Vista.riga v))))
    (inizio-regione
     (match (Vista.segno v)
       (nothing nothing)
       ((just s) (just (Regione.da (regione-fra (Vista.taglia v) s (Vista.punto v)))))))
    (fine-regione
     (match (Vista.segno v)
       (nothing nothing)
       ((just s) (just (Regione.a (regione-fra (Vista.taglia v) s (Vista.punto v)))))))
    ((prima k m)
     (match (dove v m)
       (nothing nothing)
       ((just p) (just (indietro (Vista.taglia v) k p)))))
    ((dopo k m)
     (match (dove v m)
       (nothing nothing)
       ((just p) (just (avanti (Vista.taglia v) k p)))))
    ((scelto f) (just (f v)))))

; --- le modifiche, e i comandi ---

(data Modifica
  (inserisci-a Luogo String)
  (cancella-fra Luogo Luogo)               ; i due luoghi in qualunque ordine
  (sostituisci-fra Luogo Luogo String))

(claim Comando Type)
(define Comando (List Modifica))

; --- dal comando a ciò che il guscio esegue ---

; Un ritocco: un tratto del buffer osservato, e il testo che ne prende il posto. Inserire è
; ritoccare un tratto vuoto; cancellare è mettere al suo posto il testo vuoto.
(record (Ritocco (n Nat))
  (tratto (Regione n))
  (nuovo String))

(claim inizio-di (Π ((n Nat)) (→ (Ritocco n) Nat)))
(define (inizio-di n r) (Pos.scarto (Regione.da (Ritocco.tratto r))))
(claim fine-di (Π ((n Nat)) (→ (Ritocco n) Nat)))
(define (fine-di n r) (Pos.scarto (Regione.a (Ritocco.tratto r))))

(claim fra (Π ((v Vista) (l1 Luogo) (l2 Luogo) (s String)) (Maybe (Ritocco (Vista.taglia v)))))
(define (fra v l1 l2 s)
  (match (dove v l1)
    (nothing nothing)
    ((just p)
     (match (dove v l2)
       (nothing nothing)
       ((just q) (just (ritocco (regione-fra (Vista.taglia v) p q) s)))))))

(claim ritocco-di (Π ((v Vista) (m Modifica)) (Maybe (Ritocco (Vista.taglia v)))))
(define (ritocco-di v m)
  (match m
    ((inserisci-a l s) (fra v l l s))
    ((cancella-fra l1 l2) (fra v l1 l2 ""))
    ((sostituisci-fra l1 l2 s) (fra v l1 l2 s))))

; Tutti, o nessuno: se un luogo non si trova, il comando non si esegue a metà.
(claim e-poi (Π ((n Nat)) (→ (Maybe (Ritocco n)) (Maybe (List (Ritocco n))) (Maybe (List (Ritocco n))))))
(define (e-poi n r rs)
  (match* (r rs)
    (((just x) (just xs)) (just (:: x xs)))
    ((_ _) nothing)))

(claim ritocchi-di (Π ((v Vista) (ms (List Modifica))) (Maybe (List (Ritocco (Vista.taglia v))))))
(define (ritocchi-di v ms)
  (match ms
    (nil (just nil))
    ((:: m resto) (e-poi (Vista.taglia v) (ritocco-di v m) (ritocchi-di v resto)))))

; L'ordine in cui eseguire: dal fondo verso la testa, così un ritocco non sposta quelli che restano.
; x va prima di e se comincia più avanti; a pari inizio, prima chi toglie un tratto e poi chi
; inserisce, e fra due inserimenti nello stesso posto prima quello scritto dopo (così nel testo
; compaiono nell'ordine in cui sono scritti).
(claim va-prima? (Π ((n Nat)) (→ (Ritocco n) (Ritocco n) Bool)))
(define (va-prima? n x e)
  (or (<? (inizio-di n e) (inizio-di n x))
      (and (nat=? (inizio-di n e) (inizio-di n x))
           (≤? (fine-di n e) (fine-di n x)))))

(claim metti (Π ((n Nat)) (→ (Ritocco n) (List (Ritocco n)) (List (Ritocco n)))))
(define (metti n x rs)
  (match rs
    (nil (:: x nil))
    ((:: e resto) (if (va-prima? n x e) (:: x (:: e resto)) (:: e (metti n x resto))))))

(claim ordina (Π ((n Nat)) (→ (List (Ritocco n)) (List (Ritocco n)) (List (Ritocco n)))))
(define (ordina n fatti rs)
  (match rs
    (nil fatti)
    ((:: x resto) (ordina n (metti n x fatti) resto))))

; Nessun ritocco tocca il tratto di un altro: ognuno finisce prima che cominci quello eseguito
; prima di lui.
(claim separati-da? (Π ((n Nat)) (→ (Ritocco n) (List (Ritocco n)) Bool)))
(define (separati-da? n r rs)
  (match rs
    (nil true)
    ((:: s resto) (and (≤? (fine-di n s) (inizio-di n r)) (separati-da? n s resto)))))

(claim separati? (Π ((n Nat)) (→ (List (Ritocco n)) Bool)))
(define (separati? n rs)
  (match rs
    (nil true)
    ((:: r resto) (separati-da? n r resto))))

; Un piano: ritocchi nell'ordine di esecuzione, con la prova che non si pestano. Al guscio arrivano
; solo piani.
(record (Piano (n Nat))
  (ritocchi (List (Ritocco n)))
  (in-ordine (So (separati? n ritocchi))))

(claim pianifica (Π ((n Nat)) (→ (List (Ritocco n)) (Maybe (Piano n)))))
(define (pianifica n rs)
  (decidi (separati? n (ordina n nil rs))
          (λ (ok) (just (piano (ordina n nil rs) ok)))
          (λ (_) nothing)))

; Ciò che il guscio sa fare: ritoccare un tratto, dire una parola.
(data Grezza
  (ritocca Nat Nat String)
  (messaggio String))

(claim grezze (Π ((n Nat)) (→ (List (Ritocco n)) (List Grezza))))
(define (grezze n rs)
  (match rs
    (nil nil)
    ((:: r resto) (:: (ritocca (inizio-di n r) (fine-di n r) (Ritocco.nuovo r)) (grezze n resto)))))

; Il comando, su quella vista: i ritocchi da eseguire, o la ragione per cui non si può.
(claim esegui (→ Comando Vista (List Grezza)))
(define (esegui c v)
  (match (ritocchi-di v c)
    (nothing (:: (messaggio "manca il segno: non c'è una regione") nil))
    ((just rs)
     (match (pianifica (Vista.taglia v) rs)
       (nothing (:: (messaggio "due modifiche toccano lo stesso tratto") nil))
       ((just p) (grezze (Vista.taglia v) (Piano.ritocchi p)))))))
