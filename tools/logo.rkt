#lang racket/base
;; The logo, stippled like bottega's. A block of marble on a floor in perspective; out of the face
;; of the block emerges bottega's sphere, still half inside the stone, like Michelangelo's
;; Prisoners: sculpture «per forza di levare», by taking away. In front, laid on the ground, the
;; chisel that is freeing it.
;;
;;   racket tools/logo.rkt > logo.svg                 the image, black on white
;;   racket tools/logo.rkt page > doc/logo.svg        for the site: Ocra's ink, no background
;;   racket tools/logo.rkt png logo.png               a raster preview
;;
;; Deterministic: the same seed, the same dots.

(require racket/math racket/list)

(define side 400)

;; The vanishing point on the horizon: everything that recedes goes there.
(define fx 300) (define horizon 30)

;; --- the block ---------------------------------------------------------------------------------
;; The front face is a rectangle; the top face comes from pushing the upper edge towards the
;; vanishing point.
(define left 50) (define right 240) (define top 125) (define bottom 280)
(define depth 0.3)                                          ; how far back the block goes
(define (towards-vanishing x y t) (values (+ x (* (- fx x) t)) (+ y (* (- horizon y) t))))
(define-values (left-back top-back) (towards-vanishing left top depth))
(define-values (right-back _a) (towards-vanishing right top depth))

(define (on-front-face? x y) (and (<= left x right) (<= top y bottom)))
(define (on-side-face? x y)                    ; on the right, towards the vanishing point
  (and (<= right x right-back)
       (let* ([t (/ (- x right) (- right-back right))]
              [up (+ top (* t (- top-back top)))]
              [down (+ bottom (* t (- (+ bottom (* (- horizon bottom) depth)) bottom)))])
         (<= up y down))))
(define (on-top-face? x y)
  (and (<= top-back y top)
       (let* ([t (/ (- top y) (- top top-back))]               ; 0 on the front edge, 1 at the back
              [l (+ left (* t (- left-back left)))]
              [r (+ right (* t (- right-back right)))])
         (<= l x r))))

