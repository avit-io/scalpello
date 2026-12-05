#lang bottega
(require bottega/lib/text "../sdk/position.rkt" "../sdk/datum.rkt" "../sdk/request.rkt" "../mestica/plan.rkt" "../affresco/app.rkt" "../mestica/boundary.rkt"
         "../mestica/emacs.rkt" "../mestica/json.rkt" "../mestica/decimal.rkt"
         "../affresco/layout.rkt" "../affresco/session.rkt" "pledge.rkt")
; Limes: is everything well, and if not, where does it hurt?
;
; The limes was the frontier of Rome: a line of watchtowers, each in sight of the next. Here it is
; the edge of a system, where its users meet it.
;
; A landing page for whoever is on call. Every service is looked at from its edge, where its users
; meet it, through the three signals of RED: the Rate of requests, the Errors among them, the
; Duration they take. The title says at once whether all is well; the rows are the services, the
; worst first; RET on one shows every signal against its objective.
;
; Where the numbers come from cannot be seen from here. The shell offers one service,
; "limes/read", and behind it stand the PROBES: each knows how to ask Prometheus for the
; signals of what it guards (the first is Traefik, the ingress of a cluster). A probe that cannot
; measure a signal says nothing about it, and nothing is not zero.

; §signals
(data Signal
  (the-rate)
  (the-errors)
  (the-duration))

; What was measured of one service, in whole numbers.
(record Reading
  (service String)
  (rate (Maybe Nat))          ; requests per minute
  (errors (Maybe Nat))        ; failed requests, out of a thousand
  (duration (Maybe Nat)))     ; the 95th percentile, in milliseconds

; What is asked of a service: no more errors than this, no slower than this.
; ponytail: one objective for every service; one per service when the first service needs its own.
(record Objective
  (max-errors Nat)            ; out of a thousand
  (max-duration Nat))         ; milliseconds
; §

; §findings
; A finding: a signal beyond its limit, with the proof that it is. There is no way to say that a
; service suffers without saying of what, and by how much.
(record Finding
  (signal Signal)
  (value Nat)
  (limit Nat)
  (beyond (So (<? limit value))))

(claim finding-of (→ Signal Nat (Maybe Nat) (List Finding)))
(define (finding-of s lim v)
  (match v
    (nothing nil)
    ((just x) (decide (<? lim x)
                      (λ (b) (list (finding s x lim b)))
                      (λ (_) nil)))))

; Near the limit: at four fifths of it, or more.
(claim near? (→ Nat Nat Bool))
(define (near? lim x) (≤? (* 4 lim) (* 5 x)))

(claim near (→ Signal Nat (Maybe Nat) (List Signal)))
(define (near s lim v)
  (match v
    (nothing nil)
    ((just x) (if (near? lim x) (list s) nil))))
; §

; §conditions
; How a service is, in one word. The order is that of urgency.
(data Condition
  (suffering Finding (List Finding))   ; beyond its objective: at least one finding
  (silent)                             ; no request reaches it: nothing can be said, and that is news
  (blind)                              ; no probe measures its errors or its duration
  (strained Signal (List Signal))      ; within its objective, but near the limit
  (fine))

(claim no-traffic? (→ (Maybe Nat) Bool))
(define (no-traffic? r)
  (match r
    (nothing false)
    ((just n) (nat=? n 0))))

(claim unmeasured? (→ (Maybe Nat) (Maybe Nat) Bool))
(define (unmeasured? e d)
  (match* (e d)
    ((nothing nothing) true)
    ((_ _) false)))

(claim calm (→ Bool (List Signal) Condition))
(define (calm unseen ns)
  (match* (unseen ns)
    ((true _) blind)
    ((false (:: s rest)) (strained s rest))
    ((false nil) fine)))

(claim condition-from (→ Bool Bool (List Finding) (List Signal) Condition))
(define (condition-from quiet unseen fs ns)
  (match* (fs quiet)
    (((:: f rest) _) (suffering f rest))
    ((nil true) silent)
    ((nil false) (calm unseen ns))))

(claim judge (→ Objective Reading Condition))
(define (judge o r)
  (condition-from
   (no-traffic? (Reading.rate r))
   (unmeasured? (Reading.errors r) (Reading.duration r))
   (++ (finding-of the-errors (Objective.max-errors o) (Reading.errors r))
       (finding-of the-duration (Objective.max-duration o) (Reading.duration r)))
   (++ (near the-errors (Objective.max-errors o) (Reading.errors r))
       (near the-duration (Objective.max-duration o) (Reading.duration r)))))

(claim rank-of (→ Condition Nat))
(define (rank-of c)
  (match c
    ((suffering _ _) 0)
    (silent 1)
    (blind 2)
    ((strained _ _) 3)
    (fine 4)))

(claim rank (→ Objective Reading Nat))
(define (rank o r) (rank-of (judge o r)))
; §

