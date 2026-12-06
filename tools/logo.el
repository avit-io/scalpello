;;; logo.el --- Scalpello's logo  -*- lexical-binding: t; -*-

;; The logo, stippled like bottega's. A block of marble on a floor in perspective; out of the face
;; of the block emerges bottega's sphere, still half inside the stone, like Michelangelo's
;; Prisoners: sculpture «per forza di levare», by taking away. In front, laid on the ground, the
;; chisel that is freeing it.
;;
;;   emacs --batch -l tools/logo.el > logo.svg             the image, black on white
;;   emacs --batch -l tools/logo.el page > doc/logo.svg    for the site: Ocra's ink, no background
;;   rsvg-convert logo.svg -o logo.png                     a raster preview
;;
;; Deterministic: the same seed, the same dots. The dots are those the Racket program drew: the
;; generator is Racket's (MRG32k3a), started where Racket's (random-seed 1501) left it.

;;; Code:

;;;; The generator

(defun logo--generator (racket-state)
  "A generator from RACKET-STATE, the vector of `pseudo-random-generator->vector'."
  (let ((v racket-state))
    ;; Racket lists the newest first: x12 x11 x10 x22 x21 x20
    (vector (aref v 2) (aref v 1) (aref v 0) (aref v 5) (aref v 4) (aref v 3))))

(defun logo--random (s)
  "The next number of S in (0, 1), as Racket's (random) gives it."
  (let ((p1 (mod (- (* 1403580 (aref s 1)) (* 810728 (aref s 0))) 4294967087))
        (p2 (mod (- (* 527612 (aref s 5)) (* 1370589 (aref s 3))) 4294944443)))
    (aset s 0 (aref s 1)) (aset s 1 (aref s 2)) (aset s 2 p1)
    (aset s 3 (aref s 4)) (aset s 4 (aref s 5)) (aset s 5 p2)
    (* (float (1+ (if (> p1 p2) (- p1 p2) (+ (- p1 p2) 4294967087)))) (/ 1.0 4294967088))))

(defun logo--sqr (x) (* x x))

(defconst logo-side 400)

;; The vanishing point on the horizon: everything that recedes goes there.
(defconst logo-fx 300) (defconst logo-horizon 30)

;;;; The block
;; The front face is a rectangle; the top face comes from pushing the upper edge towards the
;; vanishing point.

(defconst logo-left 50) (defconst logo-right 240) (defconst logo-top 125) (defconst logo-bottom 280)
(defconst logo-depth 0.3)                                   ; how far back the block goes
(defun logo--towards-vanishing (x y tt)
  (cons (+ x (* (- logo-fx x) tt)) (+ y (* (- logo-horizon y) tt))))
(defconst logo-left-back (car (logo--towards-vanishing logo-left logo-top logo-depth)))
(defconst logo-top-back (cdr (logo--towards-vanishing logo-left logo-top logo-depth)))
(defconst logo-right-back (car (logo--towards-vanishing logo-right logo-top logo-depth)))

(defun logo--on-front-face (x y)
  (and (<= logo-left x logo-right) (<= logo-top y logo-bottom)))

(defun logo--on-side-face (x y)                 ; on the right, towards the vanishing point
  (and (<= logo-right x logo-right-back)
       (let* ((tt (/ (- x logo-right) (- logo-right-back logo-right)))
              (up (+ logo-top (* tt (- logo-top-back logo-top))))
              (down (+ logo-bottom
                       (* tt (- (+ logo-bottom (* (- logo-horizon logo-bottom) logo-depth)) logo-bottom)))))
         (<= up y down))))

(defun logo--on-top-face (x y)
  (and (<= logo-top-back y logo-top)
       (let* ((tt (/ (- logo-top y) (- logo-top logo-top-back)))   ; 0 on the front edge, 1 at the back
              (l (+ logo-left (* tt (- logo-left-back logo-left))))
              (r (+ logo-right (* tt (- logo-right-back logo-right)))))
         (<= l x r))))

;;;; The emerging sphere

