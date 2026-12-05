#lang bottega
(require bottega/lib/text "../sdk/datum.rkt" "../sdk/request.rkt" "../mestica/plan.rkt"
         "../mestica/emacs.rkt" "../mestica/maildir.rkt" "../mestica/remote.rkt"
         "../affresco/app.rkt" "../affresco/layout.rkt" "../affresco/session.rkt")
; Mail: the letters that arrived, and the drafts.
;
; Everything here is a plan on the requests of the SDK: files inside the root of the mail, the
; program that synchronizes (mbsync, run by Emacs), a letter read and written as Emacs reads and
; writes it, the buffer where a person writes a long text. The Maildir is worked in
; mestica/maildir.rkt. The shell only says where the root is.
;
; Some things cannot be taken back. Archiving moves a file and looks for it where it went; nothing
; is ever deleted, and no request could. A letter is sent only after a question that only a
; person may answer, which names the recipients; the draft is then read again, and sent only if it
; still has them, and the very text that was checked is the one sent. An agent can read, archive
; and write drafts, and stops there.

; Where the mail is, and how it is kept in step: given by the shell when the page opens.
(record Config
  (root String)                    ; the root of the Maildir, as the shell names it
  (inbox (List String))
  (archive (List String))
  (drafts (List String))
  (sent (List String))
  (me String)                      ; the address the drafts are from
  (sync (List String)))            ; the program that synchronizes, and its arguments; none: nil

(record Letter
  (stored Stored)
  (parsed Parsed)
  (seen Bool))

(claim letter-id (→ Letter String))
(define (letter-id l) (stored-id (Letter.stored l)))

(record Mailbox
  (inbox (List Letter))
  (drafts (List Letter)))

; §model
(record Model
  (mail (Remote Mailbox))
  (warning (Maybe String))         ; what the last synchronization said, if it failed
  (opened (Maybe String)))         ; the letter whose text is shown

(data Message
  (arrived Mailbox (Maybe String))   ; synchronized and read; and why the sync failed, if it did
  (re-read Mailbox)                  ; read again, without synchronizing: the warning stays
  (not-read String)                  ; the folders could not be read: why
  (open String)                      ; RET on a letter
  (marked-seen String)               ; the letter is now seen, in its file too
  (archive String)                   ; a on a letter
  (archived String)                  ; it is in the archive: found there
  (reply String)                     ; r on a letter: a draft that answers it
  (write)                            ; w: a new draft
  (edit String)                      ; e on a draft: a buffer of its own
  (send String)                      ; s on a draft
  (said String)                      ; a plan ended with these words
  (changed)                          ; a file of the folders changed
  (reload))                          ; the buffer is reverted, g: synchronize, then read
; §

; --- reading ---

(claim newer? (→ Letter Letter Bool))
(define (newer? a b) (<? (Parsed.time (Letter.parsed b)) (Parsed.time (Letter.parsed a))))

(claim insert-by-date (→ Letter (List Letter) (List Letter)))
(define (insert-by-date l ls)
  (match ls
    (nil (list l))
    ((:: x rest) (if (newer? l x) (:: l (:: x rest)) (:: x (insert-by-date l rest))))))

(claim newest-first (→ (List Letter) (List Letter)))
(define (newest-first ls)
  (match ls
    (nil nil)
    ((:: l rest) (insert-by-date l (newest-first rest)))))

(claim letter-at (→ String Stored (Cmd Letter)))
(define (letter-at root s) (as (λ (p) (letter s p (seen-stored? s))) (read-letter root s)))

(claim letters-of (→ String (List String) (Cmd (List Letter))))
(define (letters-of root folder)
  (as newest-first (bind (stored-in root folder) (λ (ss) (each (map (letter-at root) ss))))))

(claim read-mailbox (→ Config (Cmd Mailbox)))
(define (read-mailbox c)
  (bind (letters-of (Config.root c) (Config.inbox c))
        (λ (inbox) (as (mailbox inbox) (letters-of (Config.root c) (Config.drafts c))))))

(claim last-line (→ (List String) String))
(define (last-line ls)
  (match ls
    (nil "")
    ((:: l rest) (match rest
                   (nil l)
                   (_ (if (same? (last-line rest) "") l (last-line rest)))))))