; §worst-first
; The services in order of urgency. Among equals, the order they arrived in.
(claim insert-by-rank (→ Objective Reading (List Reading) (List Reading)))
(define (insert-by-rank o x rs)
  (match rs
    (nil (:: x nil))
    ((:: e rest) (if (≤? (rank o x) (rank o e))
                     (:: x (:: e rest))
                     (:: e (insert-by-rank o x rest))))))

(claim worst-first (→ Objective (List Reading) (List Reading)))
(define (worst-first o rs)
  (match rs
    (nil nil)
    ((:: x rest) (insert-by-rank o x (worst-first o rest)))))

; Putting the services in order loses none and invents none: whatever was read is on the page.
(claim kept-if (Π ((c Bool) (x Reading) (e Reading) (rest (List Reading)) (ins (List Reading)))
                 (→ (≡ (length ins) (add1 (length rest)))
                    (≡ (length (if c (:: x (:: e rest)) (:: e ins)))
                       (add1 (add1 (length rest)))))))
(define (kept-if c x e rest ins h)
  (match c
    (true refl)
    (false (cong add1 h))))

(claim insert-keeps (Π ((o Objective) (x Reading) (rs (List Reading)))
                      (≡ (length (insert-by-rank o x rs)) (add1 (length rs)))))
(define (insert-keeps o x rs)
  (match rs
    (nil refl)
    ((:: e rest) (kept-if (≤? (rank o x) (rank o e)) x e rest
                          (insert-by-rank o x rest) (insert-keeps o x rest)))))

(claim nothing-lost (Π ((o Objective) (rs (List Reading)))
                      (≡ (length (worst-first o rs)) (length rs))))
(define (nothing-lost o rs)
  (match rs
    (nil refl)
    ((:: x rest) (trans (insert-keeps o x (worst-first o rest))
                        (cong add1 (nothing-lost o rest))))))
; §

; --- the readings, and how they arrive from the world ---

; A measure is a number, or is missing; anything else is not a measure, and not a reading.
(claim reading-with (→ String (Maybe (Maybe Nat)) (Maybe (Maybe Nat)) (Maybe (Maybe Nat))
                       (Maybe Reading)))
(define (reading-with s r e d)
  (match* (r e d)
    (((just a) (just b) (just c)) (just (reading s a b c)))
    ((_ _ _) nothing)))

(claim reading-from (→ Datum (Maybe Reading)))
(define (reading-from d)
  (match d
    ((cell (text s) (cell r (cell e (cell du none))))
     (reading-with s (optional number-from r) (optional number-from e) (optional number-from du)))
    (_ nothing)))

; §model
(record Model
  (objective Objective)
  (pledges (List Pledge))               ; what the stacks undertake, to be looked at from here
  (readings (Maybe (List Reading)))     ; nothing: not read yet
  (trouble (Maybe String))              ; why the last reading failed, if it did
  (opened (Maybe String)))              ; the service whose signals are shown

(data Message
  (arrived (List Reading))              ; the probes answered
  (unreachable String)                  ; the probes could not be asked: why
  (not-understood)                      ; the answer does not have the expected shape
  (open String)                         ; RET on a service
  (reload))                             ; g
; §

(claim from-readings (→ Datum Message))
(define (from-readings d)
  (match (all-of reading-from d)
    (nothing not-understood)
    ((just rs) (arrived rs))))

; The only event: the buffer is reverted, g.
(claim heard (→ String Datum Message))
(define (heard _label _d) reload)

; g is Emacs's: the edge is read again when the buffer is reverted.
(claim listening (→ Model (List Subscription)))
(define (listening _m) (list (on-revert "reload")))

; --- the edge, read from Prometheus ---

; A probe: who guards the edge, and how Prometheus is asked about it. Each query answers an
; instant vector with the label; «» is a signal the probe does not measure. %w in a query becomes
; the window. The component, if not «», is a regexp with one group: it takes from the value of the
; label the name the stacks know the component by («shop-checkout-80@kubernetes» → «checkout»).
(record Probe
  (name String)
  (label String)
  (rate String)
  (errors String)
  (duration String)
  (component String))

; Where Prometheus answers, the window every signal is computed over, the probes.
(record Edge
  (url String)
  (window String)
  (probes (List Probe)))

(record Sample
  (service String)
  (value Decimal))

(claim joined-by (→ String (List String) String))
(define (joined-by sep ss)
  (match ss
    (nil "")
    ((:: s rest) (match rest
                   (nil s)
                   (_ (concat s (concat sep (joined-by sep rest))))))))

(claim maybe-cons (→ (Maybe Sample) (List Sample) (List Sample)))
(define (maybe-cons m ss)
  (match m
    (nothing ss)
    ((just x) (:: x ss))))

(claim present (→ (List (Maybe Sample)) (List Sample)))
(define (present ms)
  (match ms
    (nil nil)
    ((:: m rest) (maybe-cons m (present rest)))))

; What a sample is: its service, by the label, and its value, as Prometheus writes it.
(record Raw
  (name String)
  (written String))

