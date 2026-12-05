#lang bottega
(require bottega/lib/text "../sdk/position.rkt" "../sdk/datum.rkt" "../sdk/request.rkt" "../mestica/plan.rkt" "pledge.rkt")
; The model of what runs on the clusters: the types and the rules. What touches the world (the
; cluster reader, the repository adapter) is in lisp/scalpello-stacks.el, and calls this module.
;
; The words. A STACK is what gets delivered whole: what ArgoCD calls an Application. It is made
; of COMPONENTS, and every component has a KIND, which says what «being well» means for it:
;
;   service    always runs and answers someone
;   worker     always runs and works on its own (it consumes a queue, for instance)
;   job        starts, ends, and what counts is how it ended
;
; There are two states, and they have different types. The DECLARED is what is written in git: it
; is the only thing one changes, with a commit, and ArgoCD brings it to the clusters. The OBSERVED
; is what the clusters say of themselves: it is only read. A cluster is never touched from here.
;
; What is forbidden cannot be written (a «latest» image, fewer replicas than the minimum without
; a declared pause). What is risky can be written, but the stack warns: if a change removes
; something the stack pledges, it says so beforehand.

; §images
; A declared image has a name and a real version: neither empty nor «latest». There is no way to
; build one that is not so. What is observed, instead, is any text: anything may be running on a
; cluster, and it is good to be able to see it.
(claim real-version? (→ String Bool))
(define (real-version? v) (and (not (same? v "")) (not (same? v "latest"))))

(record Image
  (name String)
  (version String)
  (real (So (real-version? version))))

(claim image-text (→ Image String))
(define (image-text i) (concat (Image.name i) (concat ":" (Image.version i))))

; From the text "name:version", if it is an image that can be declared.
(claim with-version (→ String String (Maybe Image)))
(define (with-version n v)
  (decide (real-version? v)
          (λ (yes) (just (image n v yes)))
          (λ (_) nothing)))

(claim image-from-parts (→ (List String) (Maybe Image)))
(define (image-from-parts ps)
  (match ps
    ((:: n (:: v nil)) (with-version n v))
    (_ nothing)))

(claim image-from (→ String (Maybe Image)))
(define (image-from source) (image-from-parts (split source ":")))
; §

; §kinds
(data Kind
  (service)
  (worker)
  (job))

; What always runs either has active replicas, or is paused: and a pause is declared, with its reason.
(data Presence
  (active Nat)
  (paused String))

(record Steady
  (image Image)
  (presence Presence))

; What starts and ends: which image, and the pause, if declared.
(record OneShot
  (image Image)
  (pause (Maybe String)))

; The declared state depends on the kind: for a job the replicas cannot even be written.
(claim Declared (→ Kind Type))
(define (Declared g)
  (match g
    (service Steady)
    (worker Steady)
    (job OneShot)))
; §

; §observed
(record Live
  (ready Nat)            ; the replicas answering now
  (image String))

(data Outcome
  (never-ran)
  (in-progress)
  (succeeded)
  (failed))

(record LastRun
  (outcome Outcome)           ; how it ended last time
  (image String))

(claim Observed (→ Kind Type))
(define (Observed g)
  (match g
    (service Live)
    (worker Live)
    (job LastRun)))

(record Component
  (name String)
  (kind Kind)
  (declared (Declared kind))
  (synced Bool)                  ; ArgoCD has already brought to the cluster what git declares
  (observed (Observed kind)))
; §

; §health
; The distance between what is declared and what is there, in one word.
(data Health
  (aligned)
  (resting)                 ; paused, as declared
  (unsynced)      ; git has changed, the cluster has not received it yet
  (converging)        ; the cluster has received it and is getting there
  (broken))

(claim health-steady (→ Steady Live Health))
(define (health-steady d o)
  (match (Steady.presence d)
    ((paused _) (if (nat=? (Live.ready o) 0) resting converging))
    ((active n) (if (and (nat=? n (Live.ready o))
                         (same? (image-text (Steady.image d)) (Live.image o)))
                    aligned
                    converging))))

(claim health-one-shot (→ OneShot LastRun Health))
(define (health-one-shot d o)
  (match (LastRun.outcome o)
    (failed broken)
    (in-progress converging)
    (succeeded (if (same? (image-text (OneShot.image d)) (LastRun.image o)) aligned converging))
    (never-ran (match (OneShot.pause d)
                   (nothing converging)
                   ((just _) resting)))))

