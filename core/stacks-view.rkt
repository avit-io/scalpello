#lang bottega
(require bottega/lib/text "../sdk/position.rkt" "../sdk/datum.rkt" "../sdk/request.rkt" "../mestica/plan.rkt" "../affresco/app.rkt" "../mestica/boundary.rkt"
         "../affresco/layout.rkt" "../mestica/remote.rkt" "../affresco/session.rkt" "pledge.rkt" "stacks.rkt")
; The stacks, on every cluster at once: the federated view.
;
; The model of what runs on the clusters is in stacks.rkt. This is the page that shows it: for
; each stack what it does not guarantee, and a table with a row per component and a column per
; cluster, where each cell is the distance between what git declares and what is there. RET on a
; component shows, cluster by cluster, what is declared and what is observed.
;
; What is declared is changed in git, with a plan (stacks.rkt: changing): c on a component asks
; where and what, shows the change, and only if confirmed judges, writes, reads back and commits.
; The page does not repaint itself after it: it hears git, as for any other change.
;
; It does not ask again to know what changed. Once read, it listens: each cluster reports its own
; changes as they happen, and the page follows one component at a time. If a cluster stops
; reporting, what is shown is old, and the page says so. What git declares is files: when they
; change the page hears it, and reads again.

; --- the stacks, and how they arrive from the world ---
; The shell hands over what it read (git and the clusters) in the shapes stacks.rkt already reads
; one component at a time; here they are put together, and what cannot be read says why.

(claim both (→ (Read A) (Read (List A)) (Read (List A))))
(define (both x xs)
  (match* (x xs)
    (((read a) (read rest)) (read (:: a rest)))
    (((unreadable why) _) (unreadable why))
    ((_ (unreadable why)) (unreadable why))))

(claim all-read (→ (→ Datum (Read A)) Datum (Read (List A))))
(define (all-read item d)
  (match d
    (none (read nil))
    ((cell x rest) (both (item x) (all-read item rest)))
    (_ (unreadable "a list was expected"))))

(claim component-from (→ Datum (Read Component)))
(define (component-from d)
  (match d
    ((cell (text name) (cell (text kind) (cell declared (cell asked (cell observed none)))))
     (read-component name kind declared asked observed))
    (_ (unreadable "a component needs its name, its kind, and three states"))))

(claim placed (→ String String (Read (List Component)) (Read Placement)))
(define (placed cluster environment cs)
  (match cs
    ((read xs) (read (on-cluster cluster environment xs)))
    ((unreadable why) (unreadable (concat cluster (concat ": " why))))))

(claim placement-from (→ Datum (Read Placement)))
(define (placement-from d)
  (match d
    ((cell (text cluster) (cell (text environment) (cell cs none)))
     (placed cluster environment (all-read component-from cs)))
    (_ (unreadable "a cluster needs its name, its environment, and its components"))))

(claim pledge-with (→ (Maybe (List String)) (Read Pledge)))
(define (pledge-with words)
  (match words
    ((just (:: name requires)) (read (pledge-of name requires)))
    (_ (unreadable "a pledge needs its name, and the components it requires"))))

(claim pledge-from (→ Datum (Read Pledge)))
(define (pledge-from d) (pledge-with (all-of text-from d)))

(claim stack-with (→ String (Read (List Pledge)) (Read (List Placement)) (Read Stack)))
(define (stack-with name ps ds)
  (match* (ps ds)
    (((read pledges) (read placements)) (read (stack-of name pledges placements)))
    (((unreadable why) _) (unreadable (concat name (concat ": " why))))
    ((_ (unreadable why)) (unreadable (concat name (concat ", " why))))))

(claim stack-from (→ Datum (Read Stack)))
(define (stack-from d)
  (match d
    ((cell (text name) (cell ps (cell ds none)))
     (stack-with name (all-read pledge-from ps) (all-read placement-from ds)))
    (_ (unreadable "a stack needs its name, its pledges, and where it runs"))))