(claim second-text (→ (Maybe (List Datum)) (Maybe String)))
(define (second-text xs)
  (match xs
    ((just (:: _ (:: (text s) _))) (just s))
    (_ nothing)))

(claim raw-with (→ (Maybe Datum) (Maybe String) (Maybe Raw)))
(define (raw-with name written)
  (match* (name written)
    (((just (text n)) (just w)) (just (raw n w)))
    ((_ _) nothing)))

(claim raw-from (→ String Datum (Maybe Raw)))
(define (raw-from label d)
  (raw-with (path (list "metric" label) d)
            (second-text (match (field "value" d) (nothing nothing) ((just v) (items v))))))

(claim raw-cons (→ (Maybe Raw) (List Raw) (List Raw)))
(define (raw-cons m rs)
  (match m
    (nothing rs)
    ((just r) (:: r rs))))

(claim raws (→ String (List Datum) (List Raw)))
(define (raws label ds)
  (match ds
    (nil nil)
    ((:: d rest) (raw-cons (raw-from label d) (raws label rest)))))

; The name the stacks know the service by.
(claim named-by (→ Probe Raw Decimal (Cmd (Maybe Sample))))
(define (named-by p r v)
  (if (same? (Probe.component p) "")
      (ret (just (sample (Raw.name r) v)))
      (as (λ (g) (match g
                   (nothing (just (sample (Raw.name r) v)))
                   ((just c) (just (sample c v)))))
          (matched (Probe.component p) (Raw.name r)))))

; «NaN» and «+Inf» are not measures: such a sample is left out.
(claim sample-of (→ Probe Raw (Cmd (Maybe Sample))))
(define (sample-of p r)
  (match (decimal-from (Raw.written r))
    (nothing (ret nothing))
    ((just v) (named-by p r v))))

(claim error-of (→ Datum String))
(define (error-of j)
  (match (field "error" j)
    ((just (text e)) (concat "Prometheus: " e))
    (_ "Prometheus: the query failed")))

(claim result-of (→ Datum (Maybe (List Datum))))
(define (result-of j)
  (match (path (list "data" "result") j)
    (nothing nothing)
    ((just r) (items r))))

(claim answered-vector (→ Probe Datum (Cmd (List Sample))))
(define (answered-vector p j)
  (if (same-datum? (match (field "status" j) (nothing none) ((just s) s)) (text "success"))
      (match (result-of j)
        (nothing (fail "Prometheus: an answer without a result"))
        ((just ds) (as present (each (map (sample-of p) (raws (Probe.label p) ds))))))
      (fail (error-of j))))

; §query
; One signal of one probe, at the instant T: an instant query, its answer read into samples.
(claim series (→ Edge Nat Probe String (Cmd (List Sample))))
(define (series e t p query)
  (if (same? query "")
      (ret nil)
      (bind (recover (fetched (concat (Edge.url e) "/api/v1/query")
                              (list (cell (text "query") (text (joined-by (Edge.window e) (split query "%w"))))
                                    (cell (text "time") (text (show t)))))
                     (λ (why) (fail (concat "Prometheus does not answer at "
                                            (concat (Edge.url e) (concat ": " why))))))
            (λ (body) (bind (json-in body) (answered-vector p))))))
; §

(claim value-for (→ String (List Sample) (Maybe Decimal)))
(define (value-for name ss)
  (match ss
    (nil nothing)
    ((:: x rest) (if (same? name (Sample.service x)) (just (Sample.value x)) (value-for name rest)))))

(claim member? (→ String (List String) Bool))
(define (member? s ss)
  (match ss
    (nil false)
    ((:: x rest) (if (same? s x) true (member? s rest)))))

(claim add-names (→ (List Sample) (List String) (List String)))
(define (add-names ss seen)
  (match ss
    (nil seen)
    ((:: x rest) (add-names rest (if (member? (Sample.service x) seen) seen (++ seen (list (Sample.service x))))))))

(claim rate-of (→ (Maybe Decimal) (Maybe Nat)))
(define (rate-of r)
  (match r
    (nothing nothing)
    ((just x) (just (times-up 60 x)))))

(claim duration-of (→ (Maybe Decimal) (Maybe Nat)))
(define (duration-of d)
  (match d
    (nothing nothing)
    ((just x) (just (times-round 1000 x)))))

; No failed series among requests that do arrive means none failed; without requests, no ratio.
(claim errors-of (→ Bool (Maybe Decimal) (Maybe Decimal) (Maybe Nat)))
(define (errors-of measured rate failed)
  (match rate
    (nothing nothing)
    ((just r) (if (if measured (positive? r) false)
                  (just (ratio-round 1000 (match failed (nothing (decimal 0 0 1)) ((just f) f)) r))
                  nothing))))

; §readings
; What a probe measured, as readings: requests in a minute rounded up, failures in a thousand and
; milliseconds rounded. A signal it does not measure stays unmeasured.
(claim reading-for (→ Probe (List Sample) (List Sample) (List Sample) String Reading))
(define (reading-for p rates errors durations name)
  (reading name
           (rate-of (value-for name rates))
           (errors-of (not (same? (Probe.errors p) "")) (value-for name rates) (value-for name errors))
           (duration-of (value-for name durations))))
