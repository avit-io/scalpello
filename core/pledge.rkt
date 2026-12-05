#lang bottega
(require bottega/lib/text)
; A pledge: what a stack undertakes for those who use it, and the components without which it does
; not deliver.
;
; It is written once, in the charter of the repository that declares the stacks, and looked at
; from two sides: from the clusters (stacks.rkt: is every required component declared active, and
; answering?) and from the edge (limes.rkt: does any required service suffer where its users meet
; it?).
(record Pledge
  (name String)
  (requires (List String)))