; §model
; Whether a reading is on its way. Asked again while one is, it is not asked twice: the one that
; arrives will be old, and one more follows it.
(data Asking
  (at-rest)
  (asked)
  (asked-again))

(record Model
  (stacks (Remote (List Stack)))        ; what is known of them, at this moment
  (asking Asking)
  (watching Bool)                       ; the clusters are being listened to
  (opened (Maybe String)))              ; the component whose states are shown

(data Message
  (arrived (List Stack))                ; git and the clusters were read
  (failed-to-read String)               ; they could not be: why
  (changed String String Datum Datum)   ; a cluster reports: the component, what it is asked, what is observed
  (watch-ended String)                  ; a cluster stopped reporting: why
  (declared-changed)                    ; what git declares changed: its files did
  (open String)                         ; RET on a component
  (change String (List String))         ; c on a component: its name, the clusters it is on
  (declared-in-git String)              ; a change was committed: its message
  (not-changed String)                  ; a change was not made: why
  (reload))                             ; the buffer is reverted: g
; §

(claim from-stacks (→ (Read (List Stack)) Message))
(define (from-stacks r)
  (match r
    ((read ss) (arrived ss))
    ((unreadable why) (failed-to-read why))))

; What a cluster reports: a change to one component, or, as a text, why it reports no more.
(claim from-change (→ Datum Message))
(define (from-change d)
  (match d
    ((text why) (watch-ended why))
    ((cell (text cluster) (cell (text name) (cell asked (cell observed none))))
     (changed cluster name asked observed))
    (_ (watch-ended "a change that cannot be understood"))))

; What is heard: the buffer reverted, the repository changed, a cluster reporting.
(claim heard (→ String Datum Message))
(define (heard label d)
  (if (same? label "reload")
      reload
      (if (same? label "declared")
          declared-changed
          (from-change d))))

; Reading the stacks is one plan: one request, its answer understood, or the reason it failed.
(claim read-again (Order Message))
(define read-again
  (asking (ask (call "stacks/read" nil)) (λ (d) (from-stacks (all-read stack-from d))) failed-to-read))

; §changes
; A component with what its cluster now reports. What git declares for it does not change here.
; ponytail: a report that cannot be read leaves the component as it was; say so, when it bites.
(claim renewed (→ Datum Datum Component Component))
(define (renewed asked observed c)
  (match (component-read (Component.name c) (Component.kind c)
                         (read (Component.declared c))
                         (declared-from (Component.kind c) asked)
                         (observed-from (Component.kind c) observed))
    ((read x) x)
    ((unreadable _) c)))

(claim renew-named (→ String Datum Datum Component Component))
(define (renew-named name asked observed c)
  (if (same? name (Component.name c)) (renewed asked observed c) c))

(claim renew-on (→ String String Datum Datum Placement Placement))
(define (renew-on cluster name asked observed d)
  (if (same? cluster (Placement.cluster d))
      (placement (Placement.cluster d) (Placement.environment d)
                 (map (renew-named name asked observed) (Placement.components d)))
      d))

(claim renew-in (→ String String Datum Datum Stack Stack))
(define (renew-in cluster name asked observed s)
  (stack (Stack.name s) (Stack.pledges s)
         (map (renew-on cluster name asked observed) (Stack.placements s))))

(claim renew-all (→ String String Datum Datum (List Stack) (List Stack)))
(define (renew-all cluster name asked observed ss)
  (map (renew-in cluster name asked observed) ss))
; §

; §update
; To read again: at once if nothing is on its way; otherwise after what is.
(claim ask-to-read (→ Model (Step Model Message)))
(define (ask-to-read m)
  (match (Model.asking m)
    (at-rest (step (model (Model.stacks m) asked (Model.watching m) (Model.opened m))
                   (list read-again)))
    (_ (step (model (Model.stacks m) asked-again (Model.watching m) (Model.opened m)) nil))))

