#lang bottega
(require bottega/lib/text "../emacs/posizione.rkt" "../emacs/app.rkt")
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
(claim versione-vera? (→ String Bool))
(define (versione-vera? v) (and (not (same? v "")) (not (same? v "latest"))))

(record Immagine
  (nome String)
  (versione String)
  (vera (So (versione-vera? versione))))

(claim scritta (→ Immagine String))
(define (scritta i) (concat (Immagine.nome i) (concat ":" (Immagine.versione i))))

; Dal testo "nome:versione", se è un'immagine che si può dichiarare.
(claim con-versione (→ String String (Maybe Immagine)))
(define (con-versione n v)
  (decidi (versione-vera? v)
          (λ (sì) (just (immagine n v sì)))
          (λ (_) nothing)))

(claim immagine-dai-pezzi (→ (List String) (Maybe Immagine)))
(define (immagine-dai-pezzi ps)
  (match ps
    ((:: n (:: v nil)) (con-versione n v))
    (_ nothing)))

(claim immagine-da (→ String (Maybe Immagine)))
(define (immagine-da testo) (immagine-dai-pezzi (split testo ":")))
; §

; §generi
(data Genere
  (servizio)
  (worker)
  (job))

; Chi gira sempre o ha delle copie attive, o è in pausa: e la pausa si dichiara, con la sua ragione.
(data Presenza
  (attive Nat)
  (in-pausa String))

(record Stabile
  (immagine Immagine)
  (presenza Presenza))

; Chi parte e finisce: quale immagine, e la pausa, se è dichiarata.
(record ATermine
  (immagine Immagine)
  (pausa (Maybe String)))

; Il dichiarato dipende dal genere: di un job non si possono nemmeno scrivere le copie.
(claim Dichiarato (→ Genere Type))
(define (Dichiarato g)
  (match g
    (servizio Stabile)
    (worker Stabile)
    (job ATermine)))
; §

; §osservato
(record Girano
  (pronte Nat)            ; le copie che rispondono adesso
  (immagine String))

(data Esito
  (mai-partito)
  (in-corso)
  (riuscito)
  (fallito))

(record Corso
  (esito Esito)           ; com'è finita l'ultima volta
  (immagine String))

(claim Osservato (→ Genere Type))
(define (Osservato g)
  (match g
    (servizio Girano)
    (worker Girano)
    (job Corso)))

(record Componente
  (nome String)
  (genere Genere)
  (dichiarato (Dichiarato genere))
  (sincronizzato Bool)                  ; ArgoCD ha già portato sul cluster ciò che git dichiara
  (osservato (Osservato genere)))
; §

; §salute
; La distanza fra ciò che è dichiarato e ciò che c'è, in una parola.
(data Salute
  (allineato)
  (fermo)                 ; in pausa, come dichiarato
  (da-sincronizzare)      ; git è cambiato, il cluster non l'ha ancora ricevuto
  (in-convergenza)        ; il cluster l'ha ricevuto e ci sta arrivando
  (guasto))

(claim salute-stabile (→ Stabile Girano Salute))
(define (salute-stabile d o)
  (match (Stabile.presenza d)
    ((in-pausa _) (if (nat=? (Girano.pronte o) 0) fermo in-convergenza))
    ((attive n) (if (and (nat=? n (Girano.pronte o))
                         (same? (scritta (Stabile.immagine d)) (Girano.immagine o)))
                    allineato
                    in-convergenza))))

(claim salute-a-termine (→ ATermine Corso Salute))
(define (salute-a-termine d o)
  (match (Corso.esito o)
    (fallito guasto)
    (in-corso in-convergenza)
    (riuscito (if (same? (scritta (ATermine.immagine d)) (Corso.immagine o)) allineato in-convergenza))
    (mai-partito (match (ATermine.pausa d)
                   (nothing in-convergenza)
                   ((just _) fermo)))))