; What a synchronization says: nothing if it went well, else its last words.
(claim sync-said (→ Ran (Maybe String)))
(define (sync-said r)
  (if (nat=? (Ran.code r) 0) nothing (just (last-line (split (Ran.output r) "\n")))))

(claim synchronizing (→ (List String) (Cmd (Maybe String))))
(define (synchronizing command)
  (match command
    (nil (ret nothing))
    ((:: program arguments) (recover (as sync-said (running program arguments))
                                     (λ (why) (ret (just why)))))))

; §read
; g: synchronize, then read. A synchronization that fails is not a reason not to read what is
; here: it becomes a warning on the page.
(claim sync-and-read (→ Config (Order Message)))
(define (sync-and-read c)
  (asking (bind (synchronizing (Config.sync c))
                (λ (warning) (as (λ (box) (arrived box warning)) (read-mailbox c))))
          (λ (m) m)
          not-read))

; A file changed: what is here is read again, without asking the server.
(claim read-again (→ Config (Order Message)))
(define (read-again c) (asking (read-mailbox c) re-read not-read))
; §

; §archive
; a: the letter moves to the archive, and is looked for there. Nothing is deleted.
(claim found? (→ (Maybe Stored) Bool))
(define (found? s)
  (match s
    (nothing false)
    ((just _) true)))

(claim archiving (→ Config Stored (Cmd String)))
(define (archiving c s)
  (then (move-letter (Config.root c) s (Config.archive c) "")
        (guard (find-letter (Config.root c) (list (Config.archive c)) (stored-id s))
               found?
               "the letter is not in the archive after moving it"
               (λ (_) (ret (stored-id s))))))
; §

(claim joined (→ (List String) String))
(define (joined ss)
  (match ss
    (nil "")
    ((:: s rest) (match rest
                   (nil s)
                   (_ (concat s (concat ", " (joined rest))))))))

; §drafts
; A draft is a letter Emacs composes, put in the drafts. Anyone may write one, an agent too: it
; goes nowhere.
(claim drafting (→ Config (List String) String String String (Cmd String)))
(define (drafting c to subject answering body)
  (bind (composed (Config.me c) to subject answering body)
        (λ (text) (as (λ (_) (concat "a draft to " (concat (joined to) " is in Drafts")))
                      (put-letter (Config.root c) (Config.drafts c) "DS" text)))))

(claim re (→ String String))
(define (re subject)
  (if (same? (substring subject 0 3) "Re:") subject (concat "Re: " subject)))

(claim replying (→ Config Letter (Cmd String)))
(define (replying c l)
  (bind (worded (ask (enter (concat "Reply to " (Parsed.from (Letter.parsed l))))))
        (drafting c (list (Parsed.from (Letter.parsed l))) (re (Parsed.subject (Letter.parsed l)))
                  (Parsed.message-id (Letter.parsed l)))))

(claim writing (→ Config (Cmd String)))
(define (writing c)
  (bind (worded (ask (enter "To")))
        (λ (to) (bind (worded (ask (enter "Subject")))
                      (λ (subject) (bind (worded (ask (enter "Text")))
                                         (drafting c (list to) subject "")))))))
; §

; §send
; s on a draft: the question names what and to whom, and only a person may answer it. Then the
; draft is read again; if it still has those recipients, that very text is sent, and filed among
; the sent. The two checks are parameters, so the laws below can speak of every answer.
(claim send-question (→ String (List String) String))
(define (send-question subject to)
  (concat "Send «" (concat subject (concat "» to " (concat (joined to) "?")))))

(claim sending-by (→ (→ Datum Bool) (→ Datum Bool) String (List String) Stored String (List String)
                     (Cmd String)))
(define (sending-by send? same-to? root sent draft subject to)
  (bind (ask (in-person (send-question subject to) (list "send" "keep")))
        (λ (d) (if (send? d)
                   (bind (worded (ask (read-file (place-of root draft))))
                         (λ (t) (guard (ask (parse-letter t))
                                       same-to?
                                       "the recipients changed since they were confirmed"
                                       (λ (_) (then (ask (send-letter t))
                                                    (recover (as (λ (_) (concat "sent to " (joined to)))
                                                                 (ask (moving root draft sent "S")))
                                                             (λ (why) (ret (concat "sent, but not filed among the sent: " why)))))))))
                   (fail "not sent: the draft stays in Drafts")))))