; An answer came: if in the meantime it was asked again, one more reading follows.
(claim answered (→ Asking (Remote (List Stack)) Bool (Maybe String) (List (Order Message)) (Step Model Message)))
(define (answered was stacks watching opened saying)
  (match was
    (asked-again (step (model stacks asked watching opened) (++ saying (list read-again))))
    (_ (step (model stacks at-rest watching opened) saying))))

; §change
(claim one-to (→ Nat (List String)))             ; "1" … "n"
(define (one-to n)
  (match n
    (zero nil)
    ((add1 k) (++ (one-to k) (list (show (add1 k)))))))

(claim number-named (→ String Nat (Maybe Nat)))  ; which of 1 … n the text names
(define (number-named s n)
  (match n
    (zero nothing)
    ((add1 k) (if (same? s (show (add1 k))) (just (add1 k)) (number-named s k)))))

(claim image-of (→ Datum String))
(define (image-of d)
  (match d
    ((cell (text i) _) i)
    (_ "")))

(claim presence-of (→ Datum Datum))
(define (presence-of d)
  (match d
    ((cell _ (cell x none)) x)
    (_ none)))

(claim state (→ String Datum Datum))
(define (state i x) (cell (text i) (cell x none)))

; What is declared now, out of the answer of «stacks/declared-now»: environment, kind, state.
(claim old-of (→ Datum Datum))
(define (old-of d)
  (match d
    ((cell _ (cell _ (cell old none))) old)
    (_ none)))

; The new state, asked aspect by aspect: the replicas among those offered, an image or the reason
; of a pause as words.
(claim the-new (→ String Datum String (Cmd Datum)))
(define (the-new aspect old what)
  (if (same? aspect "image")
      (as (λ (i) (state i (presence-of old))) (worded (ask (enter (concat "New image of " what)))))
      (if (same? aspect "pause")
          (as (λ (why) (state (image-of old) (text why))) (worded (ask (enter (concat "Why pause " what)))))
          (bind (worded (ask (choose (concat "Replicas of " what) (one-to 9))))
                (λ (s) (match (number-named s 9)
                         (nothing (fail (concat s " is not a number of replicas")))
                         ((just n) (ret (state (image-of old) (number n))))))))))

(claim change-message (→ String String Datum String))
(define (change-message cluster name new)
  (concat cluster (concat "/" (concat name (concat ": " (declared-in-words new))))))

; Shown before anything is touched: only «yes» goes on, to the plan of stacks.rkt.
(claim confirmed-change (→ Capabilities String String Datum Datum (Cmd String)))
(define (confirmed-change f cluster name now new)
  (bind (worded (ask (choose (concat "Declare " (concat (change-message cluster name new) "?"))
                             (list "yes" "no"))))
        (λ (yes) (if (same? yes "yes")
                     (judged f cluster name new (change-message cluster name new) now)
                     (fail "nothing was changed")))))

; c on a component: where, what, the new value; then what is declared now, and the confirmation.
(claim change-here (→ Capabilities String (List String) (Cmd String)))
(define (change-here f name clusters)
  (bind (worded (ask (choose (concat "Change " (concat name " on")) clusters)))
        (λ (cluster)
          (bind (worded (ask (choose (concat "What of " (concat name (concat " on " cluster)))
                                     (list "replicas" "image" "pause"))))
                (λ (aspect)
                  (bind (ask (call "stacks/declared-now" (where-it-is cluster name)))
                        (λ (now)
                          (bind (the-new aspect (old-of now)
                                         (concat name (concat " on " (concat cluster (concat ", now "
                                           (declared-in-words (old-of now)))))))
                                (confirmed-change f cluster name now)))))))))
; §

