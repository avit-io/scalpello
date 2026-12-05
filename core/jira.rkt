#lang bottega
(require bottega/lib/text "../sdk/position.rkt" "../sdk/app.rkt" "../sdk/session.rkt")
; The issues, from Emacs: the first application written on the layer of sdk/app.rkt.
; A list of issues; RET opens one, s moves it to another status, g reloads.
; There is no network here: the shell offers two services, "jira/list" and "jira/move", and
; who answers them (a real Jira, or a fake one) cannot be seen from here.

; §statuses
; The statuses of an issue, and the transitions the workflow allows.
(data Status
  (to-do)
  (in-progress)
  (in-review)
  (done))

(claim legal? (→ Status Status Bool))
(define (legal? from to)
  (match* (from to)
    ((to-do in-progress) true)
    ((in-progress in-review) true)
    ((in-progress to-do) true)
    ((in-review done) true)
    ((in-review in-progress) true)
    ((_ _) false)))

; A transition carries the proof that it is allowed. Only a transition can be asked of the
; world: a forbidden move does not even get to be a request.
(record Transition
  (from Status)
  (to Status)
  (admitted (So (legal? from to))))

(claim transition? (→ Status Status (Maybe Transition)))
(define (transition? from to)
  (decide (legal? from to)
          (λ (yes) (just (transition from to yes)))
          (λ (_) nothing)))
; §

(claim all-statuses (List Status))
(define all-statuses (list to-do in-progress in-review done))

(claim next-statuses (→ Status (List Status)))
(define (next-statuses s) (filter (legal? s) all-statuses))

(claim name-of (→ Status String))
(define (name-of s)
  (match s
    (to-do "to do")
    (in-progress "in progress")
    (in-review "in review")
    (done "done")))

(claim find-status (→ String (List Status) (Maybe Status)))
(define (find-status name ss)
  (match ss
    (nil nothing)
    ((:: s rest) (if (same? name (name-of s)) (just s) (find-status name rest)))))

(claim status-from (→ String (Maybe Status)))
(define (status-from name) (find-status name all-statuses))

; --- the issues, and how they arrive from the world ---

(record Issue
  (id String)
  (title String)
  (status Status)
  (description String))

; From the world comes any datum; it becomes an issue only if it has the shape, and a status we
; know. The check is at the boundary: inside, an Issue is always an issue.
(claim issue-with (→ String String String (Maybe Status) (Maybe Issue)))
(define (issue-with k t d s)
  (match s
    (nothing nothing)
    ((just st) (just (issue k t st d)))))

(claim issue-from (→ Datum (Maybe Issue)))
(define (issue-from d)
  (match d
    ((cell (text k) (cell (text t) (cell (text s) (cell (text descr) none))))
     (issue-with k t descr (status-from s)))
    (_ nothing)))

(claim together (→ (Maybe Issue) (Maybe (List Issue)) (Maybe (List Issue))))
(define (together i is)
  (match* (i is)
    (((just x) (just xs)) (just (:: x xs)))
    ((_ _) nothing)))

(claim list-from (→ Datum (Maybe (List Issue))))
(define (list-from d)
  (match d
    (none (just nil))
    ((cell x rest) (together (issue-from x) (list-from rest)))
    (_ nothing)))

(claim find (→ String (List Issue) (Maybe Issue)))
(define (find k is)
  (match is
    (nil nothing)
    ((:: i rest) (if (same? k (Issue.id i)) (just i) (find k rest)))))

; §model
; What the application knows, and what can happen.
(record Model
  (items (List Issue))
  (opened (Maybe String))          ; the issue whose description is shown
  (moving (Maybe String)))      ; the issue for which «to which status?» was asked

(data Message
  (arrived (List Issue))          ; the world answered with the list
  (not-understood String)              ; the world answered something that does not have the expected shape
  (open String)                    ; RET on an issue
  (move String)                  ; s on an issue
  (chosen String)                  ; the answer to «to which status?»
  (moved String String)         ; the world confirms: the issue, the new status
  (reload))                      ; g
; §

(claim from-list (→ Datum Message))
(define (from-list d)
  (match (list-from d)
    (nothing (not-understood "the list of issues"))
    ((just is) (arrived is))))

(claim from-choice (→ Datum Message))
(define (from-choice d)
  (match d
    ((text s) (chosen s))
    (_ (not-understood "the choice"))))