; §

(claim readings-of (→ Probe (List (List Sample)) (List Reading)))
(define (readings-of p three)
  (match three
    ((:: rates (:: errors (:: durations nil)))
     (map (reading-for p rates errors durations) (add-names durations (add-names errors (add-names rates nil)))))
    (_ nil)))

(claim probe-readings (→ Edge Nat Probe (Cmd (List Reading))))
(define (probe-readings e t p)
  (as (readings-of p)
      (at-once (list (series e t p (Probe.rate p)) (series e t p (Probe.errors p))
                      (series e t p (Probe.duration p))))))

; A service two probes see is read from the first.
(claim first-of-each (→ (List Reading) (List Reading) (List Reading)))
(define (first-of-each rs kept)
  (match rs
    (nil kept)
    ((:: r rest) (first-of-each rest (if (member? (Reading.service r) (map Reading.service kept))
                                         kept (++ kept (list r)))))))

(claim reading-named (→ String (List Reading) (Maybe Reading)))
(define (reading-named name rs)
  (match rs
    (nil nothing)
    ((:: r rest) (if (same? name (Reading.service r)) (just r) (reading-named name rest)))))

(claim reading-cons (→ (Maybe Reading) (List Reading) (List Reading)))
(define (reading-cons m rs)
  (match m
    (nothing rs)
    ((just r) (:: r rs))))

(claim in-order (→ (List String) (List Reading) (List Reading)))
(define (in-order names rs)
  (match names
    (nil nil)
    ((:: n rest) (reading-cons (reading-named n rs) (in-order rest rs)))))

(claim concat-lists (→ (List (List Reading)) (List Reading)))
(define (concat-lists xs)
  (match xs
    (nil nil)
    ((:: x rest) (++ x (concat-lists rest)))))

; §read
; Reading the edge: one instant for every query, so that errors and requests asked a moment apart
; do not add up; every probe and every signal asked at once; the services in the order Emacs
; sorts their names.
(claim read-edge (→ Edge (Cmd (List Reading))))
(define (read-edge e)
  (bind now-seconds
        (λ (t) (bind (at-once (map (probe-readings e t) (Edge.probes e)))
                     (λ (lists) (as (λ (names) (in-order names (first-of-each (concat-lists lists) nil)))
                                    (sorted (map Reading.service (first-of-each (concat-lists lists) nil)))))))))
; §

(claim read-again (→ Edge (Order Message)))
(define (read-again e) (asking (read-edge e) arrived unreachable))

; §update
(claim update (→ Edge Model Message (Step Model Message)))
(define (update e m msg)
  (match msg
    ((arrived rs)
     (step (model (Model.objective m) (Model.pledges m) (just rs) nothing (Model.opened m)) nil))
    ((unreachable why)
     (step (model (Model.objective m) (Model.pledges m) (Model.readings m) (just why) (Model.opened m))
           (list (say (concat "the limes cannot be read: " why)))))
    (not-understood
     (step (model (Model.objective m) (Model.pledges m) (Model.readings m)
                  (just "the answer does not have the shape of a list of readings")
                  (Model.opened m))
           (list (say "did not understand the readings"))))
    ((open k)
     (step (model (Model.objective m) (Model.pledges m) (Model.readings m) (Model.trouble m)
                  (toggle k (Model.opened m)))
           nil))
    (reload (step m (list (read-again e))))))
; §

; --- in words ---

(claim signal-name (→ Signal String))
(define (signal-name s)
  (match s
    (the-rate "rate")
    (the-errors "errors")
    (the-duration "p95")))

; Thousandths as a percentage with one decimal: 72 is "7.2%". Done on the text of the number,
; so that it costs the same however large the number is.
(claim percent (→ Nat String))
(define (percent n)
  (if (<? n 10)
      (concat "0." (concat (show n) "%"))
      (concat (substring (show n) 0 (∸ (string-length (show n)) 1))
              (concat "."
                      (concat (substring (show n)
                                         (∸ (string-length (show n)) 1)
                                         (string-length (show n)))
                              "%")))))

(claim value-text (→ Signal Nat String))
(define (value-text s n)
  (match s
    (the-rate (concat (show n) "/min"))
    (the-errors (percent n))
    (the-duration (concat (show n) "ms"))))

(claim measured (→ Signal (Maybe Nat) (List String)))
(define (measured s v)
  (match v
    (nothing nil)
    ((just n) (list (concat (signal-name s) (concat " " (value-text s n)))))))

; Each one with the separator in front of it.
(claim join-rest (→ String (List String) String))
(define (join-rest sep xs)
  (match xs
    (nil "")
    ((:: x rest) (concat sep (concat x (join-rest sep rest))))))

