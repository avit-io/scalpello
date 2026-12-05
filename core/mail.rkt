#lang bottega
(require bottega/lib/text "../sdk/datum.rkt" "../sdk/request.rkt" "../mestica/plan.rkt"
         "../mestica/boundary.rkt" "../mestica/remote.rkt" "../affresco/app.rkt"
         "../affresco/layout.rkt" "../affresco/session.rkt")
; Mail: the letters that arrived, and the drafts.
;
; The letters live in a Maildir, which a program of the user's (mbsync) keeps in step with the
; server; the shell asks Emacs to run it, to read the folders, and to tell when a file arrives.
; Writing a long text is Emacs's: a draft is a file, and e opens it in message-mode. Sending is
; Emacs's too (send-mail-function).
;
; What matters here is that some things cannot be taken back. Archiving moves a file and reads
; back where it went; nothing is ever deleted, and there is no request that could. A letter is
; sent only after a question that only a person may answer, which names the recipients, and to
; those recipients: an agent can read, archive and write drafts, and stops there.

; --- letters, and how they arrive from the world ---

(record Letter
  (id String)                      ; the name of its file, without the flags
  (from String)
  (to (List String))
  (subject String)
  (date String)                    ; as the shell writes it for the page
  (seen Bool)
  (body String))                   ; the text, or its beginning

(record Mailbox
  (inbox (List Letter))
  (drafts (List Letter)))

(claim seen-from (→ Datum (Maybe Bool)))
(define (seen-from d)
  (match d
    ((number n) (just (nat=? n 1)))
    (_ nothing)))

(claim letter-with (→ String String (Maybe (List String)) String String (Maybe Bool) String (Maybe Letter)))
(define (letter-with id from to subject date seen body)
  (match* (to seen)
    (((just ts) (just s)) (just (letter id from ts subject date s body)))
    ((_ _) nothing)))

(claim letter-from (→ Datum (Maybe Letter)))
(define (letter-from d)
  (match d
    ((cell (text id) (cell (text from) (cell to (cell (text subject) (cell (text date)
       (cell seen (cell (text body) none)))))))
     (letter-with id from (all-of text-from to) subject date (seen-from seen) body))
    (_ nothing)))

(claim mailbox-with (→ (Maybe (List Letter)) (Maybe (List Letter)) (Maybe Mailbox)))
(define (mailbox-with inbox drafts)
  (match* (inbox drafts)
    (((just i) (just d)) (just (mailbox i d)))
    ((_ _) nothing)))

(claim mailbox-from (→ Datum (Maybe Mailbox)))
(define (mailbox-from d)
  (match d
    ((cell inbox (cell drafts none)) (mailbox-with (all-of letter-from inbox) (all-of letter-from drafts)))
    (_ nothing)))

; §model
(record Model
  (mail (Remote Mailbox))
  (warning (Maybe String))         ; what the last synchronization said, if it failed
  (opened (Maybe String)))         ; the letter whose text is shown

(data Message
  (arrived Mailbox (Maybe String))   ; synchronized and read; and why the sync failed, if it did
  (re-read Mailbox)                  ; read again, without synchronizing: the warning stays
  (not-read String)                  ; they could not be: why
  (open String)                      ; RET on a letter
  (marked-seen String)               ; the letter is now seen, in its file too
  (archive String)                   ; a on a letter
  (archived String)                  ; it is in the archive: read back
  (reply String)                     ; r on a letter: a draft that answers it
  (write)                            ; w: a new draft
  (edit String)                      ; e on a draft: Emacs opens it
  (send String)                      ; s on a draft
  (said String)                      ; a plan ended with these words
  (changed)                          ; a file of the folders changed
  (reload))                          ; the buffer is reverted, g: synchronize, then read
; §

; --- plans ---

(claim with (→ String (List Datum)))
(define (with id) (list (text id)))

(claim read-mail (Cmd Datum))
(define read-mail (ask (call "mail/read" nil)))

(claim understood (→ (→ Mailbox Message) Datum Message))
(define (understood k d)
  (match (mailbox-from d)
    (nothing (not-read "the folders do not have the expected shape"))
    ((just m) (k m))))