(claim health-by-kind (Π ((g Kind)) (→ (Declared g) (Observed g) Health)))
(define (health-by-kind g d o)
  (match g
    (service (health-steady d o))
    (worker (health-steady d o))
    (job (health-one-shot d o))))

(claim health (→ Component Health))
(define (health c)
  (if (Component.synced c)
      (health-by-kind (Component.kind c) (Component.declared c) (Component.observed c))
      unsynced))
; §

; §rules
; A cluster has an environment, and the minimum of replicas depends on it and on the kind.
(data Environment
  (production)
  (staging))

(claim minimum (→ Environment Kind Nat))
(define (minimum a g)
  (match* (a g)
    ((production service) 2)
    ((production worker) 1)
    ((_ _) 0)))

; There is one way only to go below the minimum: declaring the pause, and saying why.
(claim presence-allowed? (→ Nat Presence Bool))
(define (presence-allowed? m p)
  (match p
    ((active n) (≤? m n))
    ((paused reason) (not (same? reason "")))))

(claim allowed? (Π ((a Environment) (g Kind)) (→ (Declared g) Bool)))
(define (allowed? a g d)
  (match g
    (service (presence-allowed? (minimum a service) (Steady.presence d)))
    (worker (presence-allowed? (minimum a worker) (Steady.presence d)))
    (job true)))

; A change is a new declared state with the proof that the rules allow it. Only a change can be
; written to git: a forbidden state does not get to be a commit.
(record (Change (a Environment) (g Kind))
  (new (Declared g))
  (allowed (So (allowed? a g new))))

(claim change? (Π ((a Environment) (g Kind) (d (Declared g))) (Maybe (Change a g))))
(define (change? a g d)
  (decide (allowed? a g d)
          (λ (yes) (just (change d yes)))
          (λ (_) nothing)))

; When a change does not pass, the rule is said in words.
(claim rule (→ Environment Kind String))
(define (rule a g)
  (concat "at least "
          (concat (show (minimum a g))
                  " replicas are needed here; to go below, declare a pause, with its reason")))
; §

; §stacks
; A stack lives on several clusters, and on each it has its components: this is the federated view.
(record Placement
  (cluster String)
  (environment Environment)
  (components (List Component)))

; What a stack pledges is written in pledge.rkt: the same pledges are looked at from the edge.
(record Stack
  (name String)
  (pledges (List Pledge))
  (placements (List Placement)))
; §

; §pledges
; A component «is there» in two senses: because it is declared active, or because it answers now.
(claim declared-active? (Π ((g Kind)) (→ (Declared g) Bool)))
(define (declared-active? g d)
  (match g
    (service (match (Steady.presence d) ((active n) (≤? 1 n)) ((paused _) false)))
    (worker (match (Steady.presence d) ((active n) (≤? 1 n)) ((paused _) false)))
    (job (match (OneShot.pause d) (nothing true) ((just _) false)))))

(claim observed-alive? (Π ((g Kind)) (→ (Observed g) Bool)))
(define (observed-alive? g o)
  (match g
    (service (≤? 1 (Live.ready o)))
    (worker (≤? 1 (Live.ready o)))
    (job (match (LastRun.outcome o) (failed false) (_ true)))))

(claim pledged? (→ Component Bool))
(define (pledged? c) (declared-active? (Component.kind c) (Component.declared c)))

(claim kept? (→ Component Bool))
(define (kept? c) (observed-alive? (Component.kind c) (Component.observed c)))

; Among these components, is there one with that name that passes the test?
(claim among-these? (→ (→ Component Bool) String (List Component) Bool))
(define (among-these? p name cs)
  (match cs
    (nil false)
    ((:: c rest) (or (and (same? name (Component.name c)) (p c)) (among-these? p name rest)))))

(claim production? (→ Environment Bool))
(define (production? a) (match a (production true) (staging false)))

; One production cluster is enough: that is what federation adds.
(claim somewhere? (→ (→ Component Bool) String (List Placement) Bool))
(define (somewhere? p name ds)
  (match ds
    (nil false)
    ((:: d rest)
     (or (and (production? (Placement.environment d))
              (among-these? p name (Placement.components d)))
         (somewhere? p name rest)))))