(claim join-with (→ String (List String) String))
(define (join-with sep xs)
  (match xs
    (nil "")
    ((:: x rest) (concat x (join-rest sep rest)))))

(claim finding-text (→ Finding String))
(define (finding-text f)
  (concat (signal-name (Finding.signal f))
          (concat " " (concat (value-text (Finding.signal f) (Finding.value f))
                              (concat ", limit " (value-text (Finding.signal f) (Finding.limit f)))))))

(claim and-more (→ (List Finding) String))
(define (and-more fs)
  (match fs
    (nil "")
    ((:: _ rest) (concat ", and " (concat (show (length fs)) " more")))))

(claim all-measures (→ Reading String))
(define (all-measures r)
  (join-with ", " (++ (measured the-errors (Reading.errors r))
                      (++ (measured the-duration (Reading.duration r))
                          (measured the-rate (Reading.rate r))))))

(claim condition-word (→ Condition String))
(define (condition-word c)
  (match c
    ((suffering _ _) "suffering")
    (silent "silent")
    (blind "blind")
    ((strained _ _) "strained")
    (fine "fine")))

; The reason, in a line: for whoever suffers what is beyond, for the others what was measured.
(claim reason (→ Condition Reading String))
(define (reason c r)
  (match c
    ((suffering f rest) (concat (finding-text f) (and-more rest)))
    (silent "no request reaches it")
    (blind "no probe measures its errors or its duration")
    ((strained s _) (concat "near the limit: " (all-measures r)))
    (fine (all-measures r))))

; --- rendering ---
; The page is written with the components of affresco/layout.rkt: cells with a tone, and no widths.

; §tones
; What a condition means for whoever looks: the word comes from here, the colour from Emacs.
(claim tone-of (→ Condition Tone))
(define (tone-of c)
  (match c
    ((suffering _ _) bad)
    (silent caution)
    (blind muted)
    ((strained _ _) caution)
    (fine good)))

; One signal against its limit, for the opened service.
(claim against (→ Nat Nat Span))
(define (against lim x)
  (if (<? lim x)
      (toned bad "beyond")
      (if (near? lim x) (toned caution "near") (toned good "within"))))

(claim signal-cells (→ Signal (Maybe Nat) (Maybe Nat) (List Span)))
(define (signal-cells s lim v)
  (:: (plain (signal-name s))
      (match* (v lim)
        ((nothing _) (list (toned muted "not measured")))
        (((just x) nothing) (list (plain (value-text s x))))
        (((just x) (just l))
         (list (plain (value-text s x))
               (plain (concat "limit " (value-text s l)))
               (against l x))))))

(claim signal-items (→ Objective Reading (List (Item Message))))
(define (signal-items o r)
  (list (item (concat (Reading.service r) "/rate")
              (signal-cells the-rate nothing (Reading.rate r)) nil)
        (item (concat (Reading.service r) "/errors")
              (signal-cells the-errors (just (Objective.max-errors o)) (Reading.errors r)) nil)
        (item (concat (Reading.service r) "/p95")
              (signal-cells the-duration (just (Objective.max-duration o)) (Reading.duration r)) nil)))

; A service on the page: its name, its condition, the reason; below, when open, its signals.
(claim reading-entry (→ Objective Reading (Entry Message)))
(define (reading-entry o r)
  (entry (item (Reading.service r)
               (list (plain (Reading.service r))
                     (toned (tone-of (judge o r)) (condition-word (judge o r)))
                     (plain (reason (judge o r) r)))
               (list (action "RET" "signals" (open (Reading.service r)))))
         (signal-items o r)))
; §

; §pledges
; A pledge seen from the edge. What the stacks undertake is written in their charter; here each
; required service is looked up among the readings.
(claim find-reading (→ String (List Reading) (Maybe Reading)))
(define (find-reading name rs)
  (match rs
    (nil nothing)
    ((:: r rest) (if (same? name (Reading.service r)) (just r) (find-reading name rest)))))

; What one required service does to the pledge.
(data Sight
  (endangers String)                   ; it suffers, or nobody reaches it
  (hides String)                       ; it cannot be seen: not at the edge, or not measured
  (vouches))

(claim sight-of (→ String Condition Sight))
(define (sight-of name c)
  (match c
    ((suffering _ _) (endangers (concat name " suffering")))
    (silent (endangers (concat name " silent")))
    (blind (hides (concat name " is blind")))
    (_ vouches)))

(claim sight (→ Objective String (Maybe Reading) Sight))
(define (sight o name r)
  (match r
    (nothing (hides (concat name " is not at the edge")))
    ((just x) (sight-of name (judge o x)))))

(claim if-danger (→ Sight (List String) (List String)))
(define (if-danger s more)
  (match s
    ((endangers why) (:: why more))
    (_ more)))

(claim dangers (→ Objective (List String) (List Reading) (List String)))
(define (dangers o names rs)
  (match names
    (nil nil)
    ((:: n rest) (if-danger (sight o n (find-reading n rs)) (dangers o rest rs)))))