; §read
; g: synchronize with the server, then read. A synchronization that fails is not a reason not to
; read what is here: it becomes a warning on the page.
(claim sync-and-read (Order Message))
(define sync-and-read
  (asking (bind (recover (as (λ (_) (the (Maybe String) nothing)) (ask (call "mail/sync" nil)))
                         (λ (why) (ret (just why))))
                (λ (warning) (as (understood (λ (box) (arrived box warning))) read-mail)))
          (λ (m) m)
          not-read))

; A file changed: what is here is read again, without asking the server.
(claim read-again (Order Message))
(define read-again (asking read-mail (understood re-read) not-read))
; §

; §archive
; a: the file goes to the archive, and is read back there. Nothing is deleted.
(claim archiving (→ String (Cmd String)))
(define (archiving id)
  (then (ask (call "mail/file" (list (text id) (text "archive"))))
        (guard (ask (call "mail/where" (with id)))
               (same-datum? (text "archive"))
               "the letter is not in the archive after moving it"
               (λ (_) (ret id)))))
; §

(claim joined (→ (List String) String))
(define (joined ss)
  (match ss
    (nil "")
    ((:: s rest) (match rest
                   (nil s)
                   (_ (concat s (concat ", " (joined rest))))))))

; §drafts
; A draft is written by the shell into the folder of drafts: to, subject, text, and which letter
; it answers. Anyone may write one, an agent too: it goes nowhere.
(claim drafting (→ (List String) String String String (Cmd String)))
(define (drafting to subject body answering)
  (as (λ (_) (concat "a draft to " (concat (joined to) " is in Drafts")))
      (ask (call "mail/draft" (list (items-datum (map text to)) (text subject) (text body)
                                    (text answering))))))

(claim re (→ String String))
(define (re subject)
  (if (same? (substring subject 0 3) "Re:") subject (concat "Re: " subject)))

(claim replying (→ Letter (Cmd String)))
(define (replying l)
  (bind (worded (ask (enter (concat "Reply to " (Letter.from l)))))
        (λ (body) (drafting (list (Letter.from l)) (re (Letter.subject l)) body (Letter.id l)))))

(claim writing (Cmd String))
(define writing
  (bind (worded (ask (enter "To")))
        (λ (to) (bind (worded (ask (enter "Subject")))
                      (λ (subject) (bind (worded (ask (enter "Text")))
                                         (λ (body) (drafting (list to) subject body ""))))))))
; §

; §send
; s on a draft: the question names what and to whom, and only a person may answer it. Then the
; letter goes to exactly those recipients, and is filed among the sent ones. The check is a
; parameter, so the laws below can speak of every answer.
(claim send-question (→ String (List String) String))
(define (send-question subject to)
  (concat "Send «" (concat subject (concat "» to " (concat (joined to) "?")))))

(claim sending-by (→ (→ Datum Bool) String String (List String) (Cmd String)))
(define (sending-by send? id subject to)
  (bind (ask (in-person (send-question subject to) (list "send" "keep")))
        (λ (d) (if (send? d)
                   (then (ask (call "mail/send" (:: (text id) (map text to))))
                         (recover (as (λ (_) (concat "sent to " (joined to)))
                                      (ask (call "mail/file" (list (text id) (text "sent")))))
                                  (λ (why) (ret (concat "sent, but not filed among the sent: " why)))))
                   (fail "not sent: the draft stays in Drafts")))))

(claim sending (→ String String (List String) (Cmd String)))
(define (sending id subject to) (sending-by (same-datum? (text "send")) id subject to))
; §

; --- updating ---

(claim find-letter (→ String (List Letter) (Maybe Letter)))
(define (find-letter id ls)
  (match ls
    (nil nothing)
    ((:: l rest) (if (same? id (Letter.id l)) (just l) (find-letter id rest)))))

(claim in-the-mail (→ (Remote Mailbox) (List Letter)))
(define (in-the-mail r)
  (match (known r)
    (nothing nil)
    ((just m) (++ (Mailbox.inbox m) (Mailbox.drafts m)))))

(claim marked (→ String Letter Letter))
(define (marked id l)
  (if (same? id (Letter.id l))
      (letter (Letter.id l) (Letter.from l) (Letter.to l) (Letter.subject l) (Letter.date l) true
              (Letter.body l))
      l))

