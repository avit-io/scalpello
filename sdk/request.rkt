#lang bottega
(require bottega/lib/text "datum.rkt")
; What can be asked of Emacs, and answers.
;
; Two things, both Emacs's: a service of the shell, which answers when it is ready (a process
; that ends, a URL that answers, a file read); and a question in the minibuffer, which answers with
; one of its choices. The answer is a Datum (sdk/datum.rkt), whatever asked it; or the error
; Emacs signalled instead (a process that exits badly, a URL that does not answer, C-g).
(data Request
  (call String (List Datum))           ; the service, and its arguments
  (choose String (List String))       ; what is asked, and the choices
  (enter String)                       ; what is asked: any text, typed in the minibuffer
  (in-person String (List String)))    ; as choose, but only a person may answer: never an agent

(data Reply
  (gives Datum)                        ; the answer
  (refuses String))                    ; the error, as Emacs worded it