(claim salute-per-genere (Π ((g Genere)) (→ (Dichiarato g) (Osservato g) Salute)))
(define (salute-per-genere g d o)
  (match g
    (servizio (salute-stabile d o))
    (worker (salute-stabile d o))
    (job (salute-a-termine d o))))

(claim salute (→ Componente Salute))
(define (salute c)
  (if (Componente.sincronizzato c)
      (salute-per-genere (Componente.genere c) (Componente.dichiarato c) (Componente.osservato c))
      da-sincronizzare))
; §

; §regole
; Un cluster ha un ambiente, e il minimo di copie dipende da quello e dal genere.
(data Ambiente
  (produzione)
  (prova))

(claim minimo (→ Ambiente Genere Nat))
(define (minimo a g)
  (match* (a g)
    ((produzione servizio) 2)
    ((produzione worker) 1)
    ((_ _) 0)))

; Sotto il minimo si scende in un modo solo: dichiarando la pausa, e dicendo perché.
(claim presenza-ammessa? (→ Nat Presenza Bool))
(define (presenza-ammessa? m p)
  (match p
    ((attive n) (≤? m n))
    ((in-pausa ragione) (not (same? ragione "")))))

(claim ammesso? (Π ((a Ambiente) (g Genere)) (→ (Dichiarato g) Bool)))
(define (ammesso? a g d)
  (match g
    (servizio (presenza-ammessa? (minimo a servizio) (Stabile.presenza d)))
    (worker (presenza-ammessa? (minimo a worker) (Stabile.presenza d)))
    (job true)))

; Un cambio è un dichiarato nuovo con la prova che le regole lo ammettono. In git si può scrivere
; solo un cambio: uno stato vietato non arriva a essere un commit.
(record (Cambio (a Ambiente) (g Genere))
  (nuovo (Dichiarato g))
  (ammesso (So (ammesso? a g nuovo))))

(claim cambio? (Π ((a Ambiente) (g Genere) (d (Dichiarato g))) (Maybe (Cambio a g))))
(define (cambio? a g d)
  (decidi (ammesso? a g d)
          (λ (sì) (just (cambio d sì)))
          (λ (_) nothing)))

; Quando un cambio non passa, la regola si dice a parole.
(claim regola (→ Ambiente Genere String))
(define (regola a g)
  (concat "qui servono almeno "
          (concat (show (minimo a g))
                  " copie; per scendere sotto si dichiara una pausa, con la sua ragione")))
; §

; §opere
; Un'opera vive su più cluster, e su ognuno ha i suoi componenti: è la vista federata.
(record Dispiegamento
  (cluster String)
  (ambiente Ambiente)
  (componenti (List Componente)))

; Una capacità è ciò che l'opera promette a chi la usa, e i componenti senza i quali non la dà.
(record Capacità
  (nome String)
  (richiede (List String)))

(record Opera
  (nome String)
  (promette (List Capacità))
  (dove (List Dispiegamento)))
; §

; §capacità
; Un componente «c'è» in due sensi: perché è dichiarato attivo, o perché adesso risponde.
(claim dichiarato-attivo? (Π ((g Genere)) (→ (Dichiarato g) Bool)))
(define (dichiarato-attivo? g d)
  (match g
    (servizio (match (Stabile.presenza d) ((attive n) (≤? 1 n)) ((in-pausa _) false)))
    (worker (match (Stabile.presenza d) ((attive n) (≤? 1 n)) ((in-pausa _) false)))
    (job (match (ATermine.pausa d) (nothing true) ((just _) false)))))

(claim osservato-vivo? (Π ((g Genere)) (→ (Osservato g) Bool)))
(define (osservato-vivo? g o)
  (match g
    (servizio (≤? 1 (Girano.pronte o)))
    (worker (≤? 1 (Girano.pronte o)))
    (job (match (Corso.esito o) (fallito false) (_ true)))))

(claim promesso? (→ Componente Bool))
(define (promesso? c) (dichiarato-attivo? (Componente.genere c) (Componente.dichiarato c)))