(claim update (→ Capabilities Model Message (Step Model Message)))
(define (update f m msg)
  (match msg
    ((arrived ss)
     (answered (Model.asking m) (now ss (Model.stacks m)) true (Model.opened m) nil))
    ((failed-to-read why)
     (answered (Model.asking m) (lost why (Model.stacks m)) (Model.watching m) (Model.opened m)
               (list (say (concat "the stacks cannot be read: " why)))))
    ((changed cluster name asked-of-it observed)
     (step (model (amend (renew-all cluster name asked-of-it observed) (Model.stacks m))
                  (Model.asking m) (Model.watching m) (Model.opened m))
           nil))
    ((watch-ended why)
     (step (model (lost why (Model.stacks m)) (Model.asking m) false (Model.opened m))
           (list (say (concat "no longer listening: " why)))))
    ((open k)
     (step (model (Model.stacks m) (Model.asking m) (Model.watching m)
                  (toggle k (Model.opened m)))
           nil))
    ((change name clusters)
     (step m (list (asking (change-here f name clusters) declared-in-git not-changed))))
    ((declared-in-git message) (step m (list (say (concat "declared in git: " message)))))
    ((not-changed why) (step m (list (say why))))
    (declared-changed (ask-to-read m))
    (reload (ask-to-read m))))
; §

; --- in words ---

(claim kind-word (→ Kind String))
(define (kind-word g)
  (match g
    (service "service")
    (worker "worker")
    (job "job")))

(claim environment-word (→ Environment String))
(define (environment-word e)
  (match e
    (production "production")
    (staging "staging")))

(claim presence-words (→ Presence String))
(define (presence-words p)
  (match p
    ((active n) (concat (show n) " replicas"))
    ((paused why) (concat "paused: " why))))

(claim steady-words (→ Steady String))
(define (steady-words d)
  (concat (image-text (Steady.image d)) (concat ", " (presence-words (Steady.presence d)))))

(claim pause-words (→ (Maybe String) String))
(define (pause-words p)
  (match p
    (nothing "")
    ((just why) (concat ", paused: " why))))

(claim one-shot-words (→ OneShot String))
(define (one-shot-words d)
  (concat (image-text (OneShot.image d)) (pause-words (OneShot.pause d))))

(claim declared-words (Π ((g Kind)) (→ (Declared g) String)))
(define (declared-words g d)
  (match g
    (service (steady-words d))
    (worker (steady-words d))
    (job (one-shot-words d))))

(claim live-words (→ Live String))
(define (live-words o) (concat (Live.image o) (concat ", " (concat (show (Live.ready o)) " ready"))))

(claim outcome-word (→ Outcome String))
(define (outcome-word o)
  (match o
    (never-ran "never ran")
    (in-progress "in progress")
    (succeeded "succeeded")
    (failed "failed")))

(claim last-run-words (→ LastRun String))
(define (last-run-words o)
  (concat (LastRun.image o) (concat ", " (outcome-word (LastRun.outcome o)))))

(claim observed-words (Π ((g Kind)) (→ (Observed g) String)))
(define (observed-words g o)
  (match g
    (service (live-words o))
    (worker (live-words o))
    (job (last-run-words o))))

; §tones
; The distance between declared and observed, for whoever looks.
(claim health-tone (→ Health Tone))
(define (health-tone h)
  (match h
    (aligned good)
    (resting muted)
    (unsynced caution)
    (converging caution)
    (broken bad)))

(claim health-cell (→ Component Span))
(define (health-cell c) (toned (health-tone (health c)) (health-in-words c)))
; §

; --- the table: a row per component, a column per cluster ---

(claim member? (→ String (List String) Bool))
(define (member? s ss)
  (match ss
    (nil false)
    ((:: x rest) (or (same? s x) (member? s rest)))))

(claim add-new (→ String (List String) (List String)))
(define (add-new s ss) (if (member? s ss) ss (++ ss (list s))))

(claim names-in (→ (List Component) (List String) (List String)))
(define (names-in cs so-far)
  (match cs
    (nil so-far)
    ((:: c rest) (names-in rest (add-new (Component.name c) so-far)))))

