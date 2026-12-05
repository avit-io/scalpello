#lang bottega
(require bottega/lib/text "../sdk/command.rkt" "../sdk/fake-buffer.rkt")
; Scalpello's commands written on the SDK. Each one is a list of edits, and below it has its
; examples: facts the kernel checks by running the command on a fake buffer.

; §wrap
; Puts the region in parentheses.
(claim wrap Command)
(define wrap
  (list (insert-at region-start "(")
        (insert-at region-end ")")))

(claim wraps (≡ (run-on wrap "hello |world|") "hello (world)"))
(define wraps auto)
; §

; §no-mark
; Without the mark there is no region, and the command says so instead of doing something halfway.
(claim wraps-only-a-region
  (≡ (run-on wrap "hello |world") "refused: no mark: there is no region"))
(define wraps-only-a-region auto)
; §

; §others
; Writes a line at the top of the buffer.
(claim head-with (→ String Command))
(define (head-with row) (list (insert-at at-top (concat row "\n"))))

(claim heads-on-top (≡ (run-on (head-with "title") "one\nt|wo") "title\none\ntwo"))
(define heads-on-top auto)

; Comments out the line of point, the Lisp way.
(claim comment-line Command)
(define comment-line (list (insert-at line-start ";; ")))

(claim comments-its-line (≡ (run-on comment-line "(one)\n(t|wo)\n(three)") "(one)\n;; (two)\n(three)"))
(define comments-its-line auto)

; Deletes the region.
(claim delete-region Command)
(define delete-region (list (delete-between region-start region-end)))

(claim deletes-only-that (≡ (run-on delete-region "ab|cd|ef") "abef"))
(define deletes-only-that auto)

; Deletes the character before point: a place said starting from another.
(claim delete-backward Command)
(define delete-backward (list (delete-between (before 1 here) here)))

(claim deletes-one (≡ (run-on delete-backward "abc|def") "abdef"))
(define deletes-one auto)
(claim at-top-does-nothing (≡ (run-on delete-backward "|abc") "abc"))
(define at-top-does-nothing auto)
; §