(claim mantenuto? (→ Componente Bool))
(define (mantenuto? c) (osservato-vivo? (Componente.genere c) (Componente.osservato c)))

; Fra questi componenti ce n'è uno con quel nome che supera la prova?
(claim fra-questi? (→ (→ Componente Bool) String (List Componente) Bool))
(define (fra-questi? p nome cs)
  (match cs
    (nil false)
    ((:: c resto) (or (and (same? nome (Componente.nome c)) (p c)) (fra-questi? p nome resto)))))

(claim in-produzione? (→ Ambiente Bool))
(define (in-produzione? a) (match a (produzione true) (prova false)))

; Basta un cluster di produzione: è ciò che la federazione dà in più.
(claim da-qualche-parte? (→ (→ Componente Bool) String (List Dispiegamento) Bool))
(define (da-qualche-parte? p nome ds)
  (match ds
    (nil false)
    ((:: d resto)
     (or (and (in-produzione? (Dispiegamento.ambiente d))
              (fra-questi? p nome (Dispiegamento.componenti d)))
         (da-qualche-parte? p nome resto)))))

(claim tenendo (→ Bool String (List String) (List String)))
(define (tenendo c x xs) (match c (true (:: x xs)) (false xs)))

; I componenti richiesti che non superano la prova su nessun cluster di produzione.
(claim mancanti (→ (→ Componente Bool) (List String) (List Dispiegamento) (List String)))
(define (mancanti p nomi ds)
  (match nomi
    (nil nil)
    ((:: n resto) (tenendo (not (da-qualche-parte? p n ds)) n (mancanti p resto ds)))))

(claim elenca (→ (List String) String))
(define (elenca ns)
  (match ns
    (nil "")
    ((:: n nil) n)
    ((:: n resto) (concat n (concat ", " (elenca resto))))))

; L'avviso su una capacità. Prima ciò che è dichiarato: se la promessa manca già lì, il resto non
; conta. Poi ciò che si osserva.
(claim avviso-da (→ String (List String) (List String) (List String)))
(define (avviso-da nome fermi muti)
  (match* (fermi muti)
    ((nil nil) nil)
    (((:: f fs) _) (list (concat "non promette «" (concat nome (concat "»: in pausa " (elenca (:: f fs)))))))
    ((nil (:: m ms)) (list (concat "non mantiene «" (concat nome (concat "»: non risponde " (elenca (:: m ms)))))))))

(claim avvisi-delle (→ (List Capacità) (List Dispiegamento) (List String)))
(define (avvisi-delle cs ds)
  (match cs
    (nil nil)
    ((:: c resto)
     (++ (avviso-da (Capacità.nome c)
                    (mancanti promesso? (Capacità.richiede c) ds)
                    (mancanti mantenuto? (Capacità.richiede c) ds))
         (avvisi-delle resto ds)))))

; Che cosa l'opera, così com'è, non garantisce. Si calcola anche sull'opera come sarebbe dopo un
; cambio: è così che il tempo di fermo si vede prima di causarlo.
(claim avvisi (→ Opera (List String)))
(define (avvisi o) (avvisi-delle (Opera.promette o) (Opera.dove o)))
; §

; §adattatore
; Il repository che ArgoCD legge si può scrivere, ma la sua forma non la si decide: valori di Helm,
; Kustomize, YAML di un altro gruppo. Fra il modello e quel repository sta un ADATTATORE, e da qui
; è opaco: non si dimostra niente di come scrive. Ciò che dichiara sono le sue FACOLTÀ: quali
; aspetti del modello sa esprimere in quel repository, genere per genere.
(data Aspetto
  (l-immagine)
  (le-copie)
  (la-pausa))

(claim nome-dell-aspetto (→ Aspetto String))
(define (nome-dell-aspetto x)
  (match x
    (l-immagine "l'immagine")
    (le-copie "le copie")
    (la-pausa "la pausa")))

(claim stesso-aspetto? (→ Aspetto Aspetto Bool))
(define (stesso-aspetto? x y)
  (match* (x y)
    ((l-immagine l-immagine) true)
    ((le-copie le-copie) true)
    ((la-pausa la-pausa) true)
    ((_ _) false)))

