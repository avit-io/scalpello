#lang bottega
(require bottega/lib/text "../sdk/position.rkt" "../sdk/app.rkt" "../sdk/session.rkt")
; The perimeter: is everything well, and if not, where does it hurt?
;
; A landing page for whoever is on call. Every service is looked at from its edge, where its users
; meet it, through the three signals of RED: the Rate of requests, the Errors among them, the
; Duration they take. The title says at once whether all is well; the rows are the services, the
; worst first; RET on one shows every signal against its objective.
;
; Where the numbers come from cannot be seen from here. The shell offers one service,
; "perimeter/read", and behind it stand the PROBES: each knows how to ask Prometheus for the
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

; A measure is a number, or nothing at all; anything else is not a measure.
(claim measure-from (→ Datum (Maybe (Maybe Nat))))
(define (measure-from d)
  (match d
    (none (just nothing))
    ((number n) (just (just n)))
    (_ nothing)))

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
     (reading-with s (measure-from r) (measure-from e) (measure-from du)))
    (_ nothing)))

(claim together (→ (Maybe Reading) (Maybe (List Reading)) (Maybe (List Reading))))
(define (together r rs)
  (match* (r rs)
    (((just x) (just xs)) (just (:: x xs)))
    ((_ _) nothing)))

(claim list-from (→ Datum (Maybe (List Reading))))
(define (list-from d)
  (match d
    (none (just nil))
    ((cell x rest) (together (reading-from x) (list-from rest)))
    (_ nothing)))

; §model
(record Model
  (objective Objective)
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
  (match (list-from d)
    (nothing not-understood)
    ((just rs) (arrived rs))))

; The shell answers a text when it could not read: the reason.
(claim from-world (→ String Datum Message))
(define (from-world _label d)
  (match d
    ((text why) (unreachable why))
    (_ (from-readings d))))

(claim toggle (→ String (Maybe String) (Maybe String)))
(define (toggle k opened)
  (match opened
    (nothing (just k))
    ((just j) (if (same? j k) nothing (just k)))))

(claim read-again Request)
(define read-again (call "readings" "perimeter/read" nil))

; §update
(claim update (→ Model Message (Step Model)))
(define (update m msg)
  (match msg
    ((arrived rs)
     (step (model (Model.objective m) (just rs) nothing (Model.opened m)) nil))
    ((unreachable why)
     (step (model (Model.objective m) (Model.readings m) (just why) (Model.opened m))
           (list (say (concat "the perimeter cannot be read: " why)))))
    (not-understood
     (step (model (Model.objective m) (Model.readings m)
                  (just "the answer does not have the shape of a list of readings")
                  (Model.opened m))
           (list (say "did not understand the readings"))))
    ((open k)
     (step (model (Model.objective m) (Model.readings m) (Model.trouble m)
                  (toggle k (Model.opened m)))
           nil))
    (reload (step m (list read-again)))))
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

(claim pad (→ String Nat String))            ; s, and spaces up to n characters
(define (pad s n) (concat s (substring "                        " 0 (∸ n (string-length s)))))

; One signal against its limit, for the opened service.
(claim against (→ Nat Nat String))
(define (against lim x)
  (if (<? lim x) "beyond" (if (near? lim x) "near" "within")))

(claim signal-line (→ Signal (Maybe Nat) (Maybe Nat) String))
(define (signal-line s lim v)
  (concat "    "
          (concat (pad (signal-name s) 8)
                  (match* (v lim)
                    ((nothing _) "not measured")
                    (((just x) nothing) (value-text s x))
                    (((just x) (just l))
                     (concat (pad (value-text s x) 10)
                             (concat (pad (concat "limit " (value-text s l)) 16)
                                     (against l x))))))))

(claim detail-rows (→ Objective Reading (List (Row Message))))
(define (detail-rows o r)
  (list (row (concat (Reading.service r) "/rate")
             (signal-line the-rate nothing (Reading.rate r)) nil)
        (row (concat (Reading.service r) "/errors")
             (signal-line the-errors (just (Objective.max-errors o)) (Reading.errors r)) nil)
        (row (concat (Reading.service r) "/p95")
             (signal-line the-duration (just (Objective.max-duration o)) (Reading.duration r)) nil)))

(claim rows-of-reading (→ Objective Reading (Maybe String) (List (Row Message))))
(define (rows-of-reading o r opened)
  (:: (row (Reading.service r)
           (concat (pad (Reading.service r) 18)
                   (concat (pad (condition-word (judge o r)) 11)
                           (reason (judge o r) r)))
           (list (action "RET" "signals" (open (Reading.service r)))))
      (match opened
        (nothing nil)
        ((just k) (if (same? k (Reading.service r)) (detail-rows o r) nil)))))

(claim rows-of (→ Objective (List Reading) (Maybe String) (List (Row Message))))
(define (rows-of o rs opened)
  (match rs
    (nil nil)
    ((:: r rest) (++ (rows-of-reading o r opened) (rows-of o rest opened)))))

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
             "The perimeter is empty: no service was read"
             (concat "All is well: " (concat (show total) " services within their objectives"))))
    ((:: p rest) (concat (join-with ", " (:: p rest))
                         (concat ", of " (concat (show total) " services"))))))