(claim if-hidden (→ Sight (List String) (List String)))
(define (if-hidden s more)
  (match s
    ((hides why) (:: why more))
    (_ more)))

(claim blind-spots (→ Objective (List String) (List Reading) (List String)))
(define (blind-spots o names rs)
  (match names
    (nil nil)
    ((:: n rest) (if-hidden (sight o n (find-reading n rs)) (blind-spots o rest rs)))))

; How a pledge stands. It is not at risk, nor unvouched, without at least one name to answer for
; it.
(data Standing
  (at-risk String String (List String))       ; the pledge, and who endangers it
  (unvouched String String (List String))     ; the pledge, and who cannot be seen
  (kept String))

(claim standing-from (→ String (List String) (List String) Standing))
(define (standing-from name ds hs)
  (match* (ds hs)
    (((:: d rest) _) (at-risk name d rest))
    ((nil (:: h rest)) (unvouched name h rest))
    ((nil nil) (kept name))))

(claim standing (→ Objective (List Reading) Pledge Standing))
(define (standing o rs p)
  (standing-from (Pledge.name p)
                 (dangers o (Pledge.requires p) rs)
                 (blind-spots o (Pledge.requires p) rs)))

(claim standing-note (→ Standing Span))
(define (standing-note s)
  (match s
    ((at-risk name d rest)
     (toned bad (concat "«" (concat name (concat "» is at risk: " (join-with ", " (:: d rest)))))))
    ((unvouched name h rest)
     (toned caution (concat "«" (concat name (concat "» cannot be vouched for: "
                                                     (join-with ", " (:: h rest)))))))
    ((kept name) (toned good (concat "«" (concat name "» holds"))))))

(claim standing-rank (→ Standing Nat))
(define (standing-rank s)
  (match s
    ((at-risk _ _ _) 0)
    ((unvouched _ _ _) 1)
    ((kept _) 2)))

(claim standings (→ Objective (List Reading) (List Pledge) (List Standing)))
(define (standings o rs ps)
  (match ps
    (nil nil)
    ((:: p rest) (:: (standing o rs p) (standings o rs rest)))))

(claim standing-ranked? (→ Nat Standing Bool))
(define (standing-ranked? k s) (nat=? (standing-rank s) k))

(claim count-standing (→ Nat (List Standing) Nat))
(define (count-standing k ss) (length (filter (standing-ranked? k) ss)))
; §

; §headline
; How many services are in a condition of that rank.
(claim ranked? (→ Objective Nat Reading Bool))
(define (ranked? o k r) (nat=? (rank o r) k))

(claim count (→ Objective Nat (List Reading) Nat))
(define (count o k rs) (length (filter (ranked? o k) rs)))

(claim part (→ Nat String (List String)))
(define (part n word)
  (if (nat=? n 0) nil (list (concat (show n) (concat " " word)))))

; Everything else being absent, all is well; otherwise what is not, the most urgent first.
(claim summary (→ Nat (List String) String))
(define (summary total parts)
  (match parts
    (nil (if (nat=? total 0)
             "The limes is empty: no service was read"
             (concat "All is well: " (concat (show total) " services within their objectives"))))
    ((:: p rest) (concat (join-with ", " (:: p rest))
                         (concat ", of " (concat (show total) " services"))))))

(claim pledge-part (→ Nat String (List String)))
(define (pledge-part n what)
  (if (nat=? n 0)
      nil
      (list (concat (show n) (concat (if (nat=? n 1) " pledge " " pledges ") what)))))

(claim headline-of (→ Objective (List Standing) (List Reading) String))
(define (headline-of o ss rs)
  (summary (length rs)
           (++ (pledge-part (count-standing 0 ss) "at risk")
           (++ (pledge-part (count-standing 1 ss) "unvouched")
           (++ (part (count o 0 rs) "suffering")
               (++ (part (count o 1 rs) "silent")
                   (++ (part (count o 2 rs) "blind")
                       (part (count o 3 rs) "strained"))))))))

; The tone of the title is that of the worst thing on the page.
(claim worst-tone (→ Objective (List Standing) (List Reading) Tone))
(define (worst-tone o ss rs)
  (if (nat=? (+ (count o 0 rs) (count-standing 0 ss)) 0)
      (if (nat=? (+ (count-standing 1 ss) (+ (count o 1 rs) (+ (count o 2 rs) (count o 3 rs)))) 0)
          good
          caution)
      bad))

(claim standings-of (→ Model (List Reading) (List Standing)))
(define (standings-of m rs) (standings (Model.objective m) rs (Model.pledges m)))

(claim headline (→ Model Span))
(define (headline m)
  (match* ((Model.readings m) (Model.trouble m))
    ((nothing nothing) (toned muted "Limes: reading..."))
    ((nothing (just why)) (toned bad (concat "The limes cannot be read: " why)))
    (((just rs) nothing)
     (toned (worst-tone (Model.objective m) (standings-of m rs) rs)
            (headline-of (Model.objective m) (standings-of m rs) rs)))
    (((just rs) (just why))
     (toned caution
            (concat (headline-of (Model.objective m) (standings-of m rs) rs)
                    (concat " (stale: " (concat why ")")))))))