(claim same-texts? (→ (List String) (List String) Bool))
(define (same-texts? a b)
  (match* (a b)
    ((nil nil) true)
    (((:: x xs) (:: y ys)) (if (same? x y) (same-texts? xs ys) false))
    ((_ _) false)))

(claim still-to? (→ (List String) Datum Bool))
(define (still-to? to d)
  (match (parsed-from d)
    (nothing false)
    ((just p) (same-texts? (Parsed.to p) to))))

(claim sending (→ Config Letter (Cmd String)))
(define (sending c l)
  (sending-by (same-datum? (text "send")) (still-to? (Parsed.to (Letter.parsed l)))
              (Config.root c) (Config.sent c) (Letter.stored l)
              (Parsed.subject (Letter.parsed l)) (Parsed.to (Letter.parsed l))))
; §

; --- updating ---

(claim find-in (→ String (List Letter) (Maybe Letter)))
(define (find-in id ls)
  (match ls
    (nil nothing)
    ((:: l rest) (if (same? id (letter-id l)) (just l) (find-in id rest)))))

(claim in-the-mail (→ (Remote Mailbox) (List Letter)))
(define (in-the-mail r)
  (match (known r)
    (nothing nil)
    ((just m) (++ (Mailbox.inbox m) (Mailbox.drafts m)))))

(claim marked (→ String Letter Letter))
(define (marked id l)
  (if (same? id (letter-id l)) (letter (Letter.stored l) (Letter.parsed l) true) l))