(claim keeping (→ Bool String (List String) (List String)))
(define (keeping c x xs) (match c (true (:: x xs)) (false xs)))

; The required components that pass the test on no production cluster.
(claim missing (→ (→ Component Bool) (List String) (List Placement) (List String)))
(define (missing p names ds)
  (match names
    (nil nil)
    ((:: n rest) (keeping (not (somewhere? p n ds)) n (missing p rest ds)))))

(claim enumerate (→ (List String) String))
(define (enumerate ns)
  (match ns
    (nil "")
    ((:: n nil) n)
    ((:: n rest) (concat n (concat ", " (enumerate rest))))))

; The warning about a pledge. First what is declared: if the pledge already fails there, the rest
; does not count. Then what is observed.
(claim warning-from (→ String (List String) (List String) (List String)))
(define (warning-from name paused-ones silent)
  (match* (paused-ones silent)
    ((nil nil) nil)
    (((:: f fs) _) (list (concat "does not undertake «" (concat name (concat "»: paused " (enumerate (:: f fs)))))))
    ((nil (:: m ms)) (list (concat "does not deliver «" (concat name (concat "»: not answering " (enumerate (:: m ms)))))))))

(claim warnings-of (→ (List Pledge) (List Placement) (List String)))
(define (warnings-of cs ds)
  (match cs
    (nil nil)
    ((:: c rest)
     (++ (warning-from (Pledge.name c)
                    (missing pledged? (Pledge.requires c) ds)
                    (missing kept? (Pledge.requires c) ds))
         (warnings-of rest ds)))))

; What the stack, as it is, does not guarantee. It is computed on the stack as it would be after
; a change too: that is how downtime is seen before it is caused.
(claim warnings (→ Stack (List String)))
(define (warnings o) (warnings-of (Stack.pledges o) (Stack.placements o)))
; §

; §adapter
; The repository ArgoCD reads can be written, but its shape is not ours to decide: Helm values,
; Kustomize, another team's YAML. Between the model and that repository stands an ADAPTER, and
; from here it is opaque: nothing is proved about how it writes. What it declares are its
; CAPABILITIES: which aspects of the model it can express in that repository, kind by kind.
(data Aspect
  (the-image)
  (the-replicas)
  (the-pause))

(claim aspect-name (→ Aspect String))
(define (aspect-name x)
  (match x
    (the-image "the image")
    (the-replicas "the replicas")
    (the-pause "the pause")))

(claim same-aspect? (→ Aspect Aspect Bool))
(define (same-aspect? x y)
  (match* (x y)
    ((the-image the-image) true)
    ((the-replicas the-replicas) true)
    ((the-pause the-pause) true)
    ((_ _) false)))

(record Capabilities
  (of-service (List Aspect))
  (of-worker (List Aspect))
  (of-job (List Aspect)))

(claim writable (→ Capabilities Kind (List Aspect)))
(define (writable f g)
  (match g
    (service (Capabilities.of-service f))
    (worker (Capabilities.of-worker f))
    (job (Capabilities.of-job f))))

; Which aspects change between one declared state and another.
(claim add-if (→ Bool Aspect (List Aspect) (List Aspect)))
(define (add-if c x xs) (match c (true (:: x xs)) (false xs)))

(claim presence-touched (→ Presence Presence (List Aspect)))
(define (presence-touched v n)
  (match* (v n)
    (((active a) (active b)) (add-if (not (nat=? a b)) the-replicas nil))
    (((paused r) (paused s)) (add-if (not (same? r s)) the-pause nil))
    (((active _) (paused _)) (list the-pause))
    (((paused _) (active _)) (list the-pause the-replicas))))

(claim same-image? (→ Image Image Bool))
(define (same-image? x y) (same? (image-text x) (image-text y)))

(claim touched-steady (→ Steady Steady (List Aspect)))
(define (touched-steady v n)
  (add-if (not (same-image? (Steady.image v) (Steady.image n)))
       the-image
       (presence-touched (Steady.presence v) (Steady.presence n))))

(claim same-pause? (→ (Maybe String) (Maybe String) Bool))
(define (same-pause? x y)
  (match* (x y)
    ((nothing nothing) true)
    (((just r) (just s)) (same? r s))
    ((_ _) false)))