(record Facoltà
  (del-servizio (List Aspetto))
  (del-worker (List Aspetto))
  (del-job (List Aspetto)))

(claim scrivibili (→ Facoltà Genere (List Aspetto)))
(define (scrivibili f g)
  (match g
    (servizio (Facoltà.del-servizio f))
    (worker (Facoltà.del-worker f))
    (job (Facoltà.del-job f))))

; Quali aspetti cambiano fra un dichiarato e l'altro.
(claim con (→ Bool Aspetto (List Aspetto) (List Aspetto)))
(define (con c x xs) (match c (true (:: x xs)) (false xs)))

(claim presenza-toccata (→ Presenza Presenza (List Aspetto)))
(define (presenza-toccata v n)
  (match* (v n)
    (((attive a) (attive b)) (con (not (nat=? a b)) le-copie nil))
    (((in-pausa r) (in-pausa s)) (con (not (same? r s)) la-pausa nil))
    (((attive _) (in-pausa _)) (list la-pausa))
    (((in-pausa _) (attive _)) (list la-pausa le-copie))))

(claim stessa-immagine? (→ Immagine Immagine Bool))
(define (stessa-immagine? x y) (same? (scritta x) (scritta y)))

(claim toccati-stabile (→ Stabile Stabile (List Aspetto)))
(define (toccati-stabile v n)
  (con (not (stessa-immagine? (Stabile.immagine v) (Stabile.immagine n)))
       l-immagine
       (presenza-toccata (Stabile.presenza v) (Stabile.presenza n))))

(claim stessa-pausa? (→ (Maybe String) (Maybe String) Bool))
(define (stessa-pausa? x y)
  (match* (x y)
    ((nothing nothing) true)
    (((just r) (just s)) (same? r s))
    ((_ _) false)))

(claim toccati-a-termine (→ ATermine ATermine (List Aspetto)))
(define (toccati-a-termine v n)
  (con (not (stessa-immagine? (ATermine.immagine v) (ATermine.immagine n)))
       l-immagine
       (con (not (stessa-pausa? (ATermine.pausa v) (ATermine.pausa n))) la-pausa nil)))

(claim toccati (Π ((g Genere)) (→ (Dichiarato g) (Dichiarato g) (List Aspetto))))
(define (toccati g v n)
  (match g
    (servizio (toccati-stabile v n))
    (worker (toccati-stabile v n))
    (job (toccati-a-termine v n))))

(claim fra-gli-aspetti? (→ Aspetto (List Aspetto) Bool))
(define (fra-gli-aspetti? x xs)
  (match xs
    (nil false)
    ((:: y resto) (or (stesso-aspetto? x y) (fra-gli-aspetti? x resto)))))

; Gli aspetti che il cambio tocca e che quell'adattatore non sa scrivere.
(claim fuori-facoltà (Π ((f Facoltà) (g Genere)) (→ (Dichiarato g) (Dichiarato g) (List Aspetto))))
(define (fuori-facoltà f g v n)
  (filter (λ (x) (not (fra-gli-aspetti? x (scrivibili f g)))) (toccati g v n)))

(claim nessuno? (→ (List Aspetto) Bool))
(define (nessuno? xs) (match xs (nil true) ((:: _ _) false)))

(claim esprimibile? (Π ((f Facoltà) (g Genere)) (→ (Dichiarato g) (Dichiarato g) Bool)))
(define (esprimibile? f g v n) (nessuno? (fuori-facoltà f g v n)))

; Una scrittura è ciò che si può chiedere a un adattatore: un cambio ammesso dalle regole, con la
; prova che tocca solo ciò che quell'adattatore sa esprimere. Il tipo ricorda di quale adattatore,
; di quale ambiente e a partire da quale stato si parla.
(record (Scrittura (f Facoltà) (a Ambiente) (g Genere) (vecchio (Dichiarato g)))
  (cambio (Cambio a g))
  (esprimibile (So (esprimibile? f g vecchio (Cambio.nuovo cambio)))))

