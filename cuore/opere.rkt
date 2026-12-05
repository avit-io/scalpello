#lang bottega
(require bottega/lib/text "../emacs/posizione.rkt")
; Il modello di ciò che gira sui cluster. È una proposta da discutere: per ora ci sono solo i tipi
; e le regole, non l'applicazione che li mostra, e niente di qui è ancora compilato per Emacs.
;
; Le parole. Un'OPERA è ciò che si consegna intero: quello che ArgoCD chiama Application, e che su
; Kubernetes si riconosce dall'etichetta app.kubernetes.io/part-of. Un'opera è fatta di COMPONENTI,
; e ogni componente ha un GENERE, che dice che cosa vuol dire per lui «stare bene»:
;
;   servizio   gira sempre e risponde a qualcuno
;   worker     gira sempre e lavora per conto suo (consuma una coda, per esempio)
;   job        parte, finisce, e conta com'è finito
;
; Così «servizio» torna a voler dire una cosa precisa, e non «qualunque cosa giri».

; §generi
(data Genere
  (servizio)
  (worker)
  (job))

; Ciò che si desidera da chi gira sempre: quante copie, e di quale immagine.
(record Stabile
  (repliche Nat)
  (immagine String))

; Ciò che si desidera da chi parte e finisce: quale immagine, e se per ora è sospeso.
(record ATermine
  (immagine String)
  (sospeso Bool))

; Il desiderato dipende dal genere: di un job non si possono nemmeno scrivere le repliche.
(claim Desiderato (→ Genere Type))
(define (Desiderato g)
  (match g
    (servizio Stabile)
    (worker Stabile)
    (job ATermine)))
; §

; §osservato
; Ciò che si osserva è un'altra cosa, e ha un altro tipo: non si può scrivere dove serve un desiderato.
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
  (desiderato (Desiderato genere))
  (osservato (Osservato genere)))
; §

; §salute
; La distanza fra ciò che si vuole e ciò che c'è, detta in una parola.
(data Salute
  (allineato)
  (in-convergenza)
  (guasto))

(claim salute-stabile (→ Stabile Girano Salute))
(define (salute-stabile d o)
  (if (and (nat=? (Stabile.repliche d) (Girano.pronte o))
           (same? (Stabile.immagine d) (Girano.immagine o)))
      allineato
      in-convergenza))

(claim salute-a-termine (→ ATermine Corso Salute))
(define (salute-a-termine d o)
  (match (Corso.esito o)
    (fallito guasto)
    (in-corso in-convergenza)
    (riuscito (if (same? (ATermine.immagine d) (Corso.immagine o)) allineato in-convergenza))
    (mai-partito (if (ATermine.sospeso d) allineato in-convergenza))))

(claim salute (Π ((g Genere)) (→ (Desiderato g) (Osservato g) Salute)))
(define (salute g d o)
  (match g
    (servizio (salute-stabile d o))
    (worker (salute-stabile d o))
    (job (salute-a-termine d o))))
; §

; §regole
; Un cluster ha un ambiente, e le regole dipendono da quello e dal genere. La prima regola è la
; ragione per cui servizio e worker sono due parole: un servizio risponde a qualcuno, e in
; produzione non può scendere a zero copie; un worker sì, se non ha niente da fare.
(data Ambiente
  (produzione)
  (prova))

(claim ammesso? (Π ((a Ambiente) (g Genere)) (→ (Desiderato g) Bool)))
(define (ammesso? a g d)
  (match* (a g)
    ((produzione servizio) (≤? 1 (Stabile.repliche d)))
    ((_ _) true)))

; Un cambio è un desiderato nuovo con la prova che le regole lo ammettono. Al cluster si può
; chiedere solo un cambio: uno stato vietato non arriva a essere una richiesta.
(record (Cambio (a Ambiente) (g Genere))
  (nuovo (Desiderato g))
  (ammesso (So (ammesso? a g nuovo))))

(claim cambio? (Π ((a Ambiente) (g Genere) (d (Desiderato g))) (Maybe (Cambio a g))))
(define (cambio? a g d)
  (decidi (ammesso? a g d)
          (λ (sì) (just (cambio d sì)))
          (λ (_) nothing)))
; §

; §opere
; Un'opera vive su più cluster, e su ognuno ha i suoi componenti: è la vista federata.
(record Dispiegamento
  (cluster String)
  (ambiente Ambiente)
  (componenti (List Componente)))

(record Opera
  (nome String)
  (dove (List Dispiegamento)))
; §

; §fatti
(claim un-servizio-in-produzione-non-va-a-zero
  (≡ (ammesso? produzione servizio (stabile 0 "api:1.4.2")) false))
(define un-servizio-in-produzione-non-va-a-zero auto)

(claim un-worker-sì (≡ (ammesso? produzione worker (stabile 0 "code:0.9")) true))
(define un-worker-sì auto)

(claim in-prova-tutto (≡ (ammesso? prova servizio (stabile 0 "api:1.4.2")) true))
(define in-prova-tutto auto)

(claim due-su-cinque (≡ (salute servizio (stabile 5 "api:1.4.2") (girano 2 "api:1.4.2")) in-convergenza))
(define due-su-cinque auto)

(claim un-job-fallito-è-un-guasto
  (≡ (salute job (aTermine "migra:0.3" false) (corso fallito "migra:0.3")) guasto))
(define un-job-fallito-è-un-guasto auto)
; §