; Every letter of the inbox, the one marked seen. (Not written (map (marked id)): the backend binds
; the erased type arguments of a partial application, and Emacs's compiler rejects them unused.)
(claim mark-in (→ String (List Letter) (List Letter)))
(define (mark-in id ls) (map (marked id) ls))

(claim without (→ String (List Letter) (List Letter)))
(define (without id ls)
  (match ls
    (nil nil)
    ((:: l rest) (if (same? id (letter-id l)) (without id rest) (:: l (without id rest))))))

(claim on-inbox (→ (→ (List Letter) (List Letter)) Mailbox Mailbox))
(define (on-inbox f m) (mailbox (f (Mailbox.inbox m)) (Mailbox.drafts m)))

(claim with-mail (→ Model (Remote Mailbox) Model))
(define (with-mail m r) (model r (Model.warning m) (Model.opened m)))

(claim saying (→ Model String (Step Model Message)))
(define (saying m s) (step m (list (say s))))

(claim doing (→ Model (Cmd String) (Step Model Message)))
(define (doing m c) (step m (list (asking c said said))))

(claim with-letter (→ Model String (→ Letter (Step Model Message)) (Step Model Message)))
(define (with-letter m id k)
  (match (find-in id (in-the-mail (Model.mail m)))
    (nothing (step m nil))
    ((just l) (k l))))

; Opening an unseen letter marks it seen: in the model at once, in its file by a plan.
(claim opening (→ Config Model String Letter (Step Model Message)))
(define (opening c m id l)
  (step (model (Model.mail m) (Model.warning m) (toggle id (Model.opened m)))
        (if (Letter.seen l)
            nil
            (list (asking (move-letter (Config.root c) (Letter.stored l) (Stored.folder (Letter.stored l)) "S")
                          (λ (_) (marked-seen id))
                          said)))))

(claim to-send (→ Config Model Letter (Step Model Message)))
(define (to-send c m l)
  (match (Parsed.to (Letter.parsed l))
    (nil (saying m "the draft has no recipient"))
    (_ (doing m (sending c l)))))

; §update
(claim update (→ Config Model Message (Step Model Message)))
(define (update c m msg)
  (match msg
    ((arrived box warning) (step (model (now box (Model.mail m)) warning (Model.opened m)) nil))
    ((re-read box) (step (model (now box (Model.mail m)) (Model.warning m) (Model.opened m)) nil))
    ((not-read why) (saying (with-mail m (lost why (Model.mail m))) (concat "the mail cannot be read: " why)))
    ((open id) (with-letter m id (opening c m id)))
    ((marked-seen id) (step (with-mail m (amend (on-inbox (mark-in id)) (Model.mail m))) nil))
    ((archive id) (with-letter m id (λ (l) (step m (list (asking (archiving c (Letter.stored l)) archived said))))))
    ((archived id) (saying (with-mail m (amend (on-inbox (without id)) (Model.mail m))) "archived"))
    ((reply id) (with-letter m id (λ (l) (doing m (replying c l)))))
    (write (doing m (writing c)))
    ((edit id) (with-letter m id (λ (l) (step m (list (asking (edited (place-of (Config.root c) (Letter.stored l)))
                                                              (λ (_) (said "")) said))))))
    ((send id) (with-letter m id (to-send c m)))
    ((said s) (if (same? s "") (step m nil) (saying m s)))
    (changed (step m (list (read-again c))))
    (reload (step m (list (sync-and-read c))))))
; §

; --- rendering ---

(claim body-items (→ String Nat (List String) (List (Item Message))))
(define (body-items id n ls)
  (match ls
    (nil nil)
    ((:: l rest) (if (nat=? n 41)
                     (list (item (concat id "/more") (list (toned muted "...")) nil))
                     (:: (item (concat id (concat "/" (show n))) (list (plain l)) nil)
                         (body-items id (add1 n) rest))))))

(claim the-text (→ Letter (List (Item Message))))
(define (the-text l) (body-items (letter-id l) 1 (split (Parsed.body (Letter.parsed l)) "\n")))

(claim seen-tone (→ Bool Tone))
(define (seen-tone s) (if s muted neutral))

(claim letter-entry (→ Letter (Entry Message)))
(define (letter-entry l)
  (entry (item (letter-id l)
               (list (toned (seen-tone (Letter.seen l)) (Parsed.date (Letter.parsed l)))
                     (toned (seen-tone (Letter.seen l)) (Parsed.from (Letter.parsed l)))
                     (toned (seen-tone (Letter.seen l)) (Parsed.subject (Letter.parsed l))))
               (list (action "RET" "read" (open (letter-id l)))
                     (action "a" "archive" (archive (letter-id l)))
                     (action "r" "reply" (reply (letter-id l)))))
         (the-text l)))

(claim draft-entry (→ Letter (Entry Message)))
(define (draft-entry l)
  (entry (item (letter-id l)
               (list (plain (joined (Parsed.to (Letter.parsed l)))) (plain (Parsed.subject (Letter.parsed l))))
               (list (action "RET" "read" (open (letter-id l)))
                     (action "e" "edit" (edit (letter-id l)))
                     (action "s" "send" (send (letter-id l)))))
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

(claim folder-watch (→ String (List String) String Subscription))
(define (folder-watch root folder sub) (listen "changed" "files/watch" (:: root (++ folder (list sub)))))

; g synchronizes; a file that changes in the folders is heard.
(claim listening (→ Config Model (List Subscription)))
(define (listening c _m)
  (list (on-revert "reload")
        (folder-watch (Config.root c) (Config.inbox c) "new")
        (folder-watch (Config.root c) (Config.inbox c) "cur")
        (folder-watch (Config.root c) (Config.drafts c) "cur")))

(claim heard (→ String Datum Message))
(define (heard label _d) (if (same? label "reload") reload changed))

(claim mail-for (→ Config (App Model Message)))
(define (mail-for c)
  (app (step (model waiting nothing nothing) (list (sync-and-read c)))
       (update c)
       render
       heard
       (listening c)))

; For the shell: the page, given where things are.
(claim mail-on (→ String (List String) (List String) (List String) (List String) String (List String)
                  (App Model Message)))
(define (mail-on root inbox archive drafts sent me sync)
  (mail-for (config root inbox archive drafts sent me sync)))

; --- the laws of sending ---

; §send-laws
; What is proved is about the plan, for every answer: what is asked, in which order, and how it
; ends. Not that the server delivers.
(claim asked-whether (→ String (List String) Request))
(define (asked-whether subject to) (in-person (send-question subject to) (list "send" "keep")))

(claim reading-draft (→ String Stored Request))
(define (reading-draft root draft) (read-file (place-of root draft)))

; Refused, as an agent is refused: nothing is sent, nothing more is asked.
(claim refused-nothing-sent
  (Π ((root String) (sent (List String)) (draft Stored) (subject String) (to (List String))
      (because String) (rest (List Reply)))
    (≡ (run (sending-by (same-datum? (text "send")) (still-to? to) root sent draft subject to)
            (:: (refuses because) rest))
       (trace (stopped because) (list (asked-whether subject to)) rest))))
(define (refused-nothing-sent root sent draft subject to because rest) refl)

(claim kept-with (→ String (List String) Stored String (List String) Datum (List Reply) Bool Type))
(define (kept-with root sent draft subject to d rest b)
  (≡ (run (sending-by (λ (_) b) (still-to? to) root sent draft subject to) (:: (gives d) rest))
     (trace (stopped "not sent: the draft stays in Drafts") (list (asked-whether subject to)) rest)))

; Any answer but «send»: nothing is sent.
(claim kept
  (Π ((root String) (sent (List String)) (draft Stored) (subject String) (to (List String))
      (d Datum) (rest (List Reply)))
    (→ (≡ (same-datum? (text "send") d) false)
       (≡ (run (sending-by (same-datum? (text "send")) (still-to? to) root sent draft subject to)
               (:: (gives d) rest))
          (trace (stopped "not sent: the draft stays in Drafts") (list (asked-whether subject to))
                 rest)))))
(define (kept root sent draft subject to d rest no)
  (transport (sym no) (kept-with root sent draft subject to d rest) refl))

(claim changed-with (→ String (List String) Stored String (List String) Datum String Datum (List Reply)
                       Bool Type))
(define (changed-with root sent draft subject to d t p rest b)
  (≡ (run (sending-by (λ (_) true) (λ (_) b) root sent draft subject to)
          (:: (gives d) (:: (gives (text t)) (:: (gives p) rest))))
     (trace (stopped "the recipients changed since they were confirmed")
            (list (asked-whether subject to) (reading-draft root draft) (parse-letter t))
            rest)))

; «send», but the draft no longer has the recipients the question named: nothing is sent.
(claim changed-not-sent
  (Π ((root String) (sent (List String)) (draft Stored) (subject String) (to (List String))
      (d Datum) (t String) (p Datum) (rest (List Reply)))
    (→ (≡ (still-to? to p) false)
       (≡ (run (sending-by (λ (_) true) (still-to? to) root sent draft subject to)
               (:: (gives d) (:: (gives (text t)) (:: (gives p) rest))))
          (trace (stopped "the recipients changed since they were confirmed")
                 (list (asked-whether subject to) (reading-draft root draft) (parse-letter t))
                 rest)))))
(define (changed-not-sent root sent draft subject to d t p rest no)
  (transport (sym no) (changed-with root sent draft subject to d t p rest) refl))

(claim sent-with (→ String (List String) Stored String (List String) Datum String Datum Datum Datum
                    (List Reply) Bool Type))
(define (sent-with root sent draft subject to d t p s f rest b)
  (≡ (run (sending-by (λ (_) b) (λ (_) true) root sent draft subject to)
          (:: (gives d) (:: (gives (text t)) (:: (gives p) (:: (gives s) (:: (gives f) rest))))))
     (trace (done (concat "sent to " (joined to)))
            (list (asked-whether subject to) (reading-draft root draft) (parse-letter t)
                  (send-letter t) (moving root draft sent "S"))
            rest)))

; «send», and the draft still has its recipients: then, and only then, the letter goes, and the
; text sent is the very text that was read and checked.
(claim sent-as-checked
  (Π ((root String) (sent (List String)) (draft Stored) (subject String) (to (List String))
      (d Datum) (t String) (p Datum) (s Datum) (f Datum) (rest (List Reply)))
    (→ (≡ (same-datum? (text "send") d) true)
       (≡ (run (sending-by (same-datum? (text "send")) (λ (_) true) root sent draft subject to)
               (:: (gives d) (:: (gives (text t)) (:: (gives p) (:: (gives s) (:: (gives f) rest))))))
          (trace (done (concat "sent to " (joined to)))
                 (list (asked-whether subject to) (reading-draft root draft) (parse-letter t)
                       (send-letter t) (moving root draft sent "S"))
                 rest)))))
(define (sent-as-checked root sent draft subject to d t p s f rest yes)
  (transport (sym yes) (sent-with root sent draft subject to d t p s f rest) refl))
; §

; --- a fake Maildir, and sessions as examples ---

(claim here Config)
(define here (config "mail" (list "INBOX") (list "Archive") (list "Drafts") (list "Sent") "me@avit.io" nil))

(claim names (→ (List String) Datum))
(define (names ns) (items-datum (map text ns)))

(claim a-parsed (→ String String String String Nat String String Datum))
(define (a-parsed from to subject date time id body)
  (items-datum (list (text from) (names (list to)) (text subject) (text date) (number time) (text id)
                     (text body))))

(claim listing (→ (List String) Datum))
(define (listing steps)
  (if (same-texts? steps (list "INBOX" "new")) (names (list "1.a.host"))
      (if (same-texts? steps (list "INBOX" "cur")) (names (list "2.b.host:2,S"))
          (if (same-texts? steps (list "Drafts" "cur")) (names (list "9.c.host:2,DS"))
              (if (same-texts? steps (list "Archive" "cur")) (names (list "2.b.host:2,S")) none)))))

(claim parsing (→ String Datum))
(define (parsing t)
  (if (same? t "the fresco")
      (a-parsed "anna@bottega.it" "me@avit.io" "The fresco" "Dec 05" 2 "<fresco@bottega.it>"
                "The plaster is ready.\nCome tomorrow.")
      (if (same? t "the run")
          (a-parsed "ci@github.com" "me@avit.io" "Run failed" "Dec 04" 1 "<run@github.com>" "roundtrip: failed")
          (a-parsed "me@avit.io" "anna@bottega.it" "Re: The fresco" "" 0 "" "I will be there."))))

(claim file-text (→ String Datum))
(define (file-text name)
  (text (if (same? name "1.a.host") "the fresco" (if (same? name "2.b.host:2,S") "the run" "the draft"))))

(claim last-step (→ (List String) String))
(define (last-step ss)
  (match ss
    (nil "")
    ((:: s rest) (match rest
                   (nil s)
                   (_ (last-step rest))))))

; §worlds
; A morning: two letters, one unseen, and a draft; the files answer as a Maildir would, and a
; person answers «send».
(claim a-morning World)
(define (a-morning r)
  (match r
    ((list-files p) (just (gives (listing (Place.steps p)))))
    ((read-file p) (just (gives (file-text (last-step (Place.steps p))))))
    ((parse-letter t) (just (gives (parsing t))))
    ((compose-letter _ _ _ _ _) (just (gives (text "the reply"))))
    (fresh-name (just (gives (text "10.d.host"))))
    ((enter what) (just (gives (text (concat "an answer to " what)))))
    ((in-person _ choices) (match choices (nil nothing) ((:: c _) (just (gives (text c))))))
    (_ (just (gives none)))))

; The same, but whoever is asked to send is an agent, and the server cannot be reached.
(claim offline-agent World)
(define (offline-agent r)
  (match r
    ((in-person what _) (just (refuses (concat "only a person can answer «" (concat what "»")))))
    ((run-process _ _) (just (gives (items-datum (list (number 1) (text "connecting\nno route to host\n"))))))
    (_ (a-morning r))))
; §

(claim mail (App Model Message))
(define mail (mail-for here))

(claim with-sync (App Model Message))
(define with-sync (mail-for (config "mail" (list "INBOX") (list "Archive") (list "Drafts") (list "Sent")
                                    "me@avit.io" (list "mbsync" "-a"))))

; §examples
(claim at-start
  (≡ (session mail a-morning nil)
     "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco"))
(define at-start auto)

; A draft to answer the fresco: written by whoever presses r, sent by nobody.
(claim a-reply-is-a-draft
  (≡ (session mail a-morning (list (reply "1.a.host")))
     "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco\n» a draft to anna@bottega.it is in Drafts"))
(define a-reply-is-a-draft auto)

(claim a-person-sends
  (≡ (session mail a-morning (list (send "9.c.host")))
     "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco\n» sent to anna@bottega.it"))
(define a-person-sends auto)

; Offline, and asked by an agent: the page says why it is not synchronized, the letter is
; archived, and nothing is sent.
(claim an-agent-does-not-send
  (≡ (session with-sync offline-agent (list (archive "2.b.host") (send "9.c.host")))
     "Inbox: 1 unseen, of 1 (not synchronized: no route to host)\nDec 05  anna@bottega.it  The fresco\nDrafts\nanna@bottega.it  Re: The fresco\n» archived\n» only a person can answer «Send «Re: The fresco» to anna@bottega.it?»"))
(define an-agent-does-not-send auto)
; §