(defconst logo-cx 145) (defconst logo-cy 203) (defconst logo-r 54)
(defconst logo-light
  (let* ((v '(-0.55 -0.65 0.52)) (n (sqrt (apply #'+ (mapcar #'logo--sqr v)))))
    (mapcar (lambda (x) (/ x n)) v)))

(defun logo--sphere (x y)                                    ; darkness on the sphere, or nil outside
  (let* ((ux (/ (- x logo-cx) logo-r)) (uy (/ (- y logo-cy) logo-r))
         (d2 (+ (logo--sqr ux) (logo--sqr uy))))
    (and (< d2 1)
         (let* ((nz (sqrt (- 1 d2)))
                (lit (max 0 (+ (* ux (nth 0 logo-light)) (* uy (nth 1 logo-light)) (* nz (nth 2 logo-light)))))
                (glint (* 0.25 (expt (sqrt d2) 6) (max 0 (+ ux uy)))))
           (max 0 (min 1 (- (* 0.95 (- 1 lit)) glint)))))))

;; Around the sphere the marble is carved out: a ring in shadow, darker at the lower right, where
;; the light does not enter, and broken at the edges like the work of the point chisel.
(defun logo--hollow (x y)
  (let* ((d (sqrt (+ (logo--sqr (- x logo-cx)) (logo--sqr (- y logo-cy)))))
         (angle (atan (- y logo-cy) (- x logo-cx)))
         (edge (+ (* logo-r 1.32) (* 4 (sin (* 7 angle))) (* 2.5 (sin (* 17 angle))))))
    (and (< logo-r d edge)
         (let ((towards-shadow (/ (+ 1 (sin (+ angle (/ float-pi 4)))) 2)))
           (+ 0.5 (* 0.4 towards-shadow))))))

;;;; The chisel, laid on the ground
;; A rod along the line from `head' to `tip': the head flattened by the mallet, the shaft, and at
;; the end the cutting edge, sharp and bright.

(defconst logo-head '(66 . 362)) (defconst logo-tip '(296 . 318))
(defconst logo-axis
  (let* ((ax (- (car logo-tip) (car logo-head))) (ay (- (cdr logo-tip) (cdr logo-head)))
         (n (sqrt (+ (logo--sqr ax) (logo--sqr ay)))))
    (list ax ay n)))

(defun logo--chisel (x y &optional offset-x offset-y)
  (let* ((ax (nth 0 logo-axis)) (ay (nth 1 logo-axis)) (n (nth 2 logo-axis))
         (px (- x (car logo-head) (or offset-x 0))) (py (- y (cdr logo-head) (or offset-y 0)))
         (u (/ (+ (* px ax) (* py ay)) n))                    ; along the axis
         (v (/ (- (* py ax) (* px ay)) n))                    ; across it
         (half                                                ; half the width at position u
          (cond ((< u 0) nil)
                ((< u 12) 7.5)                                ; the head, widened by the blows
                ((< u (* 0.8 n)) 5.5)                         ; the shaft
                ((< u n) (+ 0.8 (* 4.7 (/ (- n u) (* 0.2 n))))) ; the cutting edge tapers
                (t nil))))
    (and half (< (abs v) half)
         (cond ((>= u (* 0.8 n)) (if (< v 0) 0.15 0.5))      ; the cutting edge: bright steel
               ((< v -2.5) 0.45)                              ; the line of light on the shaft
               (t 0.95)))))

;;;; The floor
;; Square tiles in central perspective, Alberti's costruzione legittima, as in bottega; far away
;; they fade before they become smaller than the dots.

(defconst logo-eye 60) (defconst logo-tile 24) (defconst logo-half-width 4)

(defun logo--floor-tiles (x y)
  (if (<= y logo-horizon)
      0
    (let* ((distance (/ (* logo-eye 400) (- y logo-horizon)))
           (sideways (/ (* (- x logo-fx) distance) 400))
           (dark (= 1 (logand 1 (+ (floor (/ sideways logo-tile)) (floor (/ distance logo-tile))))))
           (fade (max 0 (min 1 (/ (- y 225) 80)))))          ; far away it is lost in the light
      (if (< (abs sideways) (* logo-half-width logo-tile))
          (* fade (if dark 0.5 0.02))
        0))))

;; The shadow of the block: the light comes from the upper left, the shadow falls to the right on
;; the floor.
(defun logo--block-shadow (x y)
  (let* ((ex (/ (- x (+ logo-right 45)) 70)) (ey (/ (- y (- logo-bottom 8)) 16))
         (s (+ (logo--sqr ex) (logo--sqr ey))))
    (if (< s 1) (* 0.9 (expt (- 1 s) 0.5)) 0)))

;;;; The scene: what stands in front covers what stands behind

(defun logo--darkness (x y)
  (cond
   ((logo--chisel x y))
   ((logo--chisel x y -3 5) (max 0.55 (logo--floor-tiles x y)))   ; the shadow of the chisel
   ((logo--on-front-face x y)
    (or (logo--sphere x y) (logo--hollow x y) 0.26))   ; the marble in light, barely veiled
   ((logo--on-top-face x y) 0.11)                      ; the top face takes all the light
   ((logo--on-side-face x y) 0.62)                     ; the side face is in shadow
   (t (max (logo--block-shadow x y) (logo--floor-tiles x y)))))

;;;; The dots
;; Candidates in random order, kept with probability equal to the darkness, never too close.

(defun logo--stipple (n)
  (let* ((random (logo--generator   ; Michelangelo begins the David: (random-seed 1501)
                  [1160873511 112866617 285955449 3624905645 726203626 1212334456]))
         (cell 11)
         (cells (/ logo-side cell))
         (grid (make-vector (* (1+ cells) (1+ cells)) nil))
         (at (lambda (i j) (and (<= 0 i cells) (<= 0 j cells) (+ (* i (1+ cells)) j))))
         (dots '()))
    (dotimes (_ n)
      (let* ((x (* logo-side (logo--random random))) (y (* logo-side (logo--random random)))
             (d (logo--darkness x y))
             (i (/ (floor x) cell)) (j (/ (floor y) cell)))
        (when (and (< (logo--random random) (expt d 0.8))
                   ;; darker, closer: from 1.8 to 10.8
                   (let ((distance (+ 1.8 (* 9 (expt (- 1 d) 1.5)))) (near nil))
                     (dolist (di '(-1 0 1))
                       (dolist (dj '(-1 0 1))
                         (let ((k (funcall at (+ i di) (+ j dj))))
                           (when k
                             (dolist (p (aref grid k))
                               (when (< (+ (logo--sqr (- x (car p))) (logo--sqr (- y (cdr p))))
                                        (logo--sqr distance))
                                 (setq near t)))))))
                     (not near)))
          (let ((k (funcall at i j)))
            (aset grid k (cons (cons x y) (aref grid k))))
          (push (cons x y) dots))))
    (nreverse dots)))

(defun logo--tenth (x)
  "X to a tenth, printed as Racket prints it."
  (format "%s" (/ (fround (* 10 x)) 10)))

(defun logo-svg (dots &optional background ink)
  "DOTS as an SVG: on BACKGROUND (nil for none), in INK."
  (with-output-to-string
    (princ (format "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 %d %d\" width=\"%d\" height=\"%d\">\n"
                   logo-side logo-side logo-side logo-side))
    (when background
      (princ (format "<rect width=\"100%%\" height=\"100%%\" fill=\"%s\"/>\n" background)))
    (princ (format "<g fill=\"%s\">\n" ink))
    (dolist (p dots)
      (princ (format "<circle cx=\"%s\" cy=\"%s\" r=\"1.3\"/>\n" (logo--tenth (car p)) (logo--tenth (cdr p)))))
    (princ "</g>\n</svg>\n")))

(when noninteractive
  (mapc #'byte-compile '(logo--random logo--sqr logo--on-front-face logo--on-side-face logo--on-top-face
                         logo--sphere logo--hollow logo--chisel logo--floor-tiles logo--block-shadow
                         logo--darkness logo--stipple))
  (let ((dots (logo--stipple 400000)))
    (princ (if (equal command-line-args-left '("page"))
               (logo-svg dots nil "#15130f")   ; the ink of light Ocra: on the plaster
             (logo-svg dots "#fff" "#111"))))
  (setq command-line-args-left nil))

;;; logo.el ends here