; Il giudizio su un cambio, a parole: così un rifiuto dice quale regola, o quale aspetto.
(data Giudizio
  (si-può)
  (vietato String)
  (non-esprimibile String))

(claim nomi-degli-aspetti (→ (List Aspetto) String))
(define (nomi-degli-aspetti xs)
  (match xs
    (nil "")
    ((:: x nil) (nome-dell-aspetto x))
    ((:: x resto) (concat (nome-dell-aspetto x) (concat ", " (nomi-degli-aspetti resto))))))

(claim giudizio-su (→ Bool String (List Aspetto) Giudizio))
(define (giudizio-su ammesso perché fuori)
  (match* (ammesso fuori)
    ((false _) (vietato perché))
    ((true nil) si-può)
    ((true (:: x xs)) (non-esprimibile (concat "questo repository non sa dichiarare: "
                                               (nomi-degli-aspetti (:: x xs)))))))

(claim giudica (Π ((f Facoltà) (a Ambiente) (g Genere)) (→ (Dichiarato g) (Dichiarato g) Giudizio)))
(define (giudica f a g v n)
  (giudizio-su (ammesso? a g n) (regola a g) (fuori-facoltà f g v n)))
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
(data Letto : (→ Type Type)
  (letto : (→ A (Letto A)))
  (illeggibile : (→ String (Letto A))))

(claim immagine-letta (→ String (Maybe Immagine) (Letto Immagine)))
(define (immagine-letta testo i)
  (match i
    ((just x) (letto x))
    (nothing (illeggibile (concat "«" (concat testo "» non si può dichiarare: serve un'immagine con una versione vera, non «latest»"))))))

(claim con-presenza (→ (Letto Immagine) Presenza (Letto Stabile)))
(define (con-presenza i p)
  (match i
    ((letto x) (letto (stabile x p)))
    ((illeggibile perché) (illeggibile perché))))

(claim stabile-da (→ Dato (Letto Stabile)))
(define (stabile-da d)
  (match d
    ((coppia (stringa i) (coppia (numero n) nulla)) (con-presenza (immagine-letta i (immagine-da i)) (attive n)))
    ((coppia (stringa i) (coppia (stringa r) nulla)) (con-presenza (immagine-letta i (immagine-da i)) (in-pausa r)))
    (_ (illeggibile "non ha la forma di un dichiarato: servono l'immagine e le copie, o la ragione della pausa"))))

(claim con-pausa (→ (Letto Immagine) (Maybe String) (Letto ATermine)))
(define (con-pausa i p)
  (match i
    ((letto x) (letto (aTermine x p)))
    ((illeggibile perché) (illeggibile perché))))

(claim a-termine-da (→ Dato (Letto ATermine)))
(define (a-termine-da d)
  (match d
    ((coppia (stringa i) nulla) (con-pausa (immagine-letta i (immagine-da i)) nothing))
    ((coppia (stringa i) (coppia (stringa r) nulla)) (con-pausa (immagine-letta i (immagine-da i)) (just r)))
    (_ (illeggibile "non ha la forma del dichiarato di un job: serve l'immagine, e la ragione se è in pausa"))))

(claim dichiarato-da (Π ((g Genere)) (→ Dato (Letto (Dichiarato g)))))
(define (dichiarato-da g d)
  (match g
    (servizio (stabile-da d))
    (worker (stabile-da d))
    (job (a-termine-da d))))

(claim girano-da (→ Dato (Letto Girano)))
(define (girano-da d)
  (match d
    ((coppia (numero n) (coppia (stringa i) nulla)) (letto (girano n i)))
    (_ (illeggibile "non ha la forma di un osservato: servono le copie pronte e l'immagine"))))

(claim esito-da (→ String Esito))
(define (esito-da s)
  (if (same? s "riuscito") riuscito
      (if (same? s "fallito") fallito
          (if (same? s "in corso") in-corso mai-partito))))

