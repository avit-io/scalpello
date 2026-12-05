#lang bottega
(require bottega/lib/text "app.rkt")
; The layout: an application says what is on its page, and the SDK says where.
;
; There are three floors, and an application lives on the first.
;
;   components   what the application writes: a heading, a note, a table of entries, each with
;                its cells and, for the open one, its details. Every cell has a tone. No widths,
;                no colours, no spaces counted by hand.
;   geometry     here, once: from the components to the lines of the page. The width of a column
;                is that of its widest cell, whatever arrives from the world.
;   paint        in Emacs, once: each tone gets its face, each line its key and its keys.
;
; This is orthogonal to how the model changes: an application renders a Layout instead of a
; screen, and nothing else about it moves. A component is a function from data to a piece of
; layout: it has no state of its own, and no loop of its own.

; --- components ---

; §components

(claim plain (→ String Span))
(define (plain s) (span neutral s))

(claim toned (→ Tone String Span))
(define (toned t s) (span t s))

; A line of cells that point can rest on: an id, the cells, the keys that hold there.
(record (Item Msg)
  (id String)
  (cells (List Span))
  (actions (List (Action Msg))))

; An entry of a table: its own line, and the lines that appear below it when it is the open one.
(record (Entry Msg)
  (item (Item Msg))
  (details (List (Item Msg))))

(data Block : (→ Type Type)
  (heading : (→ Span (Block A)))
  (note : (→ Span (Block A)))
  ; the names of the columns (none, if they need none), the entries, and which one is open
  (table : (→ (List Span) (List (Entry A)) (Maybe String) (Block A))))

(record (Layout Msg)
  (blocks (List (Block Msg)))
  (anywhere (List (Action Msg))))

; Which entry is open is the application's to remember. Opening what is open closes it; opening
; another closes the first.
(claim toggle (→ String (Maybe String) (Maybe String)))
(define (toggle k opened)
  (match opened
    (nothing (just k))
    ((just j) (if (same? j k) nothing (just k)))))
; §

; --- geometry ---

(claim larger (→ Nat Nat Nat))
(define (larger a b) (if (≤? a b) b a))

(claim lengths (→ (List Span) (List Nat)))
(define (lengths cs)
  (match cs
    (nil nil)
    ((:: c rest) (:: (string-length (Span.text c)) (lengths rest)))))

; Column by column, the wider of the two; a row with more cells brings its own columns.
(claim widen (→ (List Nat) (List Nat) (List Nat)))
(define (widen ws ns)
  (match* (ws ns)
    ((nil _) ns)
    (((:: w wr) nil) (:: w wr))
    (((:: w wr) (:: n nr)) (:: (larger w n) (widen wr nr)))))

(claim widths (∀ ((Msg Type)) (→ (List (Item Msg)) (List Nat))))
(define (widths is)
  (match is
    (nil nil)
    ((:: i rest) (widen (widths rest) (lengths (Item.cells i))))))

(claim spaces (→ Nat String))
(define (spaces n)
  (match n
    (zero "")
    ((add1 k) (concat " " (spaces k)))))

(claim gap Nat)                      ; between one column and the next
(define gap 2)

(claim none-left? (→ (List Span) Bool))
(define (none-left? cs)
  (match cs
    (nil true)
    ((:: _ _) false)))

(claim first-width (→ (List Nat) Nat))
(define (first-width ws)
  (match ws
    (nil 0)
    ((:: w _) w)))

(claim other-widths (→ (List Nat) (List Nat)))
(define (other-widths ws)
  (match ws
    (nil nil)
    ((:: _ wr) wr)))

; Every cell but the last is filled up to its column, and the gap; the last ends where it ends.
(claim filled (→ Bool Nat Span Span))
(define (filled last w c)
  (match last
    (true c)
    (false (span (Span.tone c)
                 (concat (Span.text c)
                         (spaces (+ gap (∸ w (string-length (Span.text c))))))))))

(claim fill (→ (List Nat) (List Span) (List Span)))
(define (fill ws cs)
  (match cs
    (nil nil)
    ((:: c rest) (:: (filled (none-left? rest) (first-width ws) c)
                     (fill (other-widths ws) rest)))))

(claim indent Span)
(define indent (span neutral "    "))

(claim lay-details (∀ ((Msg Type)) (→ (List Nat) (List (Item Msg)) (List (Laid Msg)))))
(define (lay-details ws is)
  (match is
    (nil nil)
    ((:: i rest) (:: (laid detail-line (just (Item.id i))
                           (:: indent (fill ws (Item.cells i)))
                           (Item.actions i))
                     (lay-details ws rest)))))

