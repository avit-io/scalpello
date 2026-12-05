#lang bottega
(require bottega/lib/text "../sdk/position.rkt" "../sdk/app.rkt" "../sdk/boundary.rkt"
         "../sdk/layout.rkt" "../sdk/session.rkt" "pledge.rkt" "stacks.rkt")
; The stacks, on every cluster at once: the federated view.
;
; The model of what runs on the clusters is in stacks.rkt. This is the page that shows it: for
; each stack what it does not guarantee, and a table with a row per component and a column per
; cluster, where each cell is the distance between what git declares and what is there. RET on a
; component shows, cluster by cluster, what is declared and what is observed.
;
; It only looks. What is declared is changed in git, and that road is in the shell
; (scalpello-stacks-change); the page will get its keys for it.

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
(record Model
  (stacks (Maybe (List Stack)))         ; nothing: not read yet
  (trouble (Maybe String))              ; why the last reading failed, if it did
  (opened (Maybe String)))              ; the component whose states are shown

(data Message
  (arrived (List Stack))                ; git and the clusters were read
  (failed-to-read String)               ; they could not be: why
  (open String)                         ; RET on a component
  (reload))                             ; g
; §

; The shell answers a text when it could not read: the reason.
(claim from-stacks (→ (Read (List Stack)) Message))
(define (from-stacks r)
  (match r
    ((read ss) (arrived ss))
    ((unreadable why) (failed-to-read why))))

(claim from-world (→ String Datum Message))
(define (from-world _label d)
  (match d
    ((text why) (failed-to-read why))
    (_ (from-stacks (all-read stack-from d)))))

(claim read-again Request)
(define read-again (call "stacks" "stacks/read" nil))

; §update
(claim update (→ Model Message (Step Model)))
(define (update m msg)
  (match msg
    ((arrived ss) (step (model (just ss) nothing (Model.opened m)) nil))
    ((failed-to-read why)
     (step (model (Model.stacks m) (just why) (Model.opened m))
           (list (say (concat "the stacks cannot be read: " why)))))
    ((open k) (step (model (Model.stacks m) (Model.trouble m) (toggle k (Model.opened m))) nil))
    (reload (step m (list read-again)))))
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

(claim component-entry (→ String (List Placement) String (Entry Message)))
(define (component-entry stack ds name)
  (entry (item (concat stack (concat "/" name))
               (:: (plain name) (cells-across name ds))
               (list (action "RET" "states" (open (concat stack (concat "/" name))))))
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
  (match* ((Model.stacks m) (Model.trouble m))
    ((nothing nothing) (toned muted "Stacks: reading..."))
    ((nothing (just why)) (toned bad (concat "The stacks cannot be read: " why)))
    (((just ss) nothing) (headline-of (length ss) (all-warnings ss)))
    (((just ss) (just why))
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
              (all-blocks (Model.opened m) (stacks-or-none (Model.stacks m))))
          (list (action "g" "reload" reload))))

(claim render (→ Model (Page Message)))
(define (render m) (lay-out (view m)))

(claim fleet (App Model Message))
(define fleet
  (app (step (model nothing nothing nothing) (list read-again))
       update
       render
       from-world))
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

(claim answering (→ Datum Request (Maybe Datum)))
(define (answering d r)
  (match r
    ((call _ _ _) (just d))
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
; §