(claim touched-one-shot (→ OneShot OneShot (List Aspect)))
(define (touched-one-shot v n)
  (add-if (not (same-image? (OneShot.image v) (OneShot.image n)))
       the-image
       (add-if (not (same-pause? (OneShot.pause v) (OneShot.pause n))) the-pause nil)))

(claim touched (Π ((g Kind)) (→ (Declared g) (Declared g) (List Aspect))))
(define (touched g v n)
  (match g
    (service (touched-steady v n))
    (worker (touched-steady v n))
    (job (touched-one-shot v n))))

(claim among-aspects? (→ Aspect (List Aspect) Bool))
(define (among-aspects? x xs)
  (match xs
    (nil false)
    ((:: y rest) (or (same-aspect? x y) (among-aspects? x rest)))))

; The aspects the change touches and that adapter cannot write.
(claim beyond-capabilities (Π ((f Capabilities) (g Kind)) (→ (Declared g) (Declared g) (List Aspect))))
(define (beyond-capabilities f g v n)
  (filter (λ (x) (not (among-aspects? x (writable f g)))) (touched g v n)))

(claim empty? (→ (List Aspect) Bool))
(define (empty? xs) (match xs (nil true) ((:: _ _) false)))

(claim expressible? (Π ((f Capabilities) (g Kind)) (→ (Declared g) (Declared g) Bool)))
(define (expressible? f g v n) (empty? (beyond-capabilities f g v n)))

; A write is what can be asked of an adapter: a change the rules allow, with the proof that it
; touches only what that adapter can express. The type remembers which adapter, which
; environment and which starting state are meant.
(record (Write (f Capabilities) (a Environment) (g Kind) (old (Declared g)))
  (change (Change a g))
  (expressible (So (expressible? f g old (Change.new change)))))

; The verdict on a change, in words: so a refusal says which rule, or which aspect.
(data Verdict
  (permitted)
  (forbidden String)
  (inexpressible String))

(claim aspect-names (→ (List Aspect) String))
(define (aspect-names xs)
  (match xs
    (nil "")
    ((:: x nil) (aspect-name x))
    ((:: x rest) (concat (aspect-name x) (concat ", " (aspect-names rest))))))

(claim verdict-on (→ Bool String (List Aspect) Verdict))
(define (verdict-on allowed why beyond-them)
  (match* (allowed beyond-them)
    ((false _) (forbidden why))
    ((true nil) permitted)
    ((true (:: x xs)) (inexpressible (concat "this repository cannot declare: "
                                               (aspect-names (:: x xs)))))))

(claim judge (Π ((f Capabilities) (a Environment) (g Kind)) (→ (Declared g) (Declared g) Verdict)))
(define (judge f a g v n)
  (verdict-on (allowed? a g n) (rule a g) (beyond-capabilities f g v n)))
; §

; §boundary
; From the world come data, not components. Whoever brings them (the cluster reader, the
; repository adapter) gives them in a simple shape, and here they become values of the model
; only if they have the shape; otherwise we say what is wrong.
;
;   declared, for what always runs   ("image:version" 3)  or  ("image:version" "reason of the pause")
;   declared, for a job              ("image:version")    or  ("image:version" "reason of the pause")
;   observed, for what always runs   (2 "image:version")           the ready replicas, and what runs
;   observed, for a job              ("succeeded" "image:version")
(data Read : (→ Type Type)
  (read : (→ A (Read A)))
  (unreadable : (→ String (Read A))))

(claim image-read (→ String (Maybe Image) (Read Image)))
(define (image-read source i)
  (match i
    ((just x) (read x))
    (nothing (unreadable (concat "«" (concat source "» cannot be declared: an image needs a real version, not «latest»"))))))

(claim with-presence (→ (Read Image) Presence (Read Steady)))
(define (with-presence i p)
  (match i
    ((read x) (read (steady x p)))
    ((unreadable why) (unreadable why))))

(claim steady-from (→ Datum (Read Steady)))
(define (steady-from d)
  (match d
    ((cell (text i) (cell (number n) none)) (with-presence (image-read i (image-from i)) (active n)))
    ((cell (text i) (cell (text r) none)) (with-presence (image-read i (image-from i)) (paused r)))
    (_ (unreadable "does not have the shape of a declared state: it needs the image and the replicas, or the reason of the pause"))))

