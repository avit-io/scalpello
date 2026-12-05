#lang bottega
(require bottega/lib/text)
; The application layer: the shape of a program that has a buffer of its own.
;
; It is the Elm architecture. An application has a model (what it knows), messages (what can
; happen), and three functions: where to start, how a message changes the model, how the model
; is shown. It does not touch the world: when it needs something it returns requests, which are
; data, and the shell in Emacs carries them out and brings back the answer as another message.
;
; Everything that passes between core and shell is data one can read, print and redo: the
; requests, the screen, the answers. There is no other way out.
;
; What is left to Emacs, and not remade here: moving and searching in the buffer, closing the
; window, choosing among several answers (the minibuffer), the echo area, network and secrets.

; --- what the world answers ---

; A symbolic expression, like Lisp's: nothing, a text, a number, or a cell. A list is a chain
; of cells that ends in nothing. The shell translates what it receives this way.
(data Datum
  (none)
  (text String)
  (number Nat)
  (cell Datum Datum))

; --- what is asked of the world ---

; Every request that awaits an answer carries a label: the answer comes back with it.
(data Request
  (call String String (List String))     ; label, service, arguments: a service of the shell
  (ask String String (List String))    ; label, what is asked, the choices: the minibuffer
  (say String))                             ; a word in the echo area

; --- what is shown ---

; A key, as Emacs writes it ("RET", "s", "g"), its name for whoever looks, and the message it
; sends. The message is data: a key that is shown always has someone listening.
(record (Action Msg)
  (key String)
  (name String)
  (sends Msg))

; A row has an id, which recognizes it from one screen to the next (the shell uses it to put
; point back where it was), its caption, and the keys that hold when point is there.
(record (Row Msg)
  (id String)
  (caption String)
  (actions (List (Action Msg))))

(record (Screen Msg)
  (title String)
  (rows (List (Row Msg)))
  (anywhere (List (Action Msg))))            ; the keys that hold on every row

; --- the application ---

; A step: the new model, and what to ask of the world.
(record (Step M)
  (model M)
  (requests (List Request)))

(record (App M Msg)
  (start (Step M))
  (update (→ M Msg (Step M)))
  (render (→ M (Screen Msg)))
  (from-world (→ String Datum Msg)))          ; an answer, with its label, becomes a message

; --- what the shell calls ---

(claim app-start (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Step M))))
(define (app-start a) (App.start a))

(claim app-pressed (∀ ((M Type) (Msg Type)) (→ (App M Msg) M Msg (Step M))))
(define (app-pressed a m msg) ((App.update a) m msg))

(claim app-answer (∀ ((M Type) (Msg Type)) (→ (App M Msg) M String Datum (Step M))))
(define (app-answer a m label d) ((App.update a) m ((App.from-world a) label d)))

(claim app-screen (∀ ((M Type) (Msg Type)) (→ (App M Msg) M (Screen Msg))))
(define (app-screen a m) ((App.render a) m))

; The screen as text: the title, then one line per row.
(claim captions (∀ ((Msg Type)) (→ (List (Row Msg)) String)))
(define (captions rs)
  (match rs
    (nil "")
    ((:: r rest) (concat "\n" (concat (Row.caption r) (captions rest))))))

(claim screen-text (∀ ((Msg Type)) (→ (Screen Msg) String)))
(define (screen-text s) (concat (Screen.title s) (captions (Screen.rows s))))