(claim corso-da (→ Dato (Letto Corso)))
(define (corso-da d)
  (match d
    ((coppia (stringa e) (coppia (stringa i) nulla)) (letto (corso (esito-da e) i)))
    (_ (illeggibile "non ha la forma dell'osservato di un job: servono l'esito e l'immagine"))))

(claim osservato-da (Π ((g Genere)) (→ Dato (Letto (Osservato g)))))
(define (osservato-da g d)
  (match g
    (servizio (girano-da d))
    (worker (girano-da d))
    (job (corso-da d))))

(claim genere-da (→ String (Letto Genere)))
(define (genere-da s)
  (if (same? s "servizio") (letto servizio)
      (if (same? s "worker") (letto worker)
          (if (same? s "job") (letto job)
              (illeggibile (concat "«" (concat s "» non è un genere: servizio, worker o job")))))))

; Un componente è sincronizzato quando ciò che git dichiara e ciò che al cluster è stato chiesto
; non differiscono in nessun aspetto: è lo stesso confronto che dice che cosa tocca un cambio.
(claim componente-letto (Π ((nome String) (g Genere))
                           (→ (Letto (Dichiarato g)) (Letto (Dichiarato g)) (Letto (Osservato g)) (Letto Componente))))
(define (componente-letto nome g dichiarato chiesto osservato)
  (match* (dichiarato chiesto osservato)
    (((letto d) (letto c) (letto o)) (letto (componente nome g d (nessuno? (toccati g d c)) o)))
    (((illeggibile perché) _ _) (illeggibile (concat nome (concat ", in git: " perché))))
    ((_ (illeggibile perché) _) (illeggibile (concat nome (concat ", sul cluster: " perché))))
    ((_ _ (illeggibile perché)) (illeggibile (concat nome (concat ", osservato: " perché))))))

(claim del-genere (→ String (Letto Genere) Dato Dato Dato (Letto Componente)))
(define (del-genere nome g dichiarato chiesto osservato)
  (match g
    ((illeggibile perché) (illeggibile (concat nome (concat ": " perché))))
    ((letto x) (componente-letto nome x (dichiarato-da x dichiarato) (dichiarato-da x chiesto) (osservato-da x osservato)))))

; Ciò che il guscio chiama: il nome, il genere a parole, e i tre dati.
(claim leggi-componente (→ String String Dato Dato Dato (Letto Componente)))
(define (leggi-componente nome genere dichiarato chiesto osservato)
  (del-genere nome (genere-da genere) dichiarato chiesto osservato))

(claim salute-in-parole (→ Componente String))
(define (salute-in-parole c)
  (match (salute c)
    (allineato "allineato")
    (fermo "fermo")
    (da-sincronizzare "da sincronizzare")
    (in-convergenza "in convergenza")
    (guasto "guasto")))

(claim ambiente-da (→ String Ambiente))
(define (ambiente-da s) (if (same? s "produzione") produzione prova))

(claim in-cluster (→ String String (List Componente) Dispiegamento))
(define (in-cluster cluster ambiente cs) (dispiegamento cluster (ambiente-da ambiente) cs))

(claim promessa-di (→ String (List String) Capacità))
(define (promessa-di nome richiede) (capacità nome richiede))

(claim opera-di (→ String (List Capacità) (List Dispiegamento) Opera))
(define (opera-di nome promette dove) (opera nome promette dove))

; Un adattatore dichiara le sue facoltà a parole: "immagine", "copie", "pausa", genere per genere.
; ponytail: una parola che non è un aspetto viene lasciata cadere in silenzio; dirlo, quando morde.
(claim aspetto-da (→ String (List Aspetto)))
(define (aspetto-da n)
  (if (same? n "immagine") (list l-immagine)
      (if (same? n "copie") (list le-copie)
          (if (same? n "pausa") (list la-pausa) nil))))

(claim aspetti-da (→ (List String) (List Aspetto)))
(define (aspetti-da ns)
  (match ns
    (nil nil)
    ((:: n resto) (++ (aspetto-da n) (aspetti-da resto)))))