(claim with-pause (→ (Read Image) (Maybe String) (Read OneShot)))
(define (with-pause i p)
  (match i
    ((read x) (read (oneShot x p)))
    ((unreadable why) (unreadable why))))

(claim one-shot-from (→ Datum (Read OneShot)))
(define (one-shot-from d)
  (match d
    ((cell (text i) none) (with-pause (image-read i (image-from i)) nothing))
    ((cell (text i) (cell (text r) none)) (with-pause (image-read i (image-from i)) (just r)))
    (_ (unreadable "does not have the shape of a job's declared state: it needs the image, and the reason if it is paused"))))

(claim declared-from (Π ((g Kind)) (→ Datum (Read (Declared g)))))
(define (declared-from g d)
  (match g
    (service (steady-from d))
    (worker (steady-from d))
    (job (one-shot-from d))))

(claim live-from (→ Datum (Read Live)))
(define (live-from d)
  (match d
    ((cell (number n) (cell (text i) none)) (read (live n i)))
    (_ (unreadable "does not have the shape of an observed state: it needs the ready replicas and the image"))))

(claim outcome-from (→ String Outcome))
(define (outcome-from s)
  (if (same? s "succeeded") succeeded
      (if (same? s "failed") failed
          (if (same? s "in progress") in-progress never-ran))))

(claim last-run-from (→ Datum (Read LastRun)))
(define (last-run-from d)
  (match d
    ((cell (text e) (cell (text i) none)) (read (lastRun (outcome-from e) i)))
    (_ (unreadable "does not have the shape of a job's observed state: it needs the outcome and the image"))))

(claim observed-from (Π ((g Kind)) (→ Datum (Read (Observed g)))))
(define (observed-from g d)
  (match g
    (service (live-from d))
    (worker (live-from d))
    (job (last-run-from d))))

(claim kind-from (→ String (Read Kind)))
(define (kind-from s)
  (if (same? s "service") (read service)
      (if (same? s "worker") (read worker)
          (if (same? s "job") (read job)
              (unreadable (concat "«" (concat s "» is not a kind: service, worker or job")))))))

; A component is synced when what git declares and what the cluster was asked for differ in no
; aspect: it is the same comparison that says what a change touches.
(claim component-read (Π ((name String) (g Kind))
                           (→ (Read (Declared g)) (Read (Declared g)) (Read (Observed g)) (Read Component))))
(define (component-read name g declared asked observed)
  (match* (declared asked observed)
    (((read d) (read c) (read o)) (read (component name g d (empty? (touched g d c)) o)))
    (((unreadable why) _ _) (unreadable (concat name (concat ", in git: " why))))
    ((_ (unreadable why) _) (unreadable (concat name (concat ", on the cluster: " why))))
    ((_ _ (unreadable why)) (unreadable (concat name (concat ", observed: " why))))))

(claim of-kind (→ String (Read Kind) Datum Datum Datum (Read Component)))
(define (of-kind name g declared asked observed)
  (match g
    ((unreadable why) (unreadable (concat name (concat ": " why))))
    ((read x) (component-read name x (declared-from x declared) (declared-from x asked) (observed-from x observed)))))

; What the shell calls: the name, the kind in words, and the three data.
(claim read-component (→ String String Datum Datum Datum (Read Component)))
(define (read-component name kind declared asked observed)
  (of-kind name (kind-from kind) declared asked observed))

(claim health-in-words (→ Component String))
(define (health-in-words c)
  (match (health c)
    (aligned "aligned")
    (resting "resting")
    (unsynced "unsynced")
    (converging "converging")
    (broken "broken")))

(claim environment-from (→ String Environment))
(define (environment-from s) (if (same? s "production") production staging))

(claim on-cluster (→ String String (List Component) Placement))
(define (on-cluster cluster environment cs) (placement cluster (environment-from environment) cs))

(claim pledge-of (→ String (List String) Pledge))
(define (pledge-of name requires) (pledge name requires))

(claim stack-of (→ String (List Pledge) (List Placement) Stack))
(define (stack-of name pledges placements) (stack name pledges placements))

