#lang bottega
(require bottega/lib/text "../sdk/datum.rkt" "../sdk/request.rkt" "../mestica/plan.rkt")
; The fresco: the shape of a program that has a buffer of its own.
;
; A fresco is painted on a wall that was there before it, and with what the workshop has ready.
; The wall is Emacs, and what it offers is in sdk/; what had to be worked from that is in mestica/.
; Here is only what is the painting's own: the shape of an application, and of its page.
;
; It is the Elm architecture. An application has a model (what it knows), messages (what can
; happen), and three functions: where to start, how a message changes the model, how the model
; is shown. It does not touch the world: when it needs something it returns requests, which are
; data, and the shell in Emacs carries them out and brings back the answer as another message.
;
; Everything that passes between core and shell is data: the plans, the page, the answers.
; There is no other way out.
;
; What is left to Emacs, and not remade here: moving and searching in the buffer, closing the
; window, choosing among several answers (the minibuffer), the echo area, network and secrets.

; --- what is asked of the world ---

; What a step leaves to do: a plan, which ends with a message for the application; or a word for
; the echo area, which needs no answer.
(data Order : (→ Type (Type 1))
  (perform : (→ (Cmd A) (Order A)))
  (say     : (→ String (Order A))))

; --- what is shown ---

; A key, as Emacs writes it ("RET", "s", "g"), its name for whoever looks, and the message it
; sends. The message is data: a key that is shown always has someone listening.
(record (Action Msg)
  (key String)
  (name String)
  (sends Msg))

(record (Step M Msg)
  (model M)
  (orders (List (Order Msg))))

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
  (header-line)             ; the names of the columns of a table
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

; --- what is listened to ---

; A plan is answered once, and later: what it ends with arrives as a message, and in between the
; page shows the model as it is. A subscription is answered every time something happens, for as long as the application declares it: the label its events come back with, the
; source, its arguments. The sources are what Emacs offers (a buffer being reverted, a process
; that talks, a file that changes): the application names what it cares about, and never how.
(data Subscription
  (listen String String (List String)))

(record (App M Msg)
  (start (Step M Msg))
  (update (→ M Msg (Step M Msg)))
  (render (→ M (Page Msg)))
  (heard (→ String Datum Msg))                ; an event, with its label, becomes a message
  (listening (→ M (List Subscription))))      ; what it listens to, as the model stands

(claim app-start (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Step M Msg))))
(define (app-start a) (App.start a))

(claim app-pressed (∀ ((M Type) (Msg Type)) (→ (App M Msg) M Msg (Step M Msg))))
(define (app-pressed a m msg) ((App.update a) m msg))

(claim app-heard (∀ ((M Type) (Msg Type)) (→ (App M Msg) M String Datum (Step M Msg))))
(define (app-heard a m label d) ((App.update a) m ((App.heard a) label d)))

; A plan whose answer becomes a message, and whose failure too: so every plan of a step ends with
; a message, whatever the world does.
(claim asking (∀ ((A Type) (Msg Type)) (→ (Cmd A) (→ A Msg) (→ String Msg) (Order Msg))))
(define (asking c answered failed)
  (perform (recover (as answered c) (λ (why) (ret (failed why))))))

(claim app-listening (∀ ((M Type) (Msg Type)) (→ (App M Msg) M (List Subscription))))
(define (app-listening a m) ((App.listening a) m))

; g, in a buffer one only looks at, is Emacs's revert-buffer: an application that can be read
; again listens to it, and gets its events with this label.
(claim on-revert (→ String Subscription))
(define (on-revert label) (listen label "emacs/revert" nil))

(claim app-page (∀ ((M Type) (Msg Type)) (→ (App M Msg) M (Page Msg))))
(define (app-page a m) ((App.render a) m))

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