; Every component of the stack, wherever it runs, in the order it first appears.
(claim names-across (→ (List Placement) (List String) (List String)))
(define (names-across ds so-far)
  (match ds
    (nil so-far)
    ((:: d rest) (names-across rest (names-in (Placement.components d) so-far)))))

(claim find-component (→ String (List Component) (Maybe Component)))
(define (find-component name cs)
  (match cs
    (nil nothing)
    ((:: c rest) (if (same? name (Component.name c)) (just c) (find-component name rest)))))

(claim cell-of (→ (Maybe Component) Span))
(define (cell-of c)
  (match c
    (nothing (toned muted "-"))
    ((just x) (health-cell x))))

; §table
; One cell per cluster: the health of the component there, or a dash where it does not run.
(claim cells-across (→ String (List Placement) (List Span)))
(define (cells-across name ds)
  (match ds
    (nil nil)
    ((:: d rest) (:: (cell-of (find-component name (Placement.components d)))
                     (cells-across name rest)))))

(claim cluster-names (→ (List Placement) (List Span)))
(define (cluster-names ds)
  (match ds
    (nil nil)
    ((:: d rest) (:: (toned muted (Placement.cluster d)) (cluster-names rest)))))
; §

(claim state-item (→ String Placement (Maybe Component) (List (Item Message))))
(define (state-item id d c)
  (match c
    (nothing nil)
    ((just x)
     (list (item (concat id (concat "@" (Placement.cluster d)))
                 (list (plain (Placement.cluster d))
                       (toned muted (environment-word (Placement.environment d)))
                       (plain (concat "declared " (declared-words (Component.kind x) (Component.declared x))))
                       (plain (concat "observed " (observed-words (Component.kind x) (Component.observed x))))
                       (health-cell x))
                 nil)))))

; Cluster by cluster, what is declared and what is observed.
(claim state-items (→ String String (List Placement) (List (Item Message))))
(define (state-items id name ds)
  (match ds
    (nil nil)
    ((:: d rest) (++ (state-item id d (find-component name (Placement.components d)))
                     (state-items id name rest)))))

(claim if-placed (→ (Maybe Component) String (List String) (List String)))
(define (if-placed c cluster others)
  (match c
    (nothing others)
    ((just _) (:: cluster others))))

; The clusters a component is on.
(claim placed-on (→ String (List Placement) (List String)))
(define (placed-on name ds)
  (match ds
    (nil nil)
    ((:: d rest) (if-placed (find-component name (Placement.components d)) (Placement.cluster d)
                            (placed-on name rest)))))

(claim component-entry (→ String (List Placement) String (Entry Message)))
(define (component-entry stack ds name)
  (entry (item (concat stack (concat "/" name))
               (:: (plain name) (cells-across name ds))
               (list (action "RET" "states" (open (concat stack (concat "/" name))))
                     (action "c" "change" (change name (placed-on name ds)))))
         (state-items (concat stack (concat "/" name)) name ds)))

(claim warning-notes (→ (List String) (List (Block Message))))
(define (warning-notes ws)
  (match ws
    (nil nil)
    ((:: w rest) (:: (note (toned bad (concat "  " w))) (warning-notes rest)))))

(claim stack-tone (→ (List String) Tone))
(define (stack-tone ws)
  (match ws
    (nil neutral)
    ((:: _ _) bad)))

; §stack
; A stack on the page: its name, what it does not guarantee, and its table.
(claim stack-blocks (→ (Maybe String) Stack (List (Block Message))))
(define (stack-blocks opened s)
  (:: (note (plain ""))
      (:: (heading (toned (stack-tone (warnings s)) (Stack.name s)))
          (++ (warning-notes (warnings s))
              (list (table (:: (plain "") (cluster-names (Stack.placements s)))
                           (map (component-entry (Stack.name s) (Stack.placements s))
                                (names-across (Stack.placements s) nil))
                           opened))))))
; §