; An adapter declares its capabilities in words: "image", "replicas", "pause", kind by kind.
; ponytail: a word that is not an aspect is dropped silently; say so, when it bites.
(claim aspect-from (→ String (List Aspect)))
(define (aspect-from n)
  (if (same? n "image") (list the-image)
      (if (same? n "replicas") (list the-replicas)
          (if (same? n "pause") (list the-pause) nil))))

(claim aspects-from (→ (List String) (List Aspect)))
(define (aspects-from ns)
  (match ns
    (nil nil)
    ((:: n rest) (++ (aspect-from n) (aspects-from rest)))))

(claim capabilities-of (→ (List String) (List String) (List String) Capabilities))
(define (capabilities-of of-service of-worker of-job)
  (capabilities (aspects-from of-service) (aspects-from of-worker) (aspects-from of-job)))

; The verdict on a change, starting from the data: if the new one cannot be read (a «latest»
; image), it is forbidden, and the reason is that of the reading.
(claim verdict-read (Π ((f Capabilities) (a Environment) (g Kind)) (→ (Read (Declared g)) (Read (Declared g)) Verdict)))
(define (verdict-read f a g old new)
  (match* (old new)
    (((read v) (read n)) (judge f a g v n))
    ((_ (unreadable why)) (forbidden why))
    (((unreadable why) _) (forbidden (concat "what is there now cannot be read: " why)))))

(claim verdict-of-kind (→ Capabilities Environment (Read Kind) Datum Datum Verdict))
(define (verdict-of-kind f a g old new)
  (match g
    ((unreadable why) (forbidden why))
    ((read x) (verdict-read f a x (declared-from x old) (declared-from x new)))))

(claim judge-data (→ Capabilities String String Datum Datum Verdict))
(define (judge-data f environment kind old new)
  (verdict-of-kind f (environment-from environment) (kind-from kind) old new))
; §

; --- a change, as a plan ---

; §change
; Where a component is declared: the cluster, and its name.
(claim where-it-is (→ String String (List Datum)))
(define (where-it-is cluster name) (list (text cluster) (text name)))

; A declared state in words, for the commit message: «3 replicas of api:1.4.2», «paused (why)».
(claim declared-in-words (→ Datum String))
(define (declared-in-words d)
  (match d
    ((cell (text i) (cell (number n) none))
     (concat (show n) (concat (if (nat=? n 1) " replica of " " replicas of ") i)))
    ((cell (text _) (cell (text why) none)) (concat "paused (" (concat why ")")))
    (_ "a state that cannot be said")))

; Once the change is judged: write, read back what was written, and commit only if it is what was
; wanted. Whatever fails once the writing has begun, the writing is undone. The check is a
; parameter, so the laws below can speak of every answer it gives.
(claim write-checked-by (→ (→ Datum Bool) (List Datum) Datum String (Cmd String)))
(define (write-checked-by same? at new message)
  (recover (then (ask (call "stacks/write" (:: new at)))
                 (guard (ask (call "stacks/read-back" at))
                        same?
                        "what was written does not read back as what was wanted"
                        (λ (_) (as (λ (_) message) (ask (call "stacks/commit" (:: (text message) at)))))))
           (λ (why) (then (ask (call "stacks/undo" at)) (fail why)))))

(claim write-checked (→ (List Datum) Datum String (Cmd String)))
(define (write-checked at new message) (write-checked-by (same-datum? new) at new message))

(claim by-the-verdict (→ String String Datum String Datum Verdict (Cmd String)))
(define (by-the-verdict cluster name new message old v)
  (match v
    (permitted (if (same-datum? old new)
                   (fail (concat name (concat " on " (concat cluster " is already so"))))
                   (write-checked (where-it-is cluster name) new message)))
    ((forbidden why) (fail (concat "forbidden: " why)))
    ((inexpressible why) (fail (concat "cannot be written: " why)))))

(claim judged (→ Capabilities String String Datum String Datum (Cmd String)))
(define (judged f cluster name new message d)
  (match d
    ((cell (text environment) (cell (text kind) (cell old none)))
     (by-the-verdict cluster name new message old (judge-data f environment kind old new)))
    (_ (fail "what is declared now cannot be understood"))))

