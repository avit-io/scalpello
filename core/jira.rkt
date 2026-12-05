#lang bottega
(require bottega/lib/text "../sdk/position.rkt" "../sdk/datum.rkt" "../sdk/request.rkt" "../mestica/plan.rkt" "../affresco/app.rkt" "../mestica/boundary.rkt"
         "../affresco/layout.rkt" "../affresco/session.rkt")
; The issues, from Emacs: the first application written on the layer of affresco/app.rkt.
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

(claim find (→ String (List Issue) (Maybe Issue)))
(define (find k is)
  (match is
    (nil nothing)
    ((:: i rest) (if (same? k (Issue.id i)) (just i) (find k rest)))))

; §model
; What the application knows, and what can happen.
(record Model
  (items (List Issue))
  (opened (Maybe String)))         ; the issue whose description is shown

(data Message
  (arrived (List Issue))           ; the world answered with the list
  (not-understood String)          ; the world answered something that does not have the expected shape
  (refused String)                 ; what was asked is not done: why
  (open String)                    ; RET on an issue
  (move String)                    ; s on an issue
  (moved String String)            ; the world confirms: the issue, the new status
  (reload))                        ; g
; §

(claim from-list (→ Datum Message))
(define (from-list d)
  (match (all-of issue-from d)
    (nothing (not-understood "the list of issues"))
    ((just is) (arrived is))))

(claim from-moved (→ Datum Message))
(define (from-moved d)
  (match d
    ((cell (text k) (cell (text s) none)) (moved k s))
    (_ (not-understood "the confirmation of the move"))))

; The only event: the buffer is reverted, g.
(claim heard (→ String Datum Message))
(define (heard _label _d) reload)

(claim read-the-list (Order Message))
(define read-the-list
  (asking (ask (call "jira/list" nil)) from-list refused))

; --- updating ---

(claim resting (→ Model (Step Model Message)))
(define (resting m) (step m nil))

(claim saying (→ Model String (Step Model Message)))
(define (saying m s) (step m (list (say s))))

(claim quoted (→ Status String))
(define (quoted s) (concat "«" (concat (name-of s) "»")))

; §move
; The world is asked to move an issue only with a Transition in hand.
(claim ask-to-move (→ Issue Transition (Cmd Message)))
(define (ask-to-move i t)
  (as from-moved (ask (call "jira/move" (list (text (Issue.id i)) (text (name-of (Transition.to t))))))))

(claim if-admitted (→ Issue Status (Maybe Transition) (Cmd Message)))
(define (if-admitted i a t)
  (match t
    (nothing (ret (refused (concat "from " (concat (quoted (Issue.status i))
                                                   (concat " one cannot go to " (quoted a)))))))
    ((just tr) (ask-to-move i tr))))
; §

(claim towards (→ Issue String (Maybe Status) (Cmd Message)))
(define (towards i name a)
  (match a
    (nothing (ret (refused (concat "«" (concat name "» is not a status")))))
    ((just st) (if-admitted i st (transition? (Issue.status i) st)))))

; §ask
; What follows the answer to «to which status?».
(claim after-the-choice (→ Issue Datum (Cmd Message)))
(define (after-the-choice i d)
  (match d
    ((text name) (towards i name (status-from name)))
    (_ (ret (not-understood "the choice")))))

; s on an issue: one plan. Ask to which status, offering only those the workflow allows going to;
; then, with the answer, move it, or say why not.
(claim ask-where (→ Model Issue (List Status) (Step Model Message)))
(define (ask-where m i where)
  (match where
    (nil (saying m (concat (Issue.id i)
                           (concat " is " (concat (quoted (Issue.status i)) ": it does not move any more")))))
    ((:: s rest)
     (step m (list (perform (recover (bind (ask (choose (concat "Move " (concat (Issue.id i) " to"))
                                                        (map name-of (:: s rest))))
                                           (after-the-choice i))
                                     (λ (why) (ret (refused why))))))))))
; §

(claim to-move (→ Model (Maybe Issue) (Step Model Message)))
(define (to-move m i)
  (match i
    (nothing (resting m))
    ((just x) (ask-where m x (next-statuses (Issue.status x))))))

(claim with-status (→ String Status Issue Issue))
(define (with-status k st i)
  (if (same? k (Issue.id i))
      (issue (Issue.id i) (Issue.title i) st (Issue.description i))
      i))

