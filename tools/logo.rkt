#lang racket/base
;; Il logo, a puntini come quello di bottega. Un blocco di marmo su un pavimento in prospettiva;
;; dalla faccia del blocco affiora la sfera di bottega, ancora mezza dentro la pietra, come i
;; Prigioni di Michelangelo: la scultura «per forza di levare». Davanti, posato a terra, lo
;; scalpello che la sta liberando.
;;
;;   racket tools/logo.rkt > logo.svg                   l'immagine, nera su bianco
;;   racket tools/logo.rkt pagina > doc/logo.svg        per il sito: inchiostro di Ocra, senza fondo
;;   racket tools/logo.rkt png logo.png                 un'anteprima raster
;;
;; Deterministico: lo stesso seme, gli stessi punti.

(require racket/math racket/list)

(define lato 400)

;; Il punto di fuga sull'orizzonte: tutto ciò che si allontana va lì.
(define fx 300) (define orizzonte 30)

;; --- il blocco ---------------------------------------------------------------------------------
;; La faccia davanti è un rettangolo; la faccia di sopra si ottiene spingendo il bordo alto verso
;; il punto di fuga.
(define sx 50) (define dx 240) (define alto 125) (define basso 280)
(define profondità 0.3)                                     ; quanto il blocco va indietro
(define (verso-fuga x y t) (values (+ x (* (- fx x) t)) (+ y (* (- orizzonte y) t))))
(define-values (sx-dietro alto-dietro) (verso-fuga sx alto profondità))
(define-values (dx-dietro _a) (verso-fuga dx alto profondità))

(define (sulla-faccia-davanti? x y) (and (<= sx x dx) (<= alto y basso)))
(define (sulla-faccia-di-lato? x y)            ; a destra, verso il punto di fuga
  (and (<= dx x dx-dietro)
       (let* ([t (/ (- x dx) (- dx-dietro dx))]
              [su (+ alto (* t (- alto-dietro alto)))]
              [giù (+ basso (* t (- (+ basso (* (- orizzonte basso) profondità)) basso)))])
         (<= su y giù))))
(define (sulla-faccia-sopra? x y)
  (and (<= alto-dietro y alto)
       (let* ([t (/ (- alto y) (- alto alto-dietro))]          ; 0 sul bordo davanti, 1 dietro
              [s (+ sx (* t (- sx-dietro sx)))]
              [d (+ dx (* t (- dx-dietro dx)))])
         (<= s x d))))

