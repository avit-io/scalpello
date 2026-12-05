#lang bottega
(require bottega/lib/text "../sdk/datum.rkt")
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
; Everything that passes between core and shell is data one can read, print and redo: the
; requests, the page, the answers. There is no other way out.
;
; What is left to Emacs, and not remade here: moving and searching in the buffer, closing the
; window, choosing among several answers (the minibuffer), the echo area, network and secrets.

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

; A request is answered once, and later: the answer arrives as a message when it is ready, and
; in between the page shows the model as it is. A subscription is answered every time something
; happens, for as long as the application declares it: the label its events come back with, the
; source, its arguments. The sources are what Emacs offers (a buffer being reverted, a process
; that talks, a file that changes): the application names what it cares about, and never how.
(data Subscription
  (listen String String (List String)))

(record (App M Msg)
  (start (Step M))
  (update (→ M Msg (Step M)))
  (render (→ M (Page Msg)))
  (from-world (→ String Datum Msg))           ; an answer or an event, with its label, becomes a message
  (listening (→ M (List Subscription))))      ; what it listens to, as the model stands

(claim app-start (∀ ((M Type) (Msg Type)) (→ (App M Msg) (Step M))))
(define (app-start a) (App.start a))

(claim app-pressed (∀ ((M Type) (Msg Type)) (→ (App M Msg) M Msg (Step M))))
(define (app-pressed a m msg) ((App.update a) m msg))

(claim app-answer (∀ ((M Type) (Msg Type)) (→ (App M Msg) M String Datum (Step M))))
(define (app-answer a m label d) ((App.update a) m ((App.from-world a) label d)))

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