(claim from-moved (→ Datum Message))
(define (from-moved d)
  (match d
    ((cell (text k) (cell (text s) none)) (moved k s))
    (_ (not-understood "the confirmation of the move"))))

(claim from-world (→ String Datum Message))
(define (from-world label d)
  (if (same? label "list")
      (from-list d)
      (if (same? label "choice")
          (from-choice d)
          (if (same? label "moved")
              (from-moved d)
              (not-understood label)))))

; --- updating ---

(claim resting (→ Model (Step Model)))
(define (resting m) (step m nil))

(claim saying (→ Model String (Step Model)))
(define (saying m s) (step m (list (say s))))

(claim toggle (→ String (Maybe String) (Maybe String)))
(define (toggle k opened)
  (match opened
    (nothing (just k))
    ((just j) (if (same? j k) nothing (just k)))))

(claim quoted (→ Status String))
(define (quoted s) (concat "«" (concat (name-of s) "»")))

; s on an issue: ask to which status, offering only those the workflow allows going to.
(claim ask-where (→ Model Issue (List Status) (Step Model)))
(define (ask-where m i locate)
  (match locate
    (nil (saying m (concat (Issue.id i)
                            (concat " is " (concat (quoted (Issue.status i)) ": it does not move any more")))))
    ((:: s rest)
     (step (model (Model.items m) (Model.opened m) (just (Issue.id i)))
            (list (ask "choice"
                           (concat "Move " (concat (Issue.id i) " to"))
                           (map name-of (:: s rest))))))))

; §move
; The world is asked only with a Transition in hand.
(claim ask-to-move (→ Issue Transition Request))
(define (ask-to-move i t)
  (call "moved" "jira/move" (list (Issue.id i) (name-of (Transition.to t)))))

(claim if-admitted (→ Model Issue Status (Maybe Transition) (Step Model)))
(define (if-admitted m i a t)
  (match t
    (nothing (saying m (concat "from " (concat (quoted (Issue.status i))
                                              (concat " one cannot go to " (quoted a))))))
    ((just tr) (step m (list (ask-to-move i tr))))))
; §

(claim towards (→ Model Issue String (Maybe Status) (Step Model)))
(define (towards m i name a)
  (match a
    (nothing (saying m (concat "«" (concat name "» is not a status"))))
    ((just st) (if-admitted m i st (transition? (Issue.status i) st)))))

(claim with-the-issue (→ Model String (Maybe Issue) (Step Model)))
(define (with-the-issue m name i)
  (match i
    (nothing (resting m))
    ((just x) (towards m x name (status-from name)))))

(claim with-the-choice (→ Model String (Maybe String) (Step Model)))
(define (with-the-choice m name k)
  (match k
    (nothing (resting m))
    ((just id)
     (with-the-issue (model (Model.items m) (Model.opened m) nothing)
                   name
                   (find id (Model.items m))))))

(claim to-move (→ Model (Maybe Issue) (Step Model)))
(define (to-move m i)
  (match i
    (nothing (resting m))
    ((just x) (ask-where m x (next-statuses (Issue.status x))))))

(claim with-status (→ String Status Issue Issue))
(define (with-status k st i)
  (if (same? k (Issue.id i))
      (issue (Issue.id i) (Issue.title i) st (Issue.description i))
      i))

(claim confirmed (→ Model String (Maybe Status) (Step Model)))
(define (confirmed m k st)
  (match st
    (nothing (saying m "did not understand the new status"))
    ((just s)
     (step (model (map (with-status k s) (Model.items m)) (Model.opened m) nothing)
            (list (say (concat k (concat ": now " (quoted s)))))))))

; §update
(claim update (→ Model Message (Step Model)))
(define (update m msg)
  (match msg
    ((arrived is)    (resting (model is (Model.opened m) nothing)))
    ((not-understood what) (saying m (concat "did not understand " what)))
    ((open k)         (resting (model (Model.items m) (toggle k (Model.opened m)) (Model.moving m))))
    ((move k)       (to-move m (find k (Model.items m))))
    ((chosen name)    (with-the-choice m name (Model.moving m)))
    ((moved k s)   (confirmed m k (status-from s)))
    (reload         (step m (list (call "list" "jira/list" nil))))))
; §

; --- rendering ---

(claim pad (→ String Nat String))            ; s, and spaces up to n characters
(define (pad s n) (concat s (substring "                    " 0 (∸ n (string-length s)))))