(claim all-blocks (→ (Maybe String) (List Stack) (List (Block Message))))
(define (all-blocks opened ss)
  (match ss
    (nil nil)
    ((:: s rest) (++ (stack-blocks opened s) (all-blocks opened rest)))))

(claim all-warnings (→ (List Stack) (List String)))
(define (all-warnings ss)
  (match ss
    (nil nil)
    ((:: s rest) (++ (warnings s) (all-warnings rest)))))

; §headline
(claim counted (→ Nat String String))           ; "1 stack", "3 stacks"
(define (counted n what)
  (concat (show n) (concat " " (if (nat=? n 1) what (concat what "s")))))

(claim headline-of (→ Nat (List String) Span))
(define (headline-of total ws)
  (match ws
    (nil (toned good (concat (counted total "stack") ": every pledge holds")))
    ((:: _ _) (toned bad (concat (counted (length ws) "warning")
                                 (concat ", on " (counted total "stack")))))))

(claim headline (→ Model Span))
(define (headline m)
  (match (Model.stacks m)
    (waiting (toned muted "Stacks: reading..."))
    ((unread why) (toned bad (concat "The stacks cannot be read: " why)))
    ((fresh ss) (headline-of (length ss) (all-warnings ss)))
    ((stale ss why)
     (toned caution (concat (Span.text (headline-of (length ss) (all-warnings ss)))
                            (concat " (stale: " (concat why ")")))))))
; §

(claim stacks-or-none (→ (Maybe (List Stack)) (List Stack)))
(define (stacks-or-none ss)
  (match ss
    (nothing nil)
    ((just xs) xs)))

; §render
(claim view (→ Model (Layout Message)))
(define (view m)
  (layout (:: (heading (headline m))
              (all-blocks (Model.opened m) (stacks-or-none (known (Model.stacks m)))))
          nil))

(claim render (→ Model (Page Message)))
(define (render m) (lay-out (view m)))

; §listening
(claim clusters-in (→ (List Placement) (List String) (List String)))
(define (clusters-in ds so-far)
  (match ds
    (nil so-far)
    ((:: d rest) (clusters-in rest (add-new (Placement.cluster d) so-far)))))

(claim clusters-of (→ (List Stack) (List String) (List String)))
(define (clusters-of ss so-far)
  (match ss
    (nil so-far)
    ((:: s rest) (clusters-of rest (clusters-in (Stack.placements s) so-far)))))

(claim watch-of (→ String Subscription))
(define (watch-of cluster) (listen "changes" "stacks/watch" (list cluster)))

(claim watches (→ Bool (List Stack) (List Subscription)))
(define (watches on ss)
  (match on
    (true (map watch-of (clusters-of ss nil)))
    (false nil)))

; What the page listens to, as the model stands: the buffer being reverted and the files of what
; git declares, always; and, once the stacks are read, every cluster they run on. When a cluster
; stops reporting the page no longer listens to any, until it is read again: asking again is the
; user's, with g.
(claim listening (→ Model (List Subscription)))
(define (listening m)
  (:: (on-revert "reload")
      (:: (listen "declared" "stacks/declared" nil)
          (watches (Model.watching m) (stacks-or-none (known (Model.stacks m)))))))
; §

; The page, with what the adapter of the repository can write.
(claim fleet-for (→ Capabilities (App Model Message)))
(define (fleet-for f)
  (app (step (model waiting asked false nothing) (list read-again))
       (update f)
       render
       heard
       listening))

(claim fleet (App Model Message))
(define fleet (fleet-for in-house))
; §

; --- fake worlds, and sessions as examples ---

(claim items-datum (→ (List Datum) Datum))
(define (items-datum ds)
  (match ds
    (nil none)
    ((:: d rest) (cell d (items-datum rest)))))

(claim texts-datum (→ (List String) Datum))
(define (texts-datum ss)
  (match ss
    (nil none)
    ((:: s rest) (cell (text s) (texts-datum rest)))))