; The whole change: ask what is declared now (the environment of the cluster, the kind of the
; component, what it asks for), judge, and only then touch the repository. It ends with the
; message of the commit.
(claim changing (→ Capabilities String String Datum String (Cmd String)))
(define (changing f cluster name new message)
  (bind (ask (call "stacks/declared-now" (where-it-is cluster name)))
        (judged f cluster name new message)))
; §

; §change-laws
; What the laws say is about the plan, for every answer the repository may give: what is asked,
; in which order, and how it ends. Not that git writes, nor that it commits (Principles: what is
; proved, and what is not).
(claim writing (→ (List Datum) Datum Request))
(define (writing at new) (call "stacks/write" (:: new at)))

(claim reading-back (→ (List Datum) Request))
(define (reading-back at) (call "stacks/read-back" at))

(claim not-believed-with (→ (List Datum) Datum String Datum Datum Datum (List Reply) Bool Type))
(define (not-believed-with at new message w d u rest b)
  (≡ (run (write-checked-by (λ (_) b) at new message)
          (:: (gives w) (:: (gives d) (:: (gives u) rest))))
     (trace (stopped "what was written does not read back as what was wanted")
            (list (writing at new) (reading-back at) (call "stacks/undo" at))
            rest)))

; Read back as something else: the commit is never asked. What is asked is to write, to read back,
; and to undo; and the plan stops saying why. For every place, every change, every answer.
(claim not-believed
  (Π ((at (List Datum)) (new Datum) (message String) (w Datum) (d Datum) (u Datum) (rest (List Reply)))
    (→ (≡ (same-datum? new d) false)
       (≡ (run (write-checked at new message) (:: (gives w) (:: (gives d) (:: (gives u) rest))))
          (trace (stopped "what was written does not read back as what was wanted")
                 (list (writing at new) (reading-back at) (call "stacks/undo" at))
                 rest)))))
(define (not-believed at new message w d u rest no)
  (transport (sym no) (not-believed-with at new message w d u rest) refl))

(claim believed-with (→ (List Datum) Datum String Datum Datum Datum (List Reply) Bool Type))
(define (believed-with at new message w d c rest b)
  (≡ (run (write-checked-by (λ (_) b) at new message)
          (:: (gives w) (:: (gives d) (:: (gives c) rest))))
     (trace (done message)
            (list (writing at new) (reading-back at) (call "stacks/commit" (:: (text message) at)))
            rest)))

; Read back as wanted: then, and only then, the commit; and the plan ends with its message.
(claim believed
  (Π ((at (List Datum)) (new Datum) (message String) (w Datum) (d Datum) (c Datum) (rest (List Reply)))
    (→ (≡ (same-datum? new d) true)
       (≡ (run (write-checked at new message) (:: (gives w) (:: (gives d) (:: (gives c) rest))))
          (trace (done message)
                 (list (writing at new) (reading-back at) (call "stacks/commit" (:: (text message) at)))
                 rest)))))
(define (believed at new message w d c rest yes)
  (transport (sym yes) (believed-with at new message w d c rest) refl))

; A git that refuses the writing: it is undone all the same, and nothing more is asked.
(claim a-refused-write
  (Π ((at (List Datum)) (new Datum) (message String) (because String) (u Datum) (rest (List Reply)))
    (≡ (run (write-checked at new message) (:: (refuses because) (:: (gives u) rest)))
       (trace (stopped because) (list (writing at new) (call "stacks/undo" at)) rest))))
(define (a-refused-write at new message because u rest) refl)
; §

; --- an example stack, and the facts ---

(claim api-142 Image)
(define api-142 (image "api" "1.4.2" auto))
(claim checkout-20 Image)
(define checkout-20 (image "checkout" "2.0" auto))

(claim api-on (→ Presence Nat Component))
(define (api-on p ready) (component "api" service (steady api-142 p) true (live ready "api:1.4.2")))
(claim checkout-on (→ Presence Nat Component))
(define (checkout-on p ready) (component "checkout" service (steady checkout-20 p) true (live ready "checkout:2.0")))

; A shop on two production clusters. It pledges to «sell», which needs api and checkout.
(claim shop (→ Presence Nat Presence Nat Stack))
(define (shop checkout-eu ready-eu checkout-us ready-us)
  (stack "shop"
         (list (pledge "sell" (list "api" "checkout")))
         (list (placement "prod-eu" production (list (api-on (active 3) 3) (checkout-on checkout-eu ready-eu)))
               (placement "prod-us" production (list (api-on (active 3) 3) (checkout-on checkout-us ready-us))))))