(claim rows-of-issue (→ Issue (Maybe String) (List (Row Message))))
(define (rows-of-issue i opened)
  (:: (row (Issue.id i)
            (concat (pad (Issue.id i) 6)
                    (concat (pad (name-of (Issue.status i)) 14) (Issue.title i)))
            (list (action "RET" "open" (open (Issue.id i)))
                  (action "s" "move" (move (Issue.id i)))))
      (match opened
        (nothing nil)
        ((just k) (if (same? k (Issue.id i))
                      (list (row (concat k "/description")
                                  (concat "      " (Issue.description i))
                                  nil))
                      nil)))))

(claim rows-of (→ (List Issue) (Maybe String) (List (Row Message))))
(define (rows-of is opened)
  (match is
    (nil nil)
    ((:: i rest) (++ (rows-of-issue i opened) (rows-of rest opened)))))

; §render
(claim render (→ Model (Screen Message)))
(define (render m)
  (screen "My issues"
           (rows-of (Model.items m) (Model.opened m))
           (list (action "g" "reload" reload))))

(claim jira (App Model Message))
(define jira
  (app (step (model nil nothing nothing) (list (call "list" "jira/list" nil)))
       update
       render
       from-world))
; §

; --- a fake world, and sessions as examples ---

(claim entry (→ String String String String Datum))
(define (entry k t s d)
  (cell (text k) (cell (text t) (cell (text s) (cell (text d) none)))))

(claim three-issues Datum)
(define three-issues
  (cell (entry "AV-1" "The site does not build" "to do" "The flake.lock is missing.")
          (cell (entry "AV-2" "The logo is crooked" "in progress" "The sphere sticks out of the block.")
                  (cell (entry "AV-3" "Write the README" "done" "Done in December.")
                          none))))

(claim confirm (→ (List String) (Maybe Datum)))
(define (confirm arguments)
  (match arguments
    ((:: k (:: s nil)) (just (cell (text k) (cell (text s) none))))
    (_ nothing)))

(claim first-choice (→ (List String) (Maybe Datum)))
(define (first-choice choices)
  (match choices
    (nil nothing)
    ((:: s _) (just (text s)))))

; §world
; A fake Jira: it has three issues, confirms every move, and answers questions with the first choice.
(claim fake-jira World)
(define (fake-jira r)
  (match r
    ((call _ service arguments)
     (if (same? service "jira/list")
         (just three-issues)
         (if (same? service "jira/move") (confirm arguments) nothing)))
    ((ask _ _ choices) (first-choice choices))
    ((say _) nothing)))

; The same, but it always answers questions with «done», whether it is among the choices or not.
(claim stubborn-jira World)
(define (stubborn-jira r)
  (match r
    ((ask _ _ _) (just (text "done")))
    (_ (fake-jira r))))
; §

; §examples
; At start the application asks for the list, and shows it.
(claim at-start-up
  (≡ (session jira fake-jira nil)
     "My issues\nAV-1  to do         The site does not build\nAV-2  in progress   The logo is crooked\nAV-3  done          Write the README"))
(define at-start-up auto)

; RET on an issue shows its description.
(claim one-opened
  (≡ (session jira fake-jira (list (open "AV-2")))
     "My issues\nAV-1  to do         The site does not build\nAV-2  in progress   The logo is crooked\n      The sphere sticks out of the block.\nAV-3  done          Write the README"))
(define one-opened auto)

; s moves it: it asks where, the world confirms, the list changes and it says so.
(claim one-moved
  (≡ (session jira fake-jira (list (move "AV-1")))
     "My issues\nAV-1  in progress   The site does not build\nAV-2  in progress   The logo is crooked\nAV-3  done          Write the README\n» AV-1: now «in progress»"))
(define one-moved auto)
; §

; §refusals
; If the answer is a status one cannot go to, nothing is asked of the world.
(claim no-skipping
  (≡ (session jira stubborn-jira (list (move "AV-1")))
     "My issues\nAV-1  to do         The site does not build\nAV-2  in progress   The logo is crooked\nAV-3  done          Write the README\n» from «to do» one cannot go to «done»"))
(define no-skipping auto)

; An issue that is done offers no status: the question is not even asked.
(claim done-stays-done
  (≡ (session jira fake-jira (list (move "AV-3")))
     "My issues\nAV-1  to do         The site does not build\nAV-2  in progress   The logo is crooked\nAV-3  done          Write the README\n» AV-3 is «done»: it does not move any more"))
(define done-stays-done auto)
; §
