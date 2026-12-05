#lang bottega
(require bottega/lib/text "position.rkt")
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
(record View
  (size Nat)
  (point (Pos size))
  (mark (Maybe (Pos size)))
  (line (Region size)))          ; la riga del punto, senza il suo a capo

; Dai numeri di Emacs (scarti da 0) a una vista. Non rifiuta mai: ogni numero è portato dentro.
(claim observe (→ Nat Nat (Maybe Nat) Nat Nat View))
(define (observe n point mark line-from line-to)
  (view n
         (within n point)
         (match mark
           (nothing nothing)
           ((just s) (just (within n s))))
         (region-between n (within n line-from) (within n line-to))))

; --- i luoghi ---

(data Place
  (here)                    ; il punto
  (at-top)               ; l'inizio del buffer
  (at-bottom)               ; la fine
  (line-start)            ; della riga del punto
  (line-end)
  (region-start)         ; la regione va dal segno al punto: questi sono i suoi due capi, in ordine
  (region-end)
  (before Nat Place)        ; k caratteri prima di un luogo; all'inizio del buffer ci si ferma
  (after Nat Place)         ; k caratteri dopo; alla fine ci si ferma
  ; Un luogo che l'SDK non conosce. Qui l'SDK chiede aiuto: vuole una posizione di quel buffer, cioè
  ; uno scarto e la prova che sta nel testo. Con (scelto (λ (v) TODO)) bottega mostra che cosa manca.
  (chosen (Π ((v View)) (Pos (View.size v)))))

; Dove sta un luogo in una vista. nothing solo se il luogo è un capo della regione e il segno manca.
(claim locate (Π ((v View) (l Place)) (Maybe (Pos (View.size v)))))
(define (locate v l)
  (match l
    (here (just (View.point v)))
    (at-top (just (at-start (View.size v))))
    (at-bottom (just (at-end (View.size v))))
    (line-start (just (Region.from (View.line v))))
    (line-end (just (Region.to (View.line v))))
    (region-start
     (match (View.mark v)
       (nothing nothing)
       ((just s) (just (Region.from (region-between (View.size v) s (View.point v)))))))
    (region-end
     (match (View.mark v)
       (nothing nothing)
       ((just s) (just (Region.to (region-between (View.size v) s (View.point v)))))))
    ((before k m)
     (match (locate v m)
       (nothing nothing)
       ((just p) (just (backward (View.size v) k p)))))
    ((after k m)
     (match (locate v m)
       (nothing nothing)
       ((just p) (just (forward (View.size v) k p)))))
    ((chosen f) (just (f v)))))

; --- le modifiche, e i comandi ---

(data Edit
  (insert-at Place String)
  (delete-between Place Place)               ; i due luoghi in qualunque ordine
  (replace-between Place Place String))

(claim Command Type)
(define Command (List Edit))

; --- dal comando a ciò che il guscio esegue ---

; Un ritocco: un tratto del buffer osservato, e il testo che ne prende il posto. Inserire è
; ritoccare un tratto vuoto; cancellare è mettere al suo posto il testo vuoto.
(record (Touch (n Nat))
  (span (Region n))
  (new String))

(claim start-of (Π ((n Nat)) (→ (Touch n) Nat)))
(define (start-of n r) (Pos.offset (Region.from (Touch.span r))))
(claim end-of (Π ((n Nat)) (→ (Touch n) Nat)))
(define (end-of n r) (Pos.offset (Region.to (Touch.span r))))

(claim between (Π ((v View) (l1 Place) (l2 Place) (s String)) (Maybe (Touch (View.size v)))))
(define (between v l1 l2 s)
  (match (locate v l1)
    (nothing nothing)
    ((just p)
     (match (locate v l2)
       (nothing nothing)
       ((just q) (just (touch (region-between (View.size v) p q) s)))))))

(claim touch-of (Π ((v View) (m Edit)) (Maybe (Touch (View.size v)))))
(define (touch-of v m)
  (match m
    ((insert-at l s) (between v l l s))
    ((delete-between l1 l2) (between v l1 l2 ""))
    ((replace-between l1 l2 s) (between v l1 l2 s))))