;; --- la sfera che affiora ------------------------------------------------------------------------
(define cx 145) (define cy 203) (define r 54)
(define luce (let* ([v '(-0.55 -0.65 0.52)] [n (sqrt (apply + (map sqr v)))]) (map (λ (x) (/ x n)) v)))

(define (sfera x y)                                          ; scurezza sulla sfera, o #f fuori
  (define ux (/ (- x cx) r)) (define uy (/ (- y cy) r))
  (define d2 (+ (sqr ux) (sqr uy)))
  (and (< d2 1)
       (let* ([nz (sqrt (- 1 d2))]
              [lit (max 0 (+ (* ux (car luce)) (* uy (cadr luce)) (* nz (caddr luce))))]
              [riflesso (* 0.25 (expt (sqrt d2) 6) (max 0 (+ ux uy)))])
         (max 0 (min 1 (- (* 0.95 (- 1 lit)) riflesso))))))

;; Intorno alla sfera il marmo è scavato: un anello in ombra, più scuro in basso a destra,
;; dove la luce non entra, e rotto ai bordi come il lavoro della subbia.
(define (scavo x y)
  (define d (sqrt (+ (sqr (- x cx)) (sqr (- y cy)))))
  (define angolo (atan (- y cy) (- x cx)))
  (define bordo (+ (* r 1.32) (* 4 (sin (* 7 angolo))) (* 2.5 (sin (* 17 angolo)))))
  (and (< r d bordo)
       (let ([verso-ombra (/ (+ 1 (sin (+ angolo (/ pi 4)))) 2)])
         (+ 0.5 (* 0.4 verso-ombra)))))

;; --- lo scalpello, posato a terra ----------------------------------------------------------------
;; Un'asta lungo la retta da `testa' a `punta': la testa ribattuta dal mazzuolo, il fusto, e in
;; fondo il tagliente, affilato e lucido.
(define testa '(66 . 362)) (define punta '(296 . 318))
(define asse (let* ([ax (- (car punta) (car testa))] [ay (- (cdr punta) (cdr testa))]
                    [n (sqrt (+ (sqr ax) (sqr ay)))])
               (list ax ay n)))

(define (scalpello x y [scarto-x 0] [scarto-y 0])
  (define-values (ax ay n) (apply values asse))
  (define px (- x (car testa) scarto-x)) (define py (- y (cdr testa) scarto-y))
  (define u (/ (+ (* px ax) (* py ay)) n))                   ; lungo l'asse
  (define v (/ (- (* py ax) (* px ay)) n))                   ; di traverso
  (define mezzo                                              ; mezza larghezza alla posizione u
    (cond [(< u 0) #f]
          [(< u 12) 7.5]                                     ; la testa, allargata dai colpi
          [(< u (* 0.8 n)) 5.5]                              ; il fusto
          [(< u n) (+ 0.8 (* 4.7 (/ (- n u) (* 0.2 n))))]    ; il tagliente si assottiglia
          [else #f]))
  (and mezzo (< (abs v) mezzo)
       (cond [(>= u (* 0.8 n)) (if (< v 0) 0.15 0.5)]       ; il tagliente: acciaio lucido
             [(< v -2.5) 0.45]                               ; il filo di luce sul fusto
             [else 0.95])))

;; --- il pavimento ----------------------------------------------------------------------------------
;; Mattonelle quadrate in prospettiva centrale, la costruzione legittima di Alberti, come in
;; bottega; lontano sbiadiscono prima di diventare più piccole dei puntini.
(define occhio 60) (define mattonella 24) (define mezza-larghezza 4)
(define (pavimento x y)
  (cond
    [(<= y orizzonte) 0]
    [else
     (define distanza (/ (* occhio 400) (- y orizzonte)))
     (define di-lato (/ (* (- x fx) distanza) 400))
     (define scura? (odd? (+ (exact-floor (/ di-lato mattonella)) (exact-floor (/ distanza mattonella)))))
     (define sfuma (max 0 (min 1 (/ (- y 225) 80))))          ; lontano si perde nella luce
     (if (< (abs di-lato) (* mezza-larghezza mattonella))
         (* sfuma (if scura? 0.5 0.02))
         0)]))

;; L'ombra del blocco: la luce viene da sinistra in alto, l'ombra va a destra sul pavimento.
(define (ombra-blocco x y)
  (define ex (/ (- x (+ dx 45)) 70)) (define ey (/ (- y (- basso 8)) 16))
  (define s (+ (sqr ex) (sqr ey)))
  (if (< s 1) (* 0.9 (expt (- 1 s) 0.5)) 0))

;; --- la scena: chi sta davanti copre chi sta dietro --------------------------------------------
(define (scurezza x y)
  (cond
    [(scalpello x y) => values]
    [(scalpello x y -3 5) (max 0.55 (pavimento x y))]        ; l'ombra dello scalpello
    [(sulla-faccia-davanti? x y)
     (or (sfera x y) (scavo x y) 0.26)]                       ; il marmo in luce, appena velato
    [(sulla-faccia-sopra? x y) 0.11]                         ; la faccia di sopra prende tutta la luce
    [(sulla-faccia-di-lato? x y) 0.62]                       ; quella di lato è in ombra
    [else (max (ombra-blocco x y) (pavimento x y))]))

;; --- i puntini -------------------------------------------------------------------------------------
;; Candidati in ordine casuale, tenuti con probabilità pari alla scurezza, mai troppo vicini.
(define (punteggia n)
  (random-seed 1501)                                         ; Michelangelo comincia il David
  (define cella 11)
  (define griglia (make-hash))
  (define (chiave x y) (cons (quotient (exact-floor x) cella) (quotient (exact-floor y) cella)))
  (define (vicino? x y distanza)                             ; più scuro, più vicini: da 1.8 a 10.8
    (for*/or ([i (in-range -1 2)] [j (in-range -1 2)])
      (for/or ([p (hash-ref griglia (cons (+ (quotient (exact-floor x) cella) i)
                                          (+ (quotient (exact-floor y) cella) j)) '())])
        (< (+ (sqr (- x (car p))) (sqr (- y (cdr p)))) (sqr distanza)))))
  (for/fold ([punti '()]) ([_ n])
    (define x (* lato (random))) (define y (* lato (random)))
    (define d (scurezza x y))
    (cond [(and (< (random) (expt d 0.8)) (not (vicino? x y (+ 1.8 (* 9 (expt (- 1 d) 1.5))))))
           (hash-update! griglia (chiave x y) (λ (l) (cons (cons x y) l)) '())
           (cons (cons x y) punti)]
          [else punti])))

(define (svg punti #:fondo [fondo "#fff"] #:inchiostro [inchiostro "#111"])
  (printf "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 ~a ~a\" width=\"~a\" height=\"~a\">\n" lato lato lato lato)
  (when fondo (printf "<rect width=\"100%\" height=\"100%\" fill=\"~a\"/>\n" fondo))
  (printf "<g fill=\"~a\">\n" inchiostro)
  (for ([p (reverse punti)])
    (printf "<circle cx=\"~a\" cy=\"~a\" r=\"1.3\"/>\n"
            (/ (round (* 10 (car p))) 10) (/ (round (* 10 (cdr p))) 10)))
  (printf "</g>\n</svg>\n"))

(define (png punti file)
  (define bm ((dynamic-require 'racket/draw 'make-bitmap) lato lato))
  (define dc (new (dynamic-require 'racket/draw 'bitmap-dc%) [bitmap bm]))
  (send dc set-background "white") (send dc clear)
  (send dc set-pen "black" 0 'transparent) (send dc set-brush "#111111" 'solid)
  (for ([p punti]) (send dc draw-ellipse (- (car p) 1.3) (- (cdr p) 1.3) 2.6 2.6))
  (send bm save-file file 'png))

(require racket/class)

(module+ main
  (define punti (punteggia 400000))
  (define argomenti (current-command-line-arguments))
  (cond [(and (= (vector-length argomenti) 2) (equal? (vector-ref argomenti 0) "png"))
         (png punti (vector-ref argomenti 1))]
        [(and (= (vector-length argomenti) 1) (equal? (vector-ref argomenti 0) "pagina"))
         (svg punti #:fondo #f #:inchiostro "#15130f")]   ; ink di Ocra chiara: sull'intonaco
        [else (svg punti)]))