; A service as the shell hands it over: declared, asked of the cluster, observed.
(claim running (→ String String String Nat Nat Datum))
(define (running name kind image replicas ready)
  (items-datum (list (text name) (text kind)
                     (items-datum (list (text image) (number replicas)))
                     (items-datum (list (text image) (number replicas)))
                     (items-datum (list (number ready) (text image))))))

(claim pausing (→ String String String String Datum))
(define (pausing name kind image why)
  (items-datum (list (text name) (text kind)
                     (items-datum (list (text image) (text why)))
                     (items-datum (list (text image) (text why)))
                     (items-datum (list (number 0) (text image))))))

(claim on (→ String (List Datum) Datum))
(define (on cluster components)
  (items-datum (list (text cluster) (text "production") (items-datum components))))

(claim shop-on (→ Datum Datum Datum))
(define (shop-on eu us)
  (items-datum
   (list (items-datum (list (text "shop")
                            (items-datum (list (texts-datum (list "sell" "api" "checkout"))))
                            (items-datum (list eu us)))))))

(claim answering (→ Datum Request (Maybe Reply)))
(define (answering d r)
  (match r
    ((call _ _) (just (gives d)))
    (_ nothing)))

; §worlds
; The shop on two clusters, everything as declared; on us the queue is still coming up.
(claim a-good-day World)
(define (a-good-day r)
  (answering
   (shop-on (on "eu" (list (running "api" "service" "api:1.4.2" 3 3)
                           (running "checkout" "service" "checkout:2.0" 2 2)
                           (running "queue" "worker" "queue:0.9" 1 1)))
            (on "us" (list (running "api" "service" "api:1.4.2" 3 3)
                           (running "checkout" "service" "checkout:2.0" 2 2)
                           (running "queue" "worker" "queue:0.9" 1 0))))
   r))

; The checkout paused on both clusters, and no queue on us at all.
(claim maintenance World)
(define (maintenance r)
  (answering
   (shop-on (on "eu" (list (running "api" "service" "api:1.4.2" 3 3)
                           (pausing "checkout" "service" "checkout:2.0" "maintenance")
                           (running "queue" "worker" "queue:0.9" 1 1)))
            (on "us" (list (running "api" "service" "api:1.4.2" 3 3)
                           (pausing "checkout" "service" "checkout:2.0" "maintenance"))))
   r))

; A repository asked to change the api on eu: it is at 3 replicas, it is asked how many, and what
; is written reads back as READ-BACK. The other questions get their first choice.
(claim changing-to (→ String Datum World))
(define (changing-to replicas read-back r)
  (match r
    ((call service _)
     (if (same? service "stacks/declared-now")
         (just (gives (items-datum (list (text "production") (text "service")
                                         (items-datum (list (text "api:1.4.2") (number 3)))))))
         (if (same? service "stacks/read-back")
             (just (gives read-back))
             (if (same? service "stacks/read") (a-good-day r) (just (gives none))))))
    ((choose what choices)
     (if (same? what "Replicas of api on eu, now 3 replicas of api:1.4.2")
         (just (gives (text replicas)))
         (match choices
           (nil nothing)
           ((:: c _) (just (gives (text c)))))))
    ((enter _) nothing)))

; A cluster where the api is declared with a «latest» image.
(claim a-latest World)
(define (a-latest r)
  (answering
   (shop-on (on "eu" (list (running "api" "service" "api:latest" 3 3)))
            (on "us" nil))
   r))
; §

; §examples
; Every pledge holds; a component still converging is seen where it is.
(claim every-pledge-holds
  (≡ (session fleet a-good-day nil)
     "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging"))
(define every-pledge-holds auto)

; A pause on every cluster: the stack says what it no longer undertakes, above its table.
(claim what-is-not-guaranteed
  (≡ (session fleet maintenance nil)
     "1 warning, on 1 stack\n\nshop\n  does not undertake «sell»: paused checkout\n          eu       us\napi       aligned  aligned\ncheckout  resting  resting\nqueue     aligned  -"))