; Tutti, o nessuno: se un luogo non si trova, il comando non si esegue a metà.
(claim and-then (Π ((n Nat)) (→ (Maybe (Touch n)) (Maybe (List (Touch n))) (Maybe (List (Touch n))))))
(define (and-then n r rs)
  (match* (r rs)
    (((just x) (just xs)) (just (:: x xs)))
    ((_ _) nothing)))

(claim touches-of (Π ((v View) (ms (List Edit))) (Maybe (List (Touch (View.size v))))))
(define (touches-of v ms)
  (match ms
    (nil (just nil))
    ((:: m rest) (and-then (View.size v) (touch-of v m) (touches-of v rest)))))

; L'ordine in cui eseguire: dal fondo verso la testa, così un ritocco non sposta quelli che restano.
; x va prima di e se comincia più avanti; a pari inizio, prima chi toglie un tratto e poi chi
; inserisce, e fra due inserimenti nello stesso posto prima quello scritto dopo (così nel testo
; compaiono nell'ordine in cui sono scritti).
(claim goes-first? (Π ((n Nat)) (→ (Touch n) (Touch n) Bool)))
(define (goes-first? n x e)
  (or (<? (start-of n e) (start-of n x))
      (and (nat=? (start-of n e) (start-of n x))
           (≤? (end-of n e) (end-of n x)))))

(claim insert-touch (Π ((n Nat)) (→ (Touch n) (List (Touch n)) (List (Touch n)))))
(define (insert-touch n x rs)
  (match rs
    (nil (:: x nil))
    ((:: e rest) (if (goes-first? n x e) (:: x (:: e rest)) (:: e (insert-touch n x rest))))))

(claim sort-touches (Π ((n Nat)) (→ (List (Touch n)) (List (Touch n)) (List (Touch n)))))
(define (sort-touches n so-far rs)
  (match rs
    (nil so-far)
    ((:: x rest) (sort-touches n (insert-touch n x so-far) rest))))

; Nessun ritocco tocca il tratto di un altro: ognuno finisce prima che cominci quello eseguito
; prima di lui.
(claim apart-from? (Π ((n Nat)) (→ (Touch n) (List (Touch n)) Bool)))
(define (apart-from? n r rs)
  (match rs
    (nil true)
    ((:: s rest) (and (≤? (end-of n s) (start-of n r)) (apart-from? n s rest)))))

(claim apart? (Π ((n Nat)) (→ (List (Touch n)) Bool)))
(define (apart? n rs)
  (match rs
    (nil true)
    ((:: r rest) (apart-from? n r rest))))

; Un piano: ritocchi nell'ordine di esecuzione, con la prova che non si pestano. Al guscio arrivano
; solo piani.
(record (Plan (n Nat))
  (touches (List (Touch n)))
  (in-order (So (apart? n touches))))

(claim make-plan (Π ((n Nat)) (→ (List (Touch n)) (Maybe (Plan n)))))
(define (make-plan n rs)
  (decide (apart? n (sort-touches n nil rs))
          (λ (ok) (just (plan (sort-touches n nil rs) ok)))
          (λ (_) nothing)))

; Ciò che il guscio sa fare: ritoccare un tratto, dire una parola.
(data Raw
  (retouch Nat Nat String)
  (message String))

(claim raws (Π ((n Nat)) (→ (List (Touch n)) (List Raw))))
(define (raws n rs)
  (match rs
    (nil nil)
    ((:: r rest) (:: (retouch (start-of n r) (end-of n r) (Touch.new r)) (raws n rest)))))

; Il comando, su quella vista: i ritocchi da eseguire, o la ragione per cui non si può.
(claim execute (→ Command View (List Raw)))
(define (execute c v)
  (match (touches-of v c)
    (nothing (:: (message "no mark: there is no region") nil))
    ((just rs)
     (match (make-plan (View.size v) rs)
       (nothing (:: (message "two edits touch the same span") nil))
       ((just p) (raws (View.size v) (Plan.touches p)))))))
