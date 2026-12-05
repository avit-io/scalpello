#lang bottega
(require bottega/lib/text "app.rkt")
; The list that opens: one row per item, and below the open one, its details.
;
; It is the page most applications begin with. Each item has an id; RET on a row sends the
; message that opens it, and the model remembers which one is open (toggle). Moving among the
; rows, searching them, closing the window are Emacs's.

; Opening what is open closes it; opening another closes the first.
(claim toggle (→ String (Maybe String) (Maybe String)))
(define (toggle k opened)
  (match opened
    (nothing (just k))
    ((just j) (if (same? j k) nothing (just k)))))

(claim opened? (→ String (Maybe String) Bool))
(define (opened? k opened)
  (match opened
    (nothing false)
    ((just j) (same? j k))))

; s, and spaces up to n characters: columns, in a page of text.
(claim pad (→ String Nat String))
(define (pad s n)
  (concat s (substring "                                        " 0 (∸ n (string-length s)))))

(claim details-if (∀ ((Msg Type)) (→ Bool (List (Row Msg)) (List (Row Msg)))))
(define (details-if open rows)
  (match open
    (true rows)
    (false nil)))

; The rows of a list: for each item its row, and its details if it is the open one.
(claim listing (∀ ((A Type) (Msg Type))
                 (→ (→ A String) (→ A (Row Msg)) (→ A (List (Row Msg))) (List A) (Maybe String)
                    (List (Row Msg)))))
(define (listing id-of row-of details-of xs opened)
  (match xs
    (nil nil)
    ((:: x rest) (:: (row-of x)
                     (++ (details-if (opened? (id-of x) opened) (details-of x))
                         (listing id-of row-of details-of rest opened))))))

; --- facts ---

(claim same-name (→ String String))
(define (same-name s) s)

(claim plain-row (→ String (Row String)))
(define (plain-row s) (row s s nil))

(claim one-detail (→ String (List (Row String))))
(define (one-detail s) (list (row (concat s "/more") (concat "  more about " s) nil)))

(claim only-the-open-one-shows-more
  (≡ (captions (listing same-name plain-row one-detail (list "a" "b" "c") (just "b")))
     "\na\nb\n  more about b\nc"))
(define only-the-open-one-shows-more auto)

(claim open-then-close (≡ (toggle "b" (toggle "b" nothing)) nothing))
(define open-then-close auto)

(claim one-at-a-time (≡ (toggle "c" (toggle "b" nothing)) (just "c")))
(define one-at-a-time auto)
