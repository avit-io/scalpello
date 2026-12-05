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

; --- what the shell paints ---

; The tone of a piece of text: what it means, not how it looks. Emacs decides the look.
(data Tone
  (neutral)
  (good)
  (caution)
  (bad)
  (muted))

; A stretch of a line, all of one tone.
(record Span
  (tone Tone)
  (text String))

; What a line is on the page.
(data Role
  (heading-line)
  (row-line)
  (detail-line)
  (note-line))

; A line of the page, already laid out: its spans follow one another as they are. A line with an
; id is one point can rest on, and the shell recognizes it from one page to the next.
(record (Laid Msg)
  (role Role)
  (id (Maybe String))
  (spans (List Span))
  (actions (List (Action Msg))))

; The page: every line in its place. The shell adds nothing and moves nothing; it gives each tone
; its face, each id its line, each key its message.
(record (Page Msg)
  (lines (List (Laid Msg)))
  (anywhere (List (Action Msg))))            ; the keys that hold on every line

(record (App M Msg)
  (start (Step M))
  (update (→ M Msg (Step M)))
  (render (→ M (Page Msg)))
  (from-world (→ String Datum Msg)))          ; an answer, with its label, becomes a message

(claim app-start (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Step M))))
(define (app-start a) (App.start a))

(claim app-pressed (∀ ((M Type) (Msg Type)) (→ (App M Msg) M Msg (Step M))))
(define (app-pressed a m msg) ((App.update a) m msg))

(claim app-answer (∀ ((M Type) (Msg Type)) (→ (App M Msg) M String Datum (Step M))))
(define (app-answer a m label d) ((App.update a) m ((App.from-world a) label d)))

(claim app-page (∀ ((M Type) (Msg Type)) (→ (App M Msg) M (Page Msg))))
(define (app-page a m) ((App.render a) m))

(claim captions (∀ ((Msg Type)) (→ (List (Row Msg)) String)))
(define (captions rs)
  (match rs
    (nil "")
    ((:: r rest) (concat "\n" (concat (Row.caption r) (captions rest))))))

(claim screen-text (∀ ((Msg Type)) (→ (Screen Msg) String)))
(define (screen-text s) (concat (Screen.title s) (captions (Screen.rows s))))

; --- the page as text ---

(claim spans-text (→ (List Span) String))
(define (spans-text ss)
  (match ss
    (nil "")
    ((:: s rest) (concat (Span.text s) (spans-text rest)))))

(claim more-lines (∀ ((Msg Type)) (→ (List (Laid Msg)) String)))
(define (more-lines ls)
  (match ls
    (nil "")
    ((:: l rest) (concat "\n" (concat (spans-text (Laid.spans l)) (more-lines rest))))))

; What is read in the buffer, tones aside: the fake world shows this, and Emacs must write this.
(claim page-text (∀ ((Msg Type)) (→ (Page Msg) String)))
(define (page-text p)
  (match (Page.lines p)
    (nil "")
    ((:: l rest) (concat (spans-text (Laid.spans l)) (more-lines rest)))))

; --- the plain screen, as a page ---

; A screen is the simplest page: a title, and rows whose text the application lays out by itself.
(claim row-laid (∀ ((Msg Type)) (→ (Row Msg) (Laid Msg))))
(define (row-laid r)
  (laid row-line (just (Row.id r)) (list (span neutral (Row.caption r))) (Row.actions r)))

(claim rows-laid (∀ ((Msg Type)) (→ (List (Row Msg)) (List (Laid Msg)))))
(define (rows-laid rs)
  (match rs
    (nil nil)
    ((:: r rest) (:: (row-laid r) (rows-laid rest)))))

(claim screen-page (∀ ((Msg Type)) (→ (Screen Msg) (Page Msg))))
(define (screen-page s)
  (page (:: (laid heading-line nothing (list (span neutral (Screen.title s))) nil)
            (rows-laid (Screen.rows s)))
        (Screen.anywhere s)))