; §

(claim readings-or-none (→ (Maybe (List Reading)) (List Reading)))
(define (readings-or-none rs)
  (match rs
    (nothing nil)
    ((just xs) xs)))

; §render
(claim entries-of (→ Objective (List Reading) (List (Entry Message))))
(define (entries-of o rs)
  (match rs
    (nil nil)
    ((:: r rest) (:: (reading-entry o r) (entries-of o rest)))))

; Like the services: what is at risk first, then what cannot be vouched for, then what holds.
(claim urgent-first (→ (List Standing) (List Standing)))
(define (urgent-first ss)
  (++ (filter (standing-ranked? 0) ss)
      (++ (filter (standing-ranked? 1) ss)
          (filter (standing-ranked? 2) ss))))

(claim pledge-notes (→ (List Standing) (List (Block Message))))
(define (pledge-notes ss)
  (match ss
    (nil nil)
    ((:: s rest) (:: (note (standing-note s)) (pledge-notes rest)))))

(claim view (→ Model (Layout Message)))
(define (view m)
  (layout (:: (heading (headline m))
              (++ (pledge-notes (urgent-first (standings-of m (readings-or-none (Model.readings m)))))
                  (list (table nil
                       (entries-of (Model.objective m)
                                   (worst-first (Model.objective m)
                                                (readings-or-none (Model.readings m))))
                       (Model.opened m)))))
          nil))

(claim render (→ Model (Page Message)))
(define (render m) (lay-out (view m)))

; The application, given the objective (errors out of a thousand, and milliseconds) and the
; pledges to look after.
(claim limes (→ Edge Nat Nat (List Pledge) (App Model Message)))
(define (limes e max-errors max-duration pledges)
  (app (step (model (objective max-errors max-duration) pledges nothing nothing nothing)
             (list (read-again e)))
       (update e)
       render
       heard
       listening))
; §

; --- fake worlds, and sessions as examples ---

; A fake Prometheus. The probes ask by names, not PromQL: the world answers each query with the
; vector of that night, as Prometheus writes it in JSON.
(claim fake-edge Edge)
(define fake-edge
  (edge "http://prometheus" "5m"
        (list (probe "traefik" "service" "rate" "errors" "duration" "")
              (probe "queue" "queue" "queue" "" "" ""))))

(claim member (→ String Datum Datum))
(define (member k v) (cell (text k) v))

(claim object (→ (List Datum) Datum))
(define (object ms) (cell (text "{") (items-datum ms)))

(claim array (→ (List Datum) Datum))
(define (array xs) (cell (text "[") (items-datum xs)))

; One sample: the value of the label, and the value as Prometheus writes it.
(claim a-sample (→ String (List String) Datum))
(define (a-sample label s)
  (match s
    ((:: name (:: value nil))
     (object (list (member "metric" (object (list (member label (text name)))))
                   (member "value" (array (list (cell (text "#") (text "1796472000.5")) (text value)))))))
    (_ none)))

(claim vector-of (→ String (List (List String)) Datum))
(define (vector-of label samples)
  (object (list (member "status" (text "success"))
                (member "data" (object (list (member "resultType" (text "vector"))
                                             (member "result" (array (map (a-sample label) samples)))))))))

; The query of a request to Prometheus: the value of its first parameter, «query».
(claim asked-query (→ (List Datum) String))
(define (asked-query q)
  (match q
    ((:: (cell (text _) (text v)) _) v)
    (_ "")))

(claim known-order (List String))
(define known-order (list "api" "checkout" "queue" "reports" "search"))

(claim in-known-order (→ (List String) (List String) (List String)))
(define (in-known-order order ns)
  (match order
    (nil nil)
    ((:: o rest) (if (member? o ns) (:: o (in-known-order rest ns)) (in-known-order rest ns)))))

; A night, given what each query answers.
(claim a-night (→ (→ String Datum) World))
(define (a-night answer r)
  (match r
    (clock (just (gives (number 1796472000))))
    ((get-url _ q) (just (gives (text (asked-query q)))))
    ((parse-json body) (just (gives (answer body))))
    ((sort-texts ns) (just (gives (items-datum (map text (in-known-order known-order ns))))))
    (_ nothing)))

; §worlds
; A quiet evening: three services, all within one error in a hundred and half a second.
(claim quiet (→ String Datum))
(define (quiet q)
  (if (same? q "rate")
      (vector-of "service" (list (list "api" "12") (list "checkout" "1.5") (list "search" "5")))
      (if (same? q "errors")
          (vector-of "service" (list (list "api" "0.012") (list "checkout" "0") (list "search" "0.01")))
          (if (same? q "duration")
              (vector-of "service" (list (list "api" "0.12") (list "checkout" "0.21") (list "search" "0.095")))
              (vector-of "queue" nil)))))

