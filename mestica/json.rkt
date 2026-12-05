#lang bottega
(require bottega/lib/text "../sdk/datum.rkt")
; Reading JSON, as sdk/request.rkt turns it into a datum: the tags, worked into a few readers.
; Emacs parses (json-parse-string); here one only finds one's way.

(claim member-of (→ String Datum (Maybe Datum)))
(define (member-of key members)
  (match members
    ((cell (cell (text k) v) rest) (if (same? k key) (just v) (member-of key rest)))
    (_ nothing)))

; The value of KEY in an object.
(claim field (→ String Datum (Maybe Datum)))
(define (field key d)
  (match d
    ((cell (text tag) members) (if (same? tag "{") (member-of key members) nothing))
    (_ nothing)))

(claim list-of (→ Datum (Maybe (List Datum))))
(define (list-of d)
  (match d
    (none (just nil))
    ((cell x rest) (match (list-of rest)
                     (nothing nothing)
                     ((just xs) (just (:: x xs)))))
    (_ nothing)))

; The items of an array.
(claim items (→ Datum (Maybe (List Datum))))
(define (items d)
  (match d
    ((cell (text tag) xs) (if (same? tag "[") (list-of xs) nothing))
    (_ nothing)))

; A string.
(claim string-of (→ Datum (Maybe String)))
(define (string-of d)
  (match d
    ((text s) (just s))
    (_ nothing)))

; Following a path of keys.
(claim field-of (→ String (Maybe Datum) (Maybe Datum)))
(define (field-of key m)
  (match m
    (nothing nothing)
    ((just d) (field key d))))

(claim path-from (→ (List String) (Maybe Datum) (Maybe Datum)))
(define (path-from keys m)
  (match keys
    (nil m)
    ((:: k rest) (path-from rest (field-of k m)))))

(claim path (→ (List String) Datum (Maybe Datum)))
(define (path keys d) (path-from keys (just d)))

; --- facts ---

(claim an-answer Datum)
(define an-answer
  (cell (text "{") (cell (cell (text "status") (text "success"))
                         (cell (cell (text "data") (cell (text "[") (cell (number 1) (cell (text "x") none))))
                               none))))

(claim found-by-key (≡ (field "status" an-answer) (just (text "success"))))
(define found-by-key auto)

(claim an-array (≡ (path (list "data") an-answer) (just (cell (text "[") (cell (number 1) (cell (text "x") none))))))
(define an-array auto)

(claim not-an-object (≡ (field "status" (text "success")) nothing))
(define not-an-object auto)