; §facts
; An image with no version, or «latest», cannot be declared.
(claim no-latest (≡ (image-from "api:latest") nothing))
(define no-latest auto)
(claim no-missing-version (≡ (image-from "api") nothing))
(define no-missing-version auto)

; In production a service does not go below two replicas...
(claim below-minimum (≡ (allowed? production service (steady api-142 (active 1))) false))
(define below-minimum auto)
; ...unless a pause is declared, saying why.
(claim with-a-pause (≡ (allowed? production service (steady api-142 (paused "database migration"))) true))
(define with-a-pause auto)
(claim not-without-reason (≡ (allowed? production service (steady api-142 (paused ""))) false))
(define not-without-reason auto)

; Everything active: no warning.
(claim all-well (≡ (warnings (shop (active 2) 2 (active 2) 2)) nil))
(define all-well auto)
; The checkout paused on one cluster only: the other holds, and the pledge stands.
(claim the-other-holds (≡ (warnings (shop (paused "maintenance") 0 (active 2) 2)) nil))
(define the-other-holds auto)
; Paused on both: the change is allowed, but the stack warns that nothing is sold any more.
(claim downtime
  (≡ (warnings (shop (paused "maintenance") 0 (paused "maintenance") 0))
     (list "does not undertake «sell»: paused checkout")))
(define downtime auto)
; Declared active everywhere, but answering nowhere: the pledge is there, and is not kept.
(claim not-answering
  (≡ (warnings (shop (active 2) 0 (active 2) 0))
     (list "does not deliver «sell»: not answering checkout")))
(define not-answering auto)
; §

; §example-adapters
; A repository of Helm values such as one finds: image and replicas can be written, the pause cannot.
(claim plain-helm Capabilities)
(define plain-helm
  (capabilities (list the-image the-replicas) (list the-image the-replicas) (list the-image)))

; A repository whose declarations are made for this model: everything can be written.
(claim in-house Capabilities)
(define in-house
  (capabilities (list the-image the-replicas the-pause) (list the-image the-replicas the-pause) (list the-image the-pause)))

; From three to four replicas: both can write it.
(claim scaling-is-fine
  (≡ (judge plain-helm production service (steady api-142 (active 3)) (steady api-142 (active 4)))
     permitted))
(define scaling-is-fine auto)

; The pause: the rules allow it, but that repository has nowhere to write it.
(claim pause-with-helm
  (≡ (judge plain-helm production service
              (steady api-142 (active 3)) (steady api-142 (paused "maintenance")))
     (inexpressible "this repository cannot declare: the pause")))
(define pause-with-helm auto)

(claim pause-in-house
  (≡ (judge in-house production service
              (steady api-142 (active 3)) (steady api-142 (paused "maintenance")))
     permitted))
(define pause-in-house auto)

; Below the minimum: forbidden by the rules, whatever the adapter.
(claim only-one-replica
  (≡ (judge in-house production service (steady api-142 (active 3)) (steady api-142 (active 1)))
     (forbidden "at least 2 replicas are needed here; to go below, declare a pause, with its reason")))
(define only-one-replica auto)
; §

; §facts-at-the-boundary
(claim three-replicas Datum)
(define three-replicas (cell (text "api:1.4.2") (cell (number 3) none)))
(claim one-replica Datum)
(define one-replica (cell (text "api:1.4.2") (cell (number 1) none)))
(claim with-latest Datum)
(define with-latest (cell (text "api:latest") (cell (number 3) none)))

; «latest» does not even get to be a change: the refusal says why.
(claim latest-from-world
  (≡ (judge-data in-house "production" "service" three-replicas with-latest)
     (forbidden "«api:latest» cannot be declared: an image needs a real version, not «latest»")))
(define latest-from-world auto)

(claim one-replica-from-world
  (≡ (judge-data in-house "production" "service" three-replicas one-replica)
     (forbidden "at least 2 replicas are needed here; to go below, declare a pause, with its reason")))
(define one-replica-from-world auto)

(claim staging-allows-one (≡ (judge-data in-house "staging" "service" three-replicas one-replica) permitted))
(define staging-allows-one auto)
; §