(claim open? (→ String (Maybe String) Bool))
(define (open? k opened)
  (match opened
    (nothing false)
    ((just j) (same? j k))))

(claim details-if (∀ ((Msg Type)) (→ Bool (List (Item Msg)) (List (Laid Msg)))))
(define (details-if shown is)
  (match shown
    (true (lay-details (widths is) is))
    (false nil)))

(claim items-of (∀ ((Msg Type)) (→ (List (Entry Msg)) (List (Item Msg)))))
(define (items-of es)
  (match es
    (nil nil)
    ((:: e rest) (:: (Entry.item e) (items-of rest)))))

(claim lay-entries (∀ ((Msg Type)) (→ (List Nat) (Maybe String) (List (Entry Msg)) (List (Laid Msg)))))
(define (lay-entries ws opened es)
  (match es
    (nil nil)
    ((:: e rest)
     (:: (laid row-line (just (Item.id (Entry.item e)))
               (fill ws (Item.cells (Entry.item e)))
               (Item.actions (Entry.item e)))
         (++ (details-if (open? (Item.id (Entry.item e)) opened) (Entry.details e))
             (lay-entries ws opened rest))))))

; The names of the columns are a line of their own, as wide as the columns they name.
(claim header-if (∀ ((Msg Type)) (→ Bool (List Span) (List (Laid Msg)))))
(define (header-if absent names)
  (match absent
    (true nil)
    (false (list (laid header-line nothing names nil)))))

(claim lay-block (∀ ((Msg Type)) (→ (Block Msg) (List (Laid Msg)))))
(define (lay-block b)
  (match b
    ((heading s) (list (laid heading-line nothing (list s) nil)))
    ((note s) (list (laid note-line nothing (list s) nil)))
    ((table names es opened)
     (++ (header-if (none-left? names) (fill (widen (widths (items-of es)) (lengths names)) names))
         (lay-entries (widen (widths (items-of es)) (lengths names)) opened es)))))

(claim lay-blocks (∀ ((Msg Type)) (→ (List (Block Msg)) (List (Laid Msg)))))
(define (lay-blocks bs)
  (match bs
    (nil nil)
    ((:: b rest) (++ (lay-block b) (lay-blocks rest)))))

; From what the application wrote to the page the shell paints.
(claim lay-out (∀ ((Msg Type)) (→ (Layout Msg) (Page Msg))))
(define (lay-out l) (page (lay-blocks (Layout.blocks l)) (Layout.anywhere l)))

; --- facts ---
; On every possible text nothing can be proved here: for bottega strings come from outside. These
; are examples, checked by computing; the applications add their own, on their own pages.

; §facts
(claim entry-of (→ String String String (Entry String)))
(define (entry-of a b c)
  (entry (item a (list (plain a) (plain b) (plain c)) nil)
         (list (item (concat a "/1") (list (plain "first") (plain "1")) nil)
               (item (concat a "/2") (list (plain "the second") (plain "2")) nil))))

(claim small-table (→ (Maybe String) (Layout String)))
(define (small-table opened)
  (layout (list (heading (plain "Two entries"))
                (table (list (toned muted "service") (toned muted "condition") (toned muted "why"))
                       (list (entry-of "api" "fine" "all good")
                             (entry-of "default-checkout-80@kubernetes" "suffering" "errors"))
                       opened))
          nil))

; A long name widens its column for every row: nothing is cut, and nothing runs into its
; neighbour.
(claim columns-follow-the-widest
  (≡ (page-text (lay-out (small-table nothing)))
     "Two entries\nservice                         condition  why\napi                             fine       all good\ndefault-checkout-80@kubernetes  suffering  errors"))
(define columns-follow-the-widest auto)

; The details of the open entry are a small table of their own, indented.
(claim details-are-their-own-table
  (≡ (page-text (lay-out (small-table (just "api"))))
     "Two entries\nservice                         condition  why\napi                             fine       all good\n    first       1\n    the second  2\ndefault-checkout-80@kubernetes  suffering  errors"))
(define details-are-their-own-table auto)
(claim open-then-close (≡ (toggle "b" (toggle "b" nothing)) nothing))
(define open-then-close auto)

(claim one-at-a-time (≡ (toggle "c" (toggle "b" nothing)) (just "c")))
(define one-at-a-time auto)
; §