(claim confirmed (→ Model String (Maybe Status) (Step Model Message)))
(define (confirmed m k st)
  (match st
    (nothing (saying m "did not understand the new status"))
    ((just s)
     (step (model (map (with-status k s) (Model.items m)) (Model.opened m))
           (list (say (concat k (concat ": now " (quoted s)))))))))

; §update
(claim update (→ Model Message (Step Model Message)))
(define (update m msg)
  (match msg
    ((arrived is)    (resting (model is (Model.opened m))))
    ((not-understood what) (saying m (concat "did not understand " what)))
    ((refused why)   (saying m why))
    ((open k)        (resting (model (Model.items m) (toggle k (Model.opened m)))))
    ((move k)        (to-move m (find k (Model.items m))))
    ((moved k s)     (confirmed m k (status-from s)))
    (reload          (step m (list read-the-list)))))
; §

; --- rendering ---

; What a status means for whoever looks: only what is finished stands out.
(claim status-tone (→ Status Tone))
(define (status-tone s)
  (match s
    (done good)
    (_ neutral)))

; §render
; An issue on the page: its key, its status, its title; below, when open, its description.
(claim issue-entry (→ Issue (Entry Message)))
(define (issue-entry i)
  (entry (item (Issue.id i)
               (list (plain (Issue.id i))
                     (toned (status-tone (Issue.status i)) (name-of (Issue.status i)))
                     (plain (Issue.title i)))
               (list (action "RET" "open" (open (Issue.id i)))
                     (action "s" "move" (move (Issue.id i)))))
         (list (item (concat (Issue.id i) "/description")
                     (list (plain (Issue.description i)))
                     nil))))

(claim view (→ Model (Layout Message)))
(define (view m)
  (layout (list (heading (plain "My issues"))
                (table nil (map issue-entry (Model.items m)) (Model.opened m)))
          nil))

; g is Emacs's: the page is read again when its buffer is reverted.
(claim listening (→ Model (List Subscription)))
(define (listening _m) (list (on-revert "reload")))

(claim render (→ Model (Page Message)))
(define (render m) (lay-out (view m)))

(claim jira (App Model Message))
(define jira
  (app (step (model nil nothing) (list read-the-list))
       update
       render
       heard
       listening))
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

(claim confirm (→ (List Datum) (Maybe Datum)))
(define (confirm arguments)
  (match arguments
    ((:: k (:: s nil)) (just (cell k (cell s none))))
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
  (given
   (match r
     ((call service arguments)
      (if (same? service "jira/list")
          (just three-issues)
          (if (same? service "jira/move") (confirm arguments) nothing)))
     ((choose _ choices) (first-choice choices))
     (_ nothing))))

; The same, but it always answers questions with «done», whether it is among the choices or not.
(claim stubborn-jira World)
(define (stubborn-jira r)
  (match r
    ((choose _ _) (just (gives (text "done"))))
    (_ (fake-jira r))))
; §

; §examples
; At start the application asks for the list, and shows it.
(claim at-start-up
  (≡ (session jira fake-jira nil)
     "My issues\nAV-1  to do        The site does not build\nAV-2  in progress  The logo is crooked\nAV-3  done         Write the README"))
(define at-start-up auto)

; RET on an issue shows its description.
(claim one-opened
  (≡ (session jira fake-jira (list (open "AV-2")))
     "My issues\nAV-1  to do        The site does not build\nAV-2  in progress  The logo is crooked\n    The sphere sticks out of the block.\nAV-3  done         Write the README"))
(define one-opened auto)

; s moves it: it asks where, the world confirms, the list changes and it says so.
(claim one-moved
  (≡ (session jira fake-jira (list (move "AV-1")))
     "My issues\nAV-1  in progress  The site does not build\nAV-2  in progress  The logo is crooked\nAV-3  done         Write the README\n» AV-1: now «in progress»"))
(define one-moved auto)
; §

; §refusals
; If the answer is a status one cannot go to, nothing is asked of the world.
(claim no-skipping
  (≡ (session jira stubborn-jira (list (move "AV-1")))
     "My issues\nAV-1  to do        The site does not build\nAV-2  in progress  The logo is crooked\nAV-3  done         Write the README\n» from «to do» one cannot go to «done»"))
(define no-skipping auto)

; An issue that is done offers no status: the question is not even asked.
(claim done-stays-done
  (≡ (session jira fake-jira (list (move "AV-3")))
     "My issues\nAV-1  to do        The site does not build\nAV-2  in progress  The logo is crooked\nAV-3  done         Write the README\n» AV-3 is «done»: it does not move any more"))
(define done-stays-done auto)
; §
