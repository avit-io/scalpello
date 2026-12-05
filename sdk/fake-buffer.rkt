#lang bottega
(require bottega/lib/text "position.rkt" "command.rkt")
; The fake buffer: trying a command without Emacs.
;
; (run-on command "hello |world|") runs the command on a text written by hand and returns the
; text that results. In the text, | marks point; two | mark the region, with the mark at the
; first and point at the second. So an example becomes a fact the kernel checks:
;
;   (claim example (≡ (run-on wrap "hello |world|") "hello (world)"))
;   (define example auto)
;
; If the command does something else, the error shows the text it really produced.
; The Emacs shell and this module use the same `execute': what is tried here is what runs.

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

; The view of a text with point at p: the line of point is found by looking for the newlines around it.
(claim view-at (→ String Nat (Maybe Nat) View))
(define (view-at t p mark)
  (observe (string-length t)
           p
           mark
           (∸ p (string-length (last-of (split (substring t 0 p) "\n"))))
           (+ p (string-length (first-of (split (substring t p (string-length t)) "\n"))))))

; From the pieces between the | to the view: no | and point is at the top, one is point, two are mark and point.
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

; The retouches, on the text: they arrive already from the bottom towards the top, so the offsets stay good.
(claim apply-to (→ (List Raw) String String))
(define (apply-to gs t)
  (match gs
    (nil t)
    ((:: (retouch from to new) rest)
     (apply-to rest (concat (substring t 0 from) (concat new (substring t to (string-length t))))))
    ((:: (message s) _) (concat "refused: " s))))

(claim run-on (→ Command String String))
(define (run-on c marked) (apply-to (execute c (view-of marked)) (text-of marked)))
