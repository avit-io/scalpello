#lang bottega
(require bottega/lib/text)
; What Emacs speaks: Lisp data.
;
; A symbolic expression: nothing, a text, a number, or a cell. A list is a chain of cells that
; ends in nothing. It is the one substance everything from the world arrives in: what a service
; answers, what a process tells, what a file holds. The shell translates Emacs's own values this
; way, one for one (nil, a string, a natural number, a cons).
(data Datum
  (none)
  (text String)
  (number Nat)
  (cell Datum Datum))