; Every letter of the inbox, the one marked seen. (Not written (map (marked id)): the backend binds
; the erased type arguments of a partial application, and Emacs's compiler rejects them unused.)
(claim mark-in (→ String (List Letter) (List Letter)))
(define (mark-in id ls) (map (marked id) ls))

(claim without (→ String (List Letter) (List Letter)))
(define (without id ls)
  (match ls
    (nil nil)
    ((:: l rest) (if (same? id (Letter.id l)) (without id rest) (:: l (without id rest))))))

(claim on-inbox (→ (→ (List Letter) (List Letter)) Mailbox Mailbox))
(define (on-inbox f m) (mailbox (f (Mailbox.inbox m)) (Mailbox.drafts m)))

(claim with-mail (→ Model (Remote Mailbox) Model))
(define (with-mail m r) (model r (Model.warning m) (Model.opened m)))

(claim saying (→ Model String (Step Model Message)))
(define (saying m s) (step m (list (say s))))

(claim doing (→ Model (Cmd String) (Step Model Message)))
(define (doing m c) (step m (list (asking c said said))))

; Opening an unseen letter marks it seen: in the model at once, in its file by the shell.
(claim opening (→ Model String (Maybe Letter) (Step Model Message)))
(define (opening m id l)
  (match l
    (nothing (step m nil))
    ((just x)
     (step (model (Model.mail m) (Model.warning m) (toggle id (Model.opened m)))
           (if (Letter.seen x)
               nil
               (list (asking (ask (call "mail/seen" (with id))) (λ (_) (marked-seen id)) said)))))))

(claim to-send (→ Model (Maybe Letter) (Step Model Message)))
(define (to-send m l)
  (match l
    (nothing (step m nil))
    ((just d) (match (Letter.to d)
                (nil (saying m "the draft has no recipient"))
                (_ (doing m (sending (Letter.id d) (Letter.subject d) (Letter.to d))))))))

(claim to-reply (→ Model (Maybe Letter) (Step Model Message)))
(define (to-reply m l)
  (match l
    (nothing (step m nil))
    ((just x) (doing m (replying x)))))

; §update
(claim update (→ Model Message (Step Model Message)))
(define (update m msg)
  (match msg
    ((arrived box warning) (step (model (now box (Model.mail m)) warning (Model.opened m)) nil))
    ((re-read box) (step (model (now box (Model.mail m)) (Model.warning m) (Model.opened m)) nil))
    ((not-read why) (saying (with-mail m (lost why (Model.mail m))) (concat "the mail cannot be read: " why)))
    ((open id) (opening m id (find-letter id (in-the-mail (Model.mail m)))))
    ((marked-seen id) (step (with-mail m (amend (on-inbox (mark-in id)) (Model.mail m))) nil))
    ((archive id) (step m (list (asking (archiving id) archived said))))
    ((archived id) (saying (with-mail m (amend (on-inbox (without id)) (Model.mail m))) "archived"))
    ((reply id) (to-reply m (find-letter id (in-the-mail (Model.mail m)))))
    (write (doing m writing))
    ((edit id) (step m (list (asking (ask (call "mail/edit" (with id))) (λ (_) (said "")) said))))
    ((send id) (to-send m (find-letter id (in-the-mail (Model.mail m)))))
    ((said s) (if (same? s "") (step m nil) (saying m s)))
    (changed (step m (list read-again)))
    (reload (step m (list sync-and-read)))))
; §

; --- rendering ---

(claim body-items (→ String Nat (List String) (List (Item Message))))
(define (body-items id n ls)
  (match ls
    (nil nil)
    ((:: l rest) (:: (item (concat id (concat "/" (show n))) (list (plain l)) nil)
                     (body-items id (add1 n) rest)))))

(claim the-text (→ Letter (List (Item Message))))
(define (the-text l) (body-items (Letter.id l) 1 (split (Letter.body l) "\n")))

(claim seen-tone (→ Bool Tone))
(define (seen-tone s) (if s muted neutral))

(claim letter-entry (→ Letter (Entry Message)))
(define (letter-entry l)
  (entry (item (Letter.id l)
               (list (toned (seen-tone (Letter.seen l)) (Letter.date l))
                     (toned (seen-tone (Letter.seen l)) (Letter.from l))
                     (toned (seen-tone (Letter.seen l)) (Letter.subject l)))
               (list (action "RET" "read" (open (Letter.id l)))
                     (action "a" "archive" (archive (Letter.id l)))
                     (action "r" "reply" (reply (Letter.id l)))))
         (the-text l)))

(claim draft-entry (→ Letter (Entry Message)))
(define (draft-entry l)
  (entry (item (Letter.id l)
               (list (plain (joined (Letter.to l))) (plain (Letter.subject l)))
               (list (action "RET" "read" (open (Letter.id l)))
                     (action "e" "edit" (edit (Letter.id l)))
                     (action "s" "send" (send (Letter.id l)))))
         (the-text l)))

(claim unseen (→ (List Letter) Nat))
(define (unseen ls)
  (match ls
    (nil 0)
    ((:: l rest) (if (Letter.seen l) (unseen rest) (add1 (unseen rest))))))

(claim warned (→ String (Maybe String) String))
(define (warned title w)
  (match w
    (nothing title)
    ((just why) (concat title (concat " (not synchronized: " (concat why ")"))))))

(claim headline (→ Mailbox (Maybe String) Span))
(define (headline box w)
  (toned (if (nat=? (unseen (Mailbox.inbox box)) 0) muted neutral)
         (warned (concat "Inbox: " (concat (show (unseen (Mailbox.inbox box)))
                                           (concat " unseen, of " (show (length (Mailbox.inbox box))))))
                 w)))

(claim drafts-blocks (→ (List Letter) (Maybe String) (List (Block Message))))
(define (drafts-blocks ds opened)
  (match ds
    (nil nil)
    (_ (list (heading (plain "Drafts")) (table nil (map draft-entry ds) opened)))))

(claim mail-blocks (→ Mailbox (Maybe String) (Maybe String) (List (Block Message))))
(define (mail-blocks box w opened)
  (:: (heading (headline box w))
      (:: (table nil (map letter-entry (Mailbox.inbox box)) opened)
          (drafts-blocks (Mailbox.drafts box) opened))))

(claim blocks (→ Model (List (Block Message))))
(define (blocks m)
  (match (Model.mail m)
    (waiting (list (heading (toned muted "Mail: reading..."))))
    ((unread why) (list (heading (toned bad (concat "The mail cannot be read: " why)))))
    ((fresh box) (mail-blocks box (Model.warning m) (Model.opened m)))
    ((stale box why) (mail-blocks box (just why) (Model.opened m)))))

(claim render (→ Model (Page Message)))
(define (render m) (lay-out (layout (blocks m) (list (action "w" "write" write)))))

; g synchronizes; a file that changes in the folders is heard.
(claim listening (→ Model (List Subscription)))
(define (listening _m)
  (list (on-revert "reload") (listen "changed" "mail/folders" nil)))

(claim heard (→ String Datum Message))
(define (heard label _d) (if (same? label "reload") reload changed))

(claim mail (App Model Message))
(define mail
  (app (step (model waiting nothing nothing) (list sync-and-read))
       update
       render
       heard
       listening))

; --- the laws of sending ---

; §send-laws
; What is proved is about the plan, for every answer: what is asked, in which order, and how it
; ends. Not that the server delivers, nor that the shell sends what the file holds: that is
; checked while running (the shell compares the recipients) and tested.
(claim asked-whether (→ String (List String) Request))
(define (asked-whether subject to) (in-person (send-question subject to) (list "send" "keep")))

; Refused, as an agent is refused: nothing is sent, and nothing more is asked.
(claim refused-nothing-sent
  (Π ((id String) (subject String) (to (List String)) (because String) (rest (List Reply)))
    (≡ (run (sending id subject to) (:: (refuses because) rest))
       (trace (stopped because) (list (asked-whether subject to)) rest))))
(define (refused-nothing-sent id subject to because rest) refl)

(claim kept-with (→ String String (List String) Datum (List Reply) Bool Type))
(define (kept-with id subject to d rest b)
  (≡ (run (sending-by (λ (_) b) id subject to) (:: (gives d) rest))
     (trace (stopped "not sent: the draft stays in Drafts") (list (asked-whether subject to)) rest)))

; Any answer but «send»: nothing is sent.
(claim kept
  (Π ((id String) (subject String) (to (List String)) (d Datum) (rest (List Reply)))
    (→ (≡ (same-datum? (text "send") d) false)
       (≡ (run (sending id subject to) (:: (gives d) rest))
          (trace (stopped "not sent: the draft stays in Drafts") (list (asked-whether subject to))
                 rest)))))
(define (kept id subject to d rest no)
  (transport (sym no) (kept-with id subject to d rest) refl))

(claim sent-with (→ String String (List String) Datum Datum Datum (List Reply) Bool Type))
(define (sent-with id subject to d s f rest b)
  (≡ (run (sending-by (λ (_) b) id subject to) (:: (gives d) (:: (gives s) (:: (gives f) rest))))
     (trace (done (concat "sent to " (joined to)))
            (list (asked-whether subject to)
                  (call "mail/send" (:: (text id) (map text to)))
                  (call "mail/file" (list (text id) (text "sent"))))
            rest)))

; «send»: then, and only then, the letter is sent, to the very recipients the question named.
(claim sent
  (Π ((id String) (subject String) (to (List String)) (d Datum) (s Datum) (f Datum)
      (rest (List Reply)))
    (→ (≡ (same-datum? (text "send") d) true)
       (≡ (run (sending id subject to) (:: (gives d) (:: (gives s) (:: (gives f) rest))))
          (trace (done (concat "sent to " (joined to)))
                 (list (asked-whether subject to)
                       (call "mail/send" (:: (text id) (map text to)))
                       (call "mail/file" (list (text id) (text "sent"))))
                 rest)))))
(define (sent id subject to d s f rest yes)
  (transport (sym yes) (sent-with id subject to d s f rest) refl))
; §

; --- fake worlds, and sessions as examples ---

(claim a-letter (→ String String String String Nat String Datum))
(define (a-letter id from subject date seen body)
  (items-datum (list (text id) (text from) (items-datum (list (text "me@avit.io"))) (text subject)
                     (text date) (number seen) (text body))))

(claim a-draft (→ String String String String Datum))
(define (a-draft id to subject body)
  (items-datum (list (text id) (text "me@avit.io") (items-datum (list (text to))) (text subject)
                     (text "") (number 1) (text body))))

(claim this-morning Datum)
(define this-morning
  (items-datum
   (list (items-datum (list (a-letter "1" "anna@bottega.it" "The fresco" "Dec 05" 0
                                      "The plaster is ready.\nCome tomorrow.")
                            (a-letter "2" "ci@github.com" "Run failed" "Dec 04" 1 "roundtrip: failed")))
         (items-datum (list (a-draft "9" "anna@bottega.it" "Re: The fresco" "I will be there."))))))

; §worlds
; A morning: two letters, one unseen, and a draft. A person answers «send»; every service agrees.
(claim a-morning World)
(define (a-morning r)
  (match r
    ((call service _)
     (if (same? service "mail/read") (just (gives this-morning))
         (if (same? service "mail/where") (just (gives (text "archive"))) (just (gives none)))))
    ((in-person _ choices) (match choices (nil nothing) ((:: c _) (just (gives (text c))))))
    ((enter what) (just (gives (text (concat "an answer to " what)))))
    (_ nothing)))

; The same, but the server cannot be reached, and whoever is asked to send is an agent.
(claim offline-agent World)
(define (offline-agent r)
  (match r
    ((call service _)
     (if (same? service "mail/sync") (just (refuses "the server does not answer")) (a-morning r)))
    ((in-person what _) (just (refuses (concat "only a person can answer «" (concat what "»")))))
    (_ (a-morning r))))
; §

; §examples
(claim at-start
  (≡ (session mail a-morning nil)
     "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco"))
(define at-start auto)

; A draft to answer the fresco: written by whoever presses r, sent by nobody.
(claim a-reply-is-a-draft
  (≡ (session mail a-morning (list (reply "1")))
     "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco\n» a draft to anna@bottega.it is in Drafts"))
(define a-reply-is-a-draft auto)

(claim a-person-sends
  (≡ (session mail a-morning (list (send "9")))
     "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco\n» sent to anna@bottega.it"))
(define a-person-sends auto)

; Offline, and asked by an agent: the page says the server did not answer, and nothing is sent.
(claim an-agent-does-not-send
  (≡ (session mail offline-agent (list (archive "2") (send "9")))
     "Inbox: 1 unseen, of 1 (not synchronized: the server does not answer)\nDec 05  anna@bottega.it  The fresco\nDrafts\nanna@bottega.it  Re: The fresco\n» archived\n» only a person can answer «Send «Re: The fresco» to anna@bottega.it?»"))
(define an-agent-does-not-send auto)
; §
