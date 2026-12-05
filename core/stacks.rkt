#lang bottega
(require bottega/lib/text "../sdk/position.rkt" "../sdk/app.rkt")
; Il modello di ciò che gira sui cluster. È una proposta da discutere: per ora ci sono solo i tipi
; e le regole, non l'applicazione che li mostra, e niente di qui è ancora compilato per Emacs.
;
; Le parole. Un'OPERA è ciò che si consegna intero: quello che ArgoCD chiama Application. È fatta di
; COMPONENTI, e ogni componente ha un GENERE, che dice che cosa vuol dire per lui «stare bene»:
;
;   servizio   gira sempre e risponde a qualcuno
;   worker     gira sempre e lavora per conto suo (consuma una coda, per esempio)
;   job        parte, finisce, e conta com'è finito
;
; Gli stati sono due, e hanno tipi diversi. Il DICHIARATO è ciò che sta scritto in git: è l'unica
; cosa che si cambia, con un commit, e ArgoCD lo porta sui cluster. L'OSSERVATO è ciò che i cluster
; dicono di sé: si legge soltanto. Da qui non si tocca mai un cluster.
;
; Ciò che è vietato non si può scrivere (un'immagine «latest», meno copie del minimo senza una
; pausa dichiarata). Ciò che è rischioso si può scrivere, ma l'opera avvisa: se un cambio toglie
; una capacità che l'opera promette, lo dice prima.

; §immagini
; Un'immagine dichiarata ha un nome e una versione vera: né vuota né «latest». Non c'è modo di
; costruirne una che non lo sia. Ciò che si osserva, invece, è un testo qualunque: su un cluster
; può girare di tutto, ed è bene poterlo vedere.
(claim real-version? (→ String Bool))
(define (real-version? v) (and (not (same? v "")) (not (same? v "latest"))))

(record Image
  (name String)
  (version String)
  (real (So (real-version? version))))

(claim image-text (→ Image String))
(define (image-text i) (concat (Image.name i) (concat ":" (Image.version i))))

; Dal testo "nome:versione", se è un'immagine che si può dichiarare.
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

; §generi
(data Kind
  (service)
  (worker)
  (job))

; Chi gira sempre o ha delle copie attive, o è in pausa: e la pausa si dichiara, con la sua ragione.
(data Presence
  (active Nat)
  (paused String))

(record Steady
  (image Image)
  (presence Presence))

; Chi parte e finisce: quale immagine, e la pausa, se è dichiarata.
(record OneShot
  (image Image)
  (pause (Maybe String)))

; Il dichiarato dipende dal genere: di un job non si possono nemmeno scrivere le copie.
(claim Declared (→ Kind Type))
(define (Declared g)
  (match g
    (service Steady)
    (worker Steady)
    (job OneShot)))
; §

; §osservato
(record Live
  (ready Nat)            ; le copie che rispondono adesso
  (image String))

(data Outcome
  (never-ran)
  (in-progress)
  (succeeded)
  (failed))

(record LastRun
  (outcome Outcome)           ; com'è finita l'ultima volta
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
  (synced Bool)                  ; ArgoCD ha già portato sul cluster ciò che git dichiara
  (observed (Observed kind)))
; §