;; --- the emerging sphere -------------------------------------------------------------------------
(define cx 145) (define cy 203) (define r 54)
(define light (let* ([v '(-0.55 -0.65 0.52)] [n (sqrt (apply + (map sqr v)))]) (map (λ (x) (/ x n)) v)))

(define (sphere x y)                                         ; darkness on the sphere, or #f outside
  (define ux (/ (- x cx) r)) (define uy (/ (- y cy) r))
  (define d2 (+ (sqr ux) (sqr uy)))
  (and (< d2 1)
       (let* ([nz (sqrt (- 1 d2))]
              [lit (max 0 (+ (* ux (car light)) (* uy (cadr light)) (* nz (caddr light))))]
              [glint (* 0.25 (expt (sqrt d2) 6) (max 0 (+ ux uy)))])
         (max 0 (min 1 (- (* 0.95 (- 1 lit)) glint))))))

;; Around the sphere the marble is carved out: a ring in shadow, darker at the lower right, where
;; the light does not enter, and broken at the edges like the work of the point chisel.
(define (hollow x y)
  (define d (sqrt (+ (sqr (- x cx)) (sqr (- y cy)))))
  (define angle (atan (- y cy) (- x cx)))
  (define edge (+ (* r 1.32) (* 4 (sin (* 7 angle))) (* 2.5 (sin (* 17 angle)))))
  (and (< r d edge)
       (let ([towards-shadow (/ (+ 1 (sin (+ angle (/ pi 4)))) 2)])
         (+ 0.5 (* 0.4 towards-shadow)))))

;; --- the chisel, laid on the ground --------------------------------------------------------------
;; A rod along the line from `head' to `tip': the head flattened by the mallet, the shaft, and at
;; the end the cutting edge, sharp and bright.
(define head '(66 . 362)) (define tip '(296 . 318))
(define axis (let* ([ax (- (car tip) (car head))] [ay (- (cdr tip) (cdr head))]
                    [n (sqrt (+ (sqr ax) (sqr ay)))])
               (list ax ay n)))

(define (chisel x y [offset-x 0] [offset-y 0])
  (define-values (ax ay n) (apply values axis))
  (define px (- x (car head) offset-x)) (define py (- y (cdr head) offset-y))
  (define u (/ (+ (* px ax) (* py ay)) n))                   ; along the axis
  (define v (/ (- (* py ax) (* px ay)) n))                   ; across it
  (define half                                               ; half the width at position u
    (cond [(< u 0) #f]
          [(< u 12) 7.5]                                     ; the head, widened by the blows
          [(< u (* 0.8 n)) 5.5]                              ; the shaft
          [(< u n) (+ 0.8 (* 4.7 (/ (- n u) (* 0.2 n))))]    ; the cutting edge tapers
          [else #f]))
  (and half (< (abs v) half)
       (cond [(>= u (* 0.8 n)) (if (< v 0) 0.15 0.5)]       ; the cutting edge: bright steel
             [(< v -2.5) 0.45]                               ; the line of light on the shaft
             [else 0.95])))

;; --- the floor -------------------------------------------------------------------------------------
;; Square tiles in central perspective, Alberti's costruzione legittima, as in bottega; far away
;; they fade before they become smaller than the dots.
(define eye 60) (define tile 24) (define half-width 4)
(define (floor-tiles x y)
  (cond
    [(<= y horizon) 0]
    [else
     (define distance (/ (* eye 400) (- y horizon)))
     (define sideways (/ (* (- x fx) distance) 400))
     (define dark? (odd? (+ (exact-floor (/ sideways tile)) (exact-floor (/ distance tile)))))
     (define fade (max 0 (min 1 (/ (- y 225) 80))))           ; far away it is lost in the light
     (if (< (abs sideways) (* half-width tile))
         (* fade (if dark? 0.5 0.02))
         0)]))

;; The shadow of the block: the light comes from the upper left, the shadow falls to the right on
;; the floor.
(define (block-shadow x y)
  (define ex (/ (- x (+ right 45)) 70)) (define ey (/ (- y (- bottom 8)) 16))
  (define s (+ (sqr ex) (sqr ey)))
  (if (< s 1) (* 0.9 (expt (- 1 s) 0.5)) 0))

;; --- the scene: what stands in front covers what stands behind ---------------------------------
(define (darkness x y)
  (cond
    [(chisel x y) => values]
    [(chisel x y -3 5) (max 0.55 (floor-tiles x y))]         ; the shadow of the chisel
    [(on-front-face? x y)
     (or (sphere x y) (hollow x y) 0.26)]                     ; the marble in light, barely veiled
    [(on-top-face? x y) 0.11]                                ; the top face takes all the light
    [(on-side-face? x y) 0.62]                               ; the side face is in shadow
    [else (max (block-shadow x y) (floor-tiles x y))]))

;; --- the dots --------------------------------------------------------------------------------------
;; Candidates in random order, kept with probability equal to the darkness, never too close.
(define (stipple n)
  (random-seed 1501)                                         ; Michelangelo begins the David
  (define cell 11)
  (define grid (make-hash))
  (define (key x y) (cons (quotient (exact-floor x) cell) (quotient (exact-floor y) cell)))
  (define (near? x y distance)                               ; darker, closer: from 1.8 to 10.8
    (for*/or ([i (in-range -1 2)] [j (in-range -1 2)])
      (for/or ([p (hash-ref grid (cons (+ (quotient (exact-floor x) cell) i)
                                       (+ (quotient (exact-floor y) cell) j)) '())])
        (< (+ (sqr (- x (car p))) (sqr (- y (cdr p)))) (sqr distance)))))
  (for/fold ([dots '()]) ([_ n])
    (define x (* side (random))) (define y (* side (random)))
    (define d (darkness x y))
    (cond [(and (< (random) (expt d 0.8)) (not (near? x y (+ 1.8 (* 9 (expt (- 1 d) 1.5))))))
           (hash-update! grid (key x y) (λ (l) (cons (cons x y) l)) '())
           (cons (cons x y) dots)]
          [else dots])))

(define (svg dots #:background [background "#fff"] #:ink [ink "#111"])
  (printf "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 ~a ~a\" width=\"~a\" height=\"~a\">\n" side side side side)
  (when background (printf "<rect width=\"100%\" height=\"100%\" fill=\"~a\"/>\n" background))
  (printf "<g fill=\"~a\">\n" ink)
  (for ([p (reverse dots)])
    (printf "<circle cx=\"~a\" cy=\"~a\" r=\"1.3\"/>\n"
            (/ (round (* 10 (car p))) 10) (/ (round (* 10 (cdr p))) 10)))
  (printf "</g>\n</svg>\n"))

(define (png dots file)
  (define bm ((dynamic-require 'racket/draw 'make-bitmap) side side))
  (define dc (new (dynamic-require 'racket/draw 'bitmap-dc%) [bitmap bm]))
  (send dc set-background "white") (send dc clear)
  (send dc set-pen "black" 0 'transparent) (send dc set-brush "#111111" 'solid)
  (for ([p dots]) (send dc draw-ellipse (- (car p) 1.3) (- (cdr p) 1.3) 2.6 2.6))
  (send bm save-file file 'png))

(require racket/class)

(module+ main
  (define dots (stipple 400000))
  (define arguments (current-command-line-arguments))
  (cond [(and (= (vector-length arguments) 2) (equal? (vector-ref arguments 0) "png"))
         (png dots (vector-ref arguments 1))]
        [(and (= (vector-length arguments) 1) (equal? (vector-ref arguments 0) "page"))
         (svg dots #:background #f #:ink "#15130f")]   ; the ink of light Ocra: on the plaster
        [else (svg dots)]))