(claim quiet-evening World)
(define quiet-evening (a-night quiet))

; A bad night: checkout fails seven requests in a hundred, search slows down, nobody reaches
; reports (and its percentile is NaN), and of queue the probe measures only the traffic.
(claim bad (→ String Datum))
(define (bad q)
  (if (same? q "rate")
      (vector-of "service" (list (list "api" "12") (list "checkout" "1.5") (list "reports" "0") (list "search" "5")))
      (if (same? q "errors")
          (vector-of "service" (list (list "api" "0.012") (list "checkout" "0.108") (list "search" "0.01")))
          (if (same? q "duration")
              (vector-of "service" (list (list "api" "0.12") (list "checkout" "0.84") (list "reports" "NaN")
                                         (list "search" "0.45")))
              (vector-of "queue" (list (list "queue" "0.6666")))))))

(claim bad-night World)
(define bad-night (a-night bad))

; Prometheus does not answer.
(claim no-prometheus World)
(define (no-prometheus r)
  (match r
    ((get-url _ _) (just (refuses "connection refused")))
    (_ (bad-night r))))
; §

; For the shell: a probe, the edge, and the readings as data (for whoever wants them as Lisp).
(claim probe-of (→ String String String String String String Probe))
(define (probe-of name label rate errors duration component) (probe name label rate errors duration component))

(claim edge-of (→ String String (List Probe) Edge))
(define (edge-of url window probes) (edge url window probes))

(claim measure (→ (Maybe Nat) Datum))
(define (measure v)
  (match v
    (nothing none)
    ((just n) (number n))))

(claim reading-datum (→ Reading Datum))
(define (reading-datum r)
  (items-datum (list (text (Reading.service r)) (measure (Reading.rate r)) (measure (Reading.errors r))
                     (measure (Reading.duration r)))))

(claim edge-data (→ Edge (Cmd Datum)))
(define (edge-data e) (as (λ (rs) (items-datum (map reading-datum rs))) (read-edge e)))

; For the shell: a pledge as the charter writes it, its name and what it requires.
(claim pledge-named (→ String (List String) Pledge))
(define (pledge-named name requires) (pledge name requires))

(claim watch (App Model Message))
(define watch (limes fake-edge 10 500 nil))

; The same watch, looking after what a shop undertakes.
(claim guard (App Model Message))
(define guard
  (limes fake-edge 10 500 (list (pledge "sell" (list "api" "checkout"))
                      (pledge "find" (list "search"))
                      (pledge "report" (list "reports" "queue"))
                      (pledge "archive" (list "api" "vault")))))

; §examples
; When all is well the title says so, and that is the whole page.
(claim all-is-well
  (≡ (session watch quiet-evening nil)
     "All is well: 3 services within their objectives\napi       fine  errors 0.1%, p95 120ms, rate 720/min\ncheckout  fine  errors 0.0%, p95 210ms, rate 90/min\nsearch    fine  errors 0.2%, p95 95ms, rate 300/min"))
(define all-is-well auto)

; When it is not, the title counts what is wrong and the worst comes first.
(claim where-it-hurts
  (≡ (session watch bad-night nil)
     "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout  suffering  errors 7.2%, limit 1.0%, and 1 more\nreports   silent     no request reaches it\nqueue     blind      no probe measures its errors or its duration\nsearch    strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi       fine       errors 0.1%, p95 120ms, rate 720/min"))
(define where-it-hurts auto)

; RET on a service shows each signal against its limit.
(claim one-opened
  (≡ (session watch bad-night (list (open "checkout")))
     "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout  suffering  errors 7.2%, limit 1.0%, and 1 more\n    rate    90/min\n    errors  7.2%    limit 1.0%   beyond\n    p95     840ms   limit 500ms  beyond\nreports   silent     no request reaches it\nqueue     blind      no probe measures its errors or its duration\nsearch    strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi       fine       errors 0.1%, p95 120ms, rate 720/min"))
(define one-opened auto)

; If Prometheus does not answer, the page does not pretend that all is well.
(claim not-reachable
  (≡ (session watch no-prometheus nil)
     "The limes cannot be read: Prometheus does not answer at http://prometheus: connection refused\n» the limes cannot be read: Prometheus does not answer at http://prometheus: connection refused"))
(define not-reachable auto)

; With the pledges of the stacks: not only which service suffers, but what is at stake.
(claim what-is-at-stake
  (≡ (session guard bad-night nil)
     "2 pledges at risk, 1 pledge unvouched, 1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\n«sell» is at risk: checkout suffering\n«report» is at risk: reports silent\n«archive» cannot be vouched for: vault is not at the edge\n«find» holds\ncheckout  suffering  errors 7.2%, limit 1.0%, and 1 more\nreports   silent     no request reaches it\nqueue     blind      no probe measures its errors or its duration\nsearch    strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi       fine       errors 0.1%, p95 120ms, rate 720/min"))
(define what-is-at-stake auto)
; §