; §salute
; La distanza fra ciò che è dichiarato e ciò che c'è, in una parola.
(data Health
  (aligned)
  (resting)                 ; in pausa, come dichiarato
  (unsynced)      ; git è cambiato, il cluster non l'ha ancora ricevuto
  (converging)        ; il cluster l'ha ricevuto e ci sta arrivando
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

; §regole
; Un cluster ha un ambiente, e il minimo di copie dipende da quello e dal genere.
(data Environment
  (production)
  (staging))

(claim minimum (→ Environment Kind Nat))
(define (minimum a g)
  (match* (a g)
    ((production service) 2)
    ((production worker) 1)
    ((_ _) 0)))

; Sotto il minimo si scende in un modo solo: dichiarando la pausa, e dicendo perché.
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

; Un cambio è un dichiarato nuovo con la prova che le regole lo ammettono. In git si può scrivere
; solo un cambio: uno stato vietato non arriva a essere un commit.
(record (Change (a Environment) (g Kind))
  (new (Declared g))
  (allowed (So (allowed? a g new))))

(claim change? (Π ((a Environment) (g Kind) (d (Declared g))) (Maybe (Change a g))))
(define (change? a g d)
  (decide (allowed? a g d)
          (λ (yes) (just (change d yes)))
          (λ (_) nothing)))

; Quando un cambio non passa, la regola si dice a parole.
(claim rule (→ Environment Kind String))
(define (rule a g)
  (concat "at least "
          (concat (show (minimum a g))
                  " replicas are needed here; to go below, declare a pause, with its reason")))
; §

; §opere
; Un'opera vive su più cluster, e su ognuno ha i suoi componenti: è la vista federata.
(record Placement
  (cluster String)
  (environment Environment)
  (components (List Component)))

; Una capacità è ciò che l'opera promette a chi la usa, e i componenti senza i quali non la dà.
(record Pledge
  (name String)
  (requires (List String)))

(record Stack
  (name String)
  (pledges (List Pledge))
  (placements (List Placement)))
; §

; §capacità
; Un componente «c'è» in due sensi: perché è dichiarato attivo, o perché adesso risponde.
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

; Fra questi componenti ce n'è uno con quel nome che supera la prova?
(claim among-these? (→ (→ Component Bool) String (List Component) Bool))
(define (among-these? p name cs)
  (match cs
    (nil false)
    ((:: c rest) (or (and (same? name (Component.name c)) (p c)) (among-these? p name rest)))))

(claim production? (→ Environment Bool))
(define (production? a) (match a (production true) (staging false)))

; Basta un cluster di produzione: è ciò che la federazione dà in più.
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

; I componenti richiesti che non superano la prova su nessun cluster di produzione.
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

; L'avviso su una capacità. Prima ciò che è dichiarato: se la promessa manca già lì, il resto non
; conta. Poi ciò che si osserva.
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

; Che cosa l'opera, così com'è, non garantisce. Si calcola anche sull'opera come sarebbe dopo un
; cambio: è così che il tempo di fermo si vede prima di causarlo.
(claim warnings (→ Stack (List String)))
(define (warnings o) (warnings-of (Stack.pledges o) (Stack.placements o)))
; §

; §adattatore
; Il repository che ArgoCD legge si può scrivere, ma la sua forma non la si decide: valori di Helm,
; Kustomize, YAML di un altro gruppo. Fra il modello e quel repository sta un ADATTATORE, e da qui
; è opaco: non si dimostra niente di come scrive. Ciò che dichiara sono le sue FACOLTÀ: quali
; aspetti del modello sa esprimere in quel repository, genere per genere.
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

; Quali aspetti cambiano fra un dichiarato e l'altro.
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

; Gli aspetti che il cambio tocca e che quell'adattatore non sa scrivere.
(claim beyond-capabilities (Π ((f Capabilities) (g Kind)) (→ (Declared g) (Declared g) (List Aspect))))
(define (beyond-capabilities f g v n)
  (filter (λ (x) (not (among-aspects? x (writable f g)))) (touched g v n)))

(claim empty? (→ (List Aspect) Bool))
(define (empty? xs) (match xs (nil true) ((:: _ _) false)))

(claim expressible? (Π ((f Capabilities) (g Kind)) (→ (Declared g) (Declared g) Bool)))
(define (expressible? f g v n) (empty? (beyond-capabilities f g v n)))

; Una scrittura è ciò che si può chiedere a un adattatore: un cambio ammesso dalle regole, con la
; prova che tocca solo ciò che quell'adattatore sa esprimere. Il tipo ricorda di quale adattatore,
; di quale ambiente e a partire da quale stato si parla.
(record (Write (f Capabilities) (a Environment) (g Kind) (old (Declared g)))
  (change (Change a g))
  (expressible (So (expressible? f g old (Change.new change)))))

; Il giudizio su un cambio, a parole: così un rifiuto dice quale regola, o quale aspetto.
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

; §confine
; Dal mondo arrivano dati, non componenti. Chi li porta (il lettore dei cluster, l'adattatore del
; repository) li dà in una forma semplice, e qui diventano valori del modello solo se ne hanno la
; forma; altrimenti si dice che cosa non va.
;
;   dichiarato di chi gira sempre   ("immagine:versione" 3)  oppure  ("immagine:versione" "ragione della pausa")
;   dichiarato di un job            ("immagine:versione")    oppure  ("immagine:versione" "ragione della pausa")
;   osservato di chi gira sempre    (2 "immagine:versione")           le copie pronte, e che cosa gira
;   osservato di un job             ("riuscito" "immagine:versione")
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

; Un componente è sincronizzato quando ciò che git dichiara e ciò che al cluster è stato chiesto
; non differiscono in nessun aspetto: è lo stesso confronto che dice che cosa tocca un cambio.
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

; Ciò che il guscio chiama: il nome, il genere a parole, e i tre dati.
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

; Un adattatore dichiara le sue facoltà a parole: "immagine", "copie", "pausa", genere per genere.
; ponytail: una parola che non è un aspetto viene lasciata cadere in silenzio; dirlo, quando morde.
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

; Il giudizio su un cambio, a partire dai dati: se il nuovo non si legge (un'immagine «latest»),
; è vietato, e la ragione è quella della lettura.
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

; --- un'opera di esempio, e i fatti ---

(claim api-142 Image)
(define api-142 (image "api" "1.4.2" auto))
(claim checkout-20 Image)
(define checkout-20 (image "checkout" "2.0" auto))

(claim api-on (→ Presence Nat Component))
(define (api-on p ready) (component "api" service (steady api-142 p) true (live ready "api:1.4.2")))
(claim checkout-on (→ Presence Nat Component))
(define (checkout-on p ready) (component "checkout" service (steady checkout-20 p) true (live ready "checkout:2.0")))

; Un negozio su due cluster di produzione. Promette di «vendere», per cui servono api e cassa.
(claim shop (→ Presence Nat Presence Nat Stack))
(define (shop checkout-eu ready-eu checkout-us ready-us)
  (stack "shop"
         (list (pledge "sell" (list "api" "checkout")))
         (list (placement "prod-eu" production (list (api-on (active 3) 3) (checkout-on checkout-eu ready-eu)))
               (placement "prod-us" production (list (api-on (active 3) 3) (checkout-on checkout-us ready-us))))))

; §fatti
; Un'immagine senza versione, o «latest», non si può dichiarare.
(claim no-latest (≡ (image-from "api:latest") nothing))
(define no-latest auto)
(claim no-missing-version (≡ (image-from "api") nothing))
(define no-missing-version auto)

; In produzione un servizio non scende sotto due copie…
(claim below-minimum (≡ (allowed? production service (steady api-142 (active 1))) false))
(define below-minimum auto)
; …a meno di dichiarare una pausa, dicendo perché.
(claim with-a-pause (≡ (allowed? production service (steady api-142 (paused "database migration"))) true))
(define with-a-pause auto)
(claim not-without-reason (≡ (allowed? production service (steady api-142 (paused ""))) false))
(define not-without-reason auto)

; Tutto attivo: nessun avviso.
(claim all-well (≡ (warnings (shop (active 2) 2 (active 2) 2)) nil))
(define all-well auto)
; La cassa in pausa su un cluster solo: l'altro regge, e la promessa tiene.
(claim the-other-holds (≡ (warnings (shop (paused "maintenance") 0 (active 2) 2)) nil))
(define the-other-holds auto)
; In pausa su tutti e due: il cambio è ammesso, ma l'opera avvisa che non si vende più.
(claim downtime
  (≡ (warnings (shop (paused "maintenance") 0 (paused "maintenance") 0))
     (list "does not undertake «sell»: paused checkout")))
(define downtime auto)
; Dichiarata attiva ovunque, ma non risponde da nessuna parte: la promessa c'è, e non è mantenuta.
(claim not-answering
  (≡ (warnings (shop (active 2) 0 (active 2) 0))
     (list "does not deliver «sell»: not answering checkout")))
(define not-answering auto)
; §

; §adattatori-di-esempio
; Un repository di valori Helm come se ne trovano: si scrivono immagine e copie, la pausa no.
(claim plain-helm Capabilities)
(define plain-helm
  (capabilities (list the-image the-replicas) (list the-image the-replicas) (list the-image)))

; Un repository le cui dichiarazioni sono fatte per questo modello: si scrive tutto.
(claim in-house Capabilities)
(define in-house
  (capabilities (list the-image the-replicas the-pause) (list the-image the-replicas the-pause) (list the-image the-pause)))

; Da tre a quattro copie: lo sanno scrivere tutti e due.
(claim scaling-is-fine
  (≡ (judge plain-helm production service (steady api-142 (active 3)) (steady api-142 (active 4)))
     permitted))
(define scaling-is-fine auto)

; La pausa: le regole la ammettono, ma quel repository non ha dove scriverla.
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

; Sotto il minimo: vietato dalle regole, qualunque sia l'adattatore.
(claim only-one-replica
  (≡ (judge in-house production service (steady api-142 (active 3)) (steady api-142 (active 1)))
     (forbidden "at least 2 replicas are needed here; to go below, declare a pause, with its reason")))
(define only-one-replica auto)
; §

; §fatti-al-confine
(claim three-replicas Datum)
(define three-replicas (cell (text "api:1.4.2") (cell (number 3) none)))
(claim one-replica Datum)
(define one-replica (cell (text "api:1.4.2") (cell (number 1) none)))
(claim with-latest Datum)
(define with-latest (cell (text "api:latest") (cell (number 3) none)))

; «latest» non arriva nemmeno a essere un cambio: il rifiuto dice perché.
(claim latest-from-world
  (≡ (judge-data in-house "production" "service" three-replicas with-latest)
     (forbidden "«api:latest» cannot be declared: an image needs a real version, not «latest»")))
(define latest-from-world auto)

(claim one-replica-from-world
  (≡ (judge-data in-house "production" "service" three-replicas one-replica)
     (forbidden "at least 2 replicas are needed here; to go below, declare a pause, with its reason")))
(define one-replica-from-world auto)

(claim staging-allows-one (≡ (judge-data in-house "prova" "service" three-replicas one-replica) permitted))
(define staging-allows-one auto)
; §