(claim facoltà-di (→ (List String) (List String) (List String) Facoltà))
(define (facoltà-di del-servizio del-worker del-job)
  (facoltà (aspetti-da del-servizio) (aspetti-da del-worker) (aspetti-da del-job)))

; Il giudizio su un cambio, a partire dai dati: se il nuovo non si legge (un'immagine «latest»),
; è vietato, e la ragione è quella della lettura.
(claim giudizio-letto (Π ((f Facoltà) (a Ambiente) (g Genere)) (→ (Letto (Dichiarato g)) (Letto (Dichiarato g)) Giudizio)))
(define (giudizio-letto f a g vecchio nuovo)
  (match* (vecchio nuovo)
    (((letto v) (letto n)) (giudica f a g v n))
    ((_ (illeggibile perché)) (vietato perché))
    (((illeggibile perché) _) (vietato (concat "ciò che c'è ora non si legge: " perché)))))

(claim giudizio-del-genere (→ Facoltà Ambiente (Letto Genere) Dato Dato Giudizio))
(define (giudizio-del-genere f a g vecchio nuovo)
  (match g
    ((illeggibile perché) (vietato perché))
    ((letto x) (giudizio-letto f a x (dichiarato-da x vecchio) (dichiarato-da x nuovo)))))

(claim giudica-i-dati (→ Facoltà String String Dato Dato Giudizio))
(define (giudica-i-dati f ambiente genere vecchio nuovo)
  (giudizio-del-genere f (ambiente-da ambiente) (genere-da genere) vecchio nuovo))
; §

; --- un'opera di esempio, e i fatti ---

(claim api-142 Immagine)
(define api-142 (immagine "api" "1.4.2" auto))
(claim cassa-20 Immagine)
(define cassa-20 (immagine "cassa" "2.0" auto))

(claim api-su (→ Presenza Nat Componente))
(define (api-su p pronte) (componente "api" servizio (stabile api-142 p) true (girano pronte "api:1.4.2")))
(claim cassa-su (→ Presenza Nat Componente))
(define (cassa-su p pronte) (componente "cassa" servizio (stabile cassa-20 p) true (girano pronte "cassa:2.0")))

; Un negozio su due cluster di produzione. Promette di «vendere», per cui servono api e cassa.
(claim negozio (→ Presenza Nat Presenza Nat Opera))
(define (negozio cassa-eu pronte-eu cassa-us pronte-us)
  (opera "negozio"
         (list (capacità "vendere" (list "api" "cassa")))
         (list (dispiegamento "prod-eu" produzione (list (api-su (attive 3) 3) (cassa-su cassa-eu pronte-eu)))
               (dispiegamento "prod-us" produzione (list (api-su (attive 3) 3) (cassa-su cassa-us pronte-us))))))

; §fatti
; Un'immagine senza versione, o «latest», non si può dichiarare.
(claim niente-latest (≡ (immagine-da "api:latest") nothing))
(define niente-latest auto)
(claim niente-senza-versione (≡ (immagine-da "api") nothing))
(define niente-senza-versione auto)

; In produzione un servizio non scende sotto due copie…
(claim sotto-il-minimo (≡ (ammesso? produzione servizio (stabile api-142 (attive 1))) false))
(define sotto-il-minimo auto)
; …a meno di dichiarare una pausa, dicendo perché.
(claim con-la-pausa (≡ (ammesso? produzione servizio (stabile api-142 (in-pausa "migrazione del database"))) true))
(define con-la-pausa auto)
(claim non-senza-ragione (≡ (ammesso? produzione servizio (stabile api-142 (in-pausa ""))) false))
(define non-senza-ragione auto)

; Tutto attivo: nessun avviso.
(claim tutto-bene (≡ (avvisi (negozio (attive 2) 2 (attive 2) 2)) nil))
(define tutto-bene auto)
; La cassa in pausa su un cluster solo: l'altro regge, e la promessa tiene.
(claim regge-l-altro (≡ (avvisi (negozio (in-pausa "manutenzione") 0 (attive 2) 2)) nil))
(define regge-l-altro auto)
; In pausa su tutti e due: il cambio è ammesso, ma l'opera avvisa che non si vende più.
(claim tempo-di-fermo
  (≡ (avvisi (negozio (in-pausa "manutenzione") 0 (in-pausa "manutenzione") 0))
     (list "non promette «vendere»: in pausa cassa")))
(define tempo-di-fermo auto)
; Dichiarata attiva ovunque, ma non risponde da nessuna parte: la promessa c'è, e non è mantenuta.
(claim non-risponde
  (≡ (avvisi (negozio (attive 2) 0 (attive 2) 0))
     (list "non mantiene «vendere»: non risponde cassa")))
(define non-risponde auto)
; §

; §adattatori-di-esempio
; Un repository di valori Helm come se ne trovano: si scrivono immagine e copie, la pausa no.
(claim helm-semplice Facoltà)
(define helm-semplice
  (facoltà (list l-immagine le-copie) (list l-immagine le-copie) (list l-immagine)))

; Un repository le cui dichiarazioni sono fatte per questo modello: si scrive tutto.
(claim di-casa Facoltà)
(define di-casa
  (facoltà (list l-immagine le-copie la-pausa) (list l-immagine le-copie la-pausa) (list l-immagine la-pausa)))

; Da tre a quattro copie: lo sanno scrivere tutti e due.
(claim scalare-si-può
  (≡ (giudica helm-semplice produzione servizio (stabile api-142 (attive 3)) (stabile api-142 (attive 4)))
     si-può))
(define scalare-si-può auto)

; La pausa: le regole la ammettono, ma quel repository non ha dove scriverla.
(claim la-pausa-con-helm
  (≡ (giudica helm-semplice produzione servizio
              (stabile api-142 (attive 3)) (stabile api-142 (in-pausa "manutenzione")))
     (non-esprimibile "questo repository non sa dichiarare: la pausa")))
(define la-pausa-con-helm auto)

(claim la-pausa-in-casa
  (≡ (giudica di-casa produzione servizio
              (stabile api-142 (attive 3)) (stabile api-142 (in-pausa "manutenzione")))
     si-può))
(define la-pausa-in-casa auto)

; Sotto il minimo: vietato dalle regole, qualunque sia l'adattatore.
(claim una-copia-sola
  (≡ (giudica di-casa produzione servizio (stabile api-142 (attive 3)) (stabile api-142 (attive 1)))
     (vietato "qui servono almeno 2 copie; per scendere sotto si dichiara una pausa, con la sua ragione")))
(define una-copia-sola auto)
; §

; §fatti-al-confine
(claim tre-copie Dato)
(define tre-copie (coppia (stringa "api:1.4.2") (coppia (numero 3) nulla)))
(claim una-copia Dato)
(define una-copia (coppia (stringa "api:1.4.2") (coppia (numero 1) nulla)))
(claim con-latest Dato)
(define con-latest (coppia (stringa "api:latest") (coppia (numero 3) nulla)))

; «latest» non arriva nemmeno a essere un cambio: il rifiuto dice perché.
(claim latest-dal-mondo
  (≡ (giudica-i-dati di-casa "produzione" "servizio" tre-copie con-latest)
     (vietato "«api:latest» non si può dichiarare: serve un'immagine con una versione vera, non «latest»")))
(define latest-dal-mondo auto)

(claim una-copia-dal-mondo
  (≡ (giudica-i-dati di-casa "produzione" "servizio" tre-copie una-copia)
     (vietato "qui servono almeno 2 copie; per scendere sotto si dichiara una pausa, con la sua ragione")))
(define una-copia-dal-mondo auto)

(claim in-prova-una-copia-va (≡ (giudica-i-dati di-casa "prova" "servizio" tre-copie una-copia) si-può))
(define in-prova-una-copia-va auto)
; §