(claim headline-of (→ Objective (List Reading) String))
(define (headline-of o rs)
  (summary (length rs)
           (++ (part (count o 0 rs) "suffering")
               (++ (part (count o 1 rs) "silent")
                   (++ (part (count o 2 rs) "blind")
                       (part (count o 3 rs) "strained"))))))

(claim headline (→ Model String))
(define (headline m)
  (match* ((Model.readings m) (Model.trouble m))
    ((nothing nothing) "The perimeter: reading...")
    ((nothing (just why)) (concat "The perimeter cannot be read: " why))
    (((just rs) nothing) (headline-of (Model.objective m) rs))
    (((just rs) (just why))
     (concat (headline-of (Model.objective m) rs) (concat " (stale: " (concat why ")"))))))
; §

(claim readings-or-none (→ (Maybe (List Reading)) (List Reading)))
(define (readings-or-none rs)
  (match rs
    (nothing nil)
    ((just xs) xs)))

; §render
(claim render (→ Model (Screen Message)))
(define (render m)
  (screen (headline m)
          (rows-of (Model.objective m)
                   (worst-first (Model.objective m) (readings-or-none (Model.readings m)))
                   (Model.opened m))
          (list (action "g" "reload" reload))))

; The application, given the objective: errors out of a thousand, and milliseconds.
(claim perimeter (→ Nat Nat (App Model Message)))
(define (perimeter max-errors max-duration)
  (app (step (model (objective max-errors max-duration) nothing nothing nothing)
             (list read-again))
       update
       render
       from-world))
; §

; --- fake worlds, and sessions as examples ---

(claim measure (→ (Maybe Nat) Datum))
(define (measure v)
  (match v
    (nothing none)
    ((just n) (number n))))

(claim entry (→ String (Maybe Nat) (Maybe Nat) (Maybe Nat) Datum))
(define (entry s r e d)
  (cell (text s) (cell (measure r) (cell (measure e) (cell (measure d) none)))))

(claim answering (→ Datum Request (Maybe Datum)))
(define (answering d r)
  (match r
    ((call _ _ _) (just d))
    (_ nothing)))

; §worlds
; A quiet evening: three services, all within one error in a hundred and half a second.
(claim quiet-evening World)
(define (quiet-evening r)
  (answering (cell (entry "api" (just 720) (just 1) (just 120))
                   (cell (entry "checkout" (just 90) (just 0) (just 210))
                         (cell (entry "search" (just 300) (just 2) (just 95)) none)))
             r))

; A bad night: checkout fails seven requests in a hundred, search slows down, nobody reaches
; reports, and of queue the probe measures only the traffic.
(claim bad-night World)
(define (bad-night r)
  (answering (cell (entry "api" (just 720) (just 1) (just 120))
                   (cell (entry "checkout" (just 90) (just 72) (just 840))
                         (cell (entry "queue" (just 40) nothing nothing)
                               (cell (entry "reports" (just 0) nothing nothing)
                                     (cell (entry "search" (just 300) (just 2) (just 450))
                                           none)))))
             r))

; Prometheus does not answer.
(claim no-prometheus World)
(define (no-prometheus r) (answering (text "connection refused") r))
; §

(claim watch (App Model Message))
(define watch (perimeter 10 500))

; §examples
; When all is well the title says so, and that is the whole page.
(claim all-is-well
  (≡ (session watch quiet-evening nil)
     "All is well: 3 services within their objectives\napi               fine       errors 0.1%, p95 120ms, rate 720/min\ncheckout          fine       errors 0.0%, p95 210ms, rate 90/min\nsearch            fine       errors 0.2%, p95 95ms, rate 300/min"))
(define all-is-well auto)

; When it is not, the title counts what is wrong and the worst comes first.
(claim where-it-hurts
  (≡ (session watch bad-night nil)
     "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout          suffering  errors 7.2%, limit 1.0%, and 1 more\nreports           silent     no request reaches it\nqueue             blind      no probe measures its errors or its duration\nsearch            strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi               fine       errors 0.1%, p95 120ms, rate 720/min"))
(define where-it-hurts auto)

; RET on a service shows each signal against its limit.
(claim one-opened
  (≡ (session watch bad-night (list (open "checkout")))
     "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout          suffering  errors 7.2%, limit 1.0%, and 1 more\n    rate    90/min\n    errors  7.2%      limit 1.0%      beyond\n    p95     840ms     limit 500ms     beyond\nreports           silent     no request reaches it\nqueue             blind      no probe measures its errors or its duration\nsearch            strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi               fine       errors 0.1%, p95 120ms, rate 720/min"))
(define one-opened auto)

; If Prometheus does not answer, the page does not pretend that all is well.
(claim not-reachable
  (≡ (session watch no-prometheus nil)
     "The perimeter cannot be read: connection refused\n» the perimeter cannot be read: connection refused"))
(define not-reachable auto)
; §