(define what-is-not-guaranteed auto)

; RET on a component: cluster by cluster, what is declared and what is observed.
(claim one-opened
  (≡ (session fleet a-good-day (list (open "shop/queue")))
     "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n    eu  production  declared queue:0.9, 1 replicas  observed queue:0.9, 1 ready  aligned\n    us  production  declared queue:0.9, 1 replicas  observed queue:0.9, 0 ready  converging"))
(define one-opened auto)

; What cannot be read is not shown as if it were fine: the page says where, and why.
(claim unreadable-says-where
  (≡ (session fleet a-latest nil)
     "The stacks cannot be read: shop, eu: api, in git: «api:latest» cannot be declared: an image needs a real version, not «latest»\n» the stacks cannot be read: shop, eu: api, in git: «api:latest» cannot be declared: an image needs a real version, not «latest»"))
(define unreadable-says-where auto)

; A cluster reports that the queue is now ready: the page follows, without reading again.
(claim the-page-follows
  (≡ (session fleet a-good-day
              (list (changed "us" "queue"
                             (items-datum (list (text "queue:0.9") (number 1)))
                             (items-datum (list (number 1) (text "queue:0.9"))))))
     "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  aligned"))
(define the-page-follows auto)

; A cluster stops reporting: what is shown is old, and the page says so.
(claim old-is-said-old
  (≡ (session fleet a-good-day (list (watch-ended "the watch on us ended")))
     "1 stack: every pledge holds (stale: the watch on us ended)\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n» no longer listening: the watch on us ended"))
(define old-is-said-old auto)

; Once read it listens to the clusters, and no longer when one of them falls silent.
(claim listens-once-read
  (≡ (listening (model (fresh (list (stack-of "shop" nil (list (on-cluster "eu" "production" nil)
                                                               (on-cluster "us" "production" nil)))))
                       at-rest true nothing))
     (list (on-revert "reload")
           (listen "declared" "stacks/declared" nil)
           (listen "changes" "stacks/watch" (list "eu"))
           (listen "changes" "stacks/watch" (list "us")))))
(define listens-once-read auto)

(claim not-before-reading
  (≡ (listening (model waiting asked false nothing))
     (list (on-revert "reload") (listen "declared" "stacks/declared" nil))))
(define not-before-reading auto)

; Told twice that git changed while a reading is on its way, it does not ask twice: it waits for
; the answer, and then reads once more.
(claim not-asked-twice
  (≡ (Step.orders (update in-house (model waiting asked false nothing) declared-changed)) nil))
(define not-asked-twice auto)

(claim once-more-after
  (≡ (Step.orders (update in-house (model waiting asked-again false nothing) (arrived nil)))
     (list read-again)))
(define once-more-after auto)
; §

; §changing
; c on the api, four replicas on eu: the change is shown, confirmed, judged, written, read back as
; it was asked, and committed. The page is as it was: it will hear git, not repaint itself.
(claim four-replicas
  (≡ (session fleet (changing-to "4" (items-datum (list (text "api:1.4.2") (number 4))))
              (list (change "api" (list "eu" "us"))))
     "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n» declared in git: eu/api: 4 replicas of api:1.4.2"))
(define four-replicas auto)

; One replica of a service in production: the rules say no, and nothing is written.
(claim one-replica-is-refused
  (≡ (session fleet (changing-to "1" none) (list (change "api" (list "eu" "us"))))
     "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n» forbidden: at least 2 replicas are needed here; to go below, declare a pause, with its reason"))
(define one-replica-is-refused auto)

; Written, but read back as something else: not committed, and the page says why.
(claim not-read-back
  (≡ (session fleet (changing-to "4" (items-datum (list (text "api:1.4.2") (number 3))))
              (list (change "api" (list "eu" "us"))))
     "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n» what was written does not read back as what was wanted"))
(define not-read-back auto)
; §
