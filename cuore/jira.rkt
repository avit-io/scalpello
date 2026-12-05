#lang bottega
(require bottega/lib/text "../emacs/posizione.rkt" "../emacs/app.rkt" "../emacs/sessione.rkt")
; Le issue, da Emacs: la prima applicazione scritta sul piano di emacs/app.rkt.
; Un elenco di issue; RET ne apre una, s la sposta in un altro stato, g ricarica.
; Qui non c'è la rete: il guscio offre due servizi, "jira/elenco" e "jira/sposta", e chi li
; risponde (un Jira vero, o uno finto) da qui non si vede.

; §stati
; Gli stati di una issue, e i passaggi che il flusso di lavoro ammette.
(data Stato
  (da-fare)
  (in-corso)
  (in-revisione)
  (fatta))

(claim lecita? (→ Stato Stato Bool))
(define (lecita? da a)
  (match* (da a)
    ((da-fare in-corso) true)
    ((in-corso in-revisione) true)
    ((in-corso da-fare) true)
    ((in-revisione fatta) true)
    ((in-revisione in-corso) true)
    ((_ _) false)))

; Una transizione porta con sé la prova di essere ammessa. Al mondo si può chiedere solo una
; transizione: un passaggio vietato non arriva nemmeno a essere una richiesta.
(record Transizione
  (da Stato)
  (a Stato)
  (ammessa (So (lecita? da a))))

(claim transizione? (→ Stato Stato (Maybe Transizione)))
(define (transizione? da a)
  (decidi (lecita? da a)
          (λ (sì) (just (transizione da a sì)))
          (λ (_) nothing)))
; §

(claim tutti (List Stato))
(define tutti (list da-fare in-corso in-revisione fatta))

(claim prossimi (→ Stato (List Stato)))
(define (prossimi s) (filter (lecita? s) tutti))

(claim nome-di (→ Stato String))
(define (nome-di s)
  (match s
    (da-fare "da fare")
    (in-corso "in corso")
    (in-revisione "in revisione")
    (fatta "fatta")))

(claim cerca-stato (→ String (List Stato) (Maybe Stato)))
(define (cerca-stato nome ss)
  (match ss
    (nil nothing)
    ((:: s resto) (if (same? nome (nome-di s)) (just s) (cerca-stato nome resto)))))

(claim stato-da (→ String (Maybe Stato)))
(define (stato-da nome) (cerca-stato nome tutti))

; --- le issue, e come arrivano dal mondo ---

(record Issue
  (chiave String)
  (titolo String)
  (stato Stato)
  (descrizione String))

; Dal mondo arriva un dato qualunque; diventa una issue solo se ne ha la forma, e uno stato che
; conosciamo. Al confine si controlla: dentro, una Issue è sempre una issue.
(claim con-stato (→ String String String (Maybe Stato) (Maybe Issue)))
(define (con-stato k t d s)
  (match s
    (nothing nothing)
    ((just st) (just (issue k t st d)))))

(claim issue-da (→ Dato (Maybe Issue)))
(define (issue-da d)
  (match d
    ((coppia (stringa k) (coppia (stringa t) (coppia (stringa s) (coppia (stringa descr) nulla))))
     (con-stato k t descr (stato-da s)))
    (_ nothing)))

(claim insieme (→ (Maybe Issue) (Maybe (List Issue)) (Maybe (List Issue))))
(define (insieme i is)
  (match* (i is)
    (((just x) (just xs)) (just (:: x xs)))
    ((_ _) nothing)))

(claim elenco-da (→ Dato (Maybe (List Issue))))
(define (elenco-da d)
  (match d
    (nulla (just nil))
    ((coppia x resto) (insieme (issue-da x) (elenco-da resto)))
    (_ nothing)))

(claim trova (→ String (List Issue) (Maybe Issue)))
(define (trova k is)
  (match is
    (nil nothing)
    ((:: i resto) (if (same? k (Issue.chiave i)) (just i) (trova k resto)))))

; §modello
; Ciò che l'applicazione sa, e ciò che può accadere.
(record Modello
  (elenco (List Issue))
  (aperta (Maybe String))          ; la issue di cui si vede la descrizione
  (spostando (Maybe String)))      ; la issue per cui si è chiesto «in quale stato?»

(data Messaggio
  (arrivate (List Issue))          ; il mondo ha risposto con l'elenco
  (non-capito String)              ; il mondo ha risposto qualcosa che non ha la forma attesa
  (apri String)                    ; RET su una issue
  (sposta String)                  ; s su una issue
  (scelto String)                  ; la risposta a «in quale stato?»
  (spostata String String)         ; il mondo conferma: la issue, lo stato nuovo
  (ricarica))                      ; g
; §

(claim da-elenco (→ Dato Messaggio))
(define (da-elenco d)
  (match (elenco-da d)
    (nothing (non-capito "l'elenco delle issue"))
    ((just is) (arrivate is))))

(claim da-scelta (→ Dato Messaggio))
(define (da-scelta d)
  (match d
    ((stringa s) (scelto s))
    (_ (non-capito "la scelta"))))

(claim da-spostata (→ Dato Messaggio))
(define (da-spostata d)
  (match d
    ((coppia (stringa k) (coppia (stringa s) nulla)) (spostata k s))
    (_ (non-capito "la conferma dello spostamento"))))

(claim dal-mondo (→ String Dato Messaggio))
(define (dal-mondo etichetta d)
  (if (same? etichetta "elenco")
      (da-elenco d)
      (if (same? etichetta "scelta")
          (da-scelta d)
          (if (same? etichetta "spostata")
              (da-spostata d)
              (non-capito etichetta)))))

; --- aggiornare ---

(claim fermo (→ Modello (Passo Modello)))
(define (fermo m) (passo m nil))

(claim dicendo (→ Modello String (Passo Modello)))
(define (dicendo m s) (passo m (list (di s))))

(claim alterna (→ String (Maybe String) (Maybe String)))
(define (alterna k aperta)
  (match aperta
    (nothing (just k))
    ((just j) (if (same? j k) nothing (just k)))))

(claim fra-virgolette (→ Stato String))
(define (fra-virgolette s) (concat "«" (concat (nome-di s) "»")))

; s su una issue: si chiede in quale stato, offrendo solo quelli a cui il flusso permette di andare.
(claim chiedi-dove (→ Modello Issue (List Stato) (Passo Modello)))
(define (chiedi-dove m i dove)
  (match dove
    (nil (dicendo m (concat (Issue.chiave i)
                            (concat " è " (concat (fra-virgolette (Issue.stato i)) ": non si sposta più")))))
    ((:: s resto)
     (passo (modello (Modello.elenco m) (Modello.aperta m) (just (Issue.chiave i)))
            (list (domanda "scelta"
                           (concat "Sposta " (concat (Issue.chiave i) " in"))
                           (map nome-di (:: s resto))))))))

; §sposta
; Al mondo si chiede solo con una Transizione in mano.
(claim chiedi-di-spostare (→ Issue Transizione Richiesta))
(define (chiedi-di-spostare i t)
  (chiama "spostata" "jira/sposta" (list (Issue.chiave i) (nome-di (Transizione.a t)))))

(claim se-ammessa (→ Modello Issue Stato (Maybe Transizione) (Passo Modello)))
(define (se-ammessa m i a t)
  (match t
    (nothing (dicendo m (concat "da " (concat (fra-virgolette (Issue.stato i))
                                              (concat " non si passa a " (fra-virgolette a))))))
    ((just tr) (passo m (list (chiedi-di-spostare i tr))))))
; §

(claim verso (→ Modello Issue String (Maybe Stato) (Passo Modello)))
(define (verso m i nome a)
  (match a
    (nothing (dicendo m (concat "«" (concat nome "» non è uno stato"))))
    ((just st) (se-ammessa m i st (transizione? (Issue.stato i) st)))))

(claim con-la-issue (→ Modello String (Maybe Issue) (Passo Modello)))
(define (con-la-issue m nome i)
  (match i
    (nothing (fermo m))
    ((just x) (verso m x nome (stato-da nome)))))

(claim con-la-scelta (→ Modello String (Maybe String) (Passo Modello)))
(define (con-la-scelta m nome k)
  (match k
    (nothing (fermo m))
    ((just chiave)
     (con-la-issue (modello (Modello.elenco m) (Modello.aperta m) nothing)
                   nome
                   (trova chiave (Modello.elenco m))))))

(claim da-spostare (→ Modello (Maybe Issue) (Passo Modello)))
(define (da-spostare m i)
  (match i
    (nothing (fermo m))
    ((just x) (chiedi-dove m x (prossimi (Issue.stato x))))))

(claim con-lo-stato (→ String Stato Issue Issue))
(define (con-lo-stato k st i)
  (if (same? k (Issue.chiave i))
      (issue (Issue.chiave i) (Issue.titolo i) st (Issue.descrizione i))
      i))

(claim confermata (→ Modello String (Maybe Stato) (Passo Modello)))
(define (confermata m k st)
  (match st
    (nothing (dicendo m "non ho capito lo stato nuovo"))
    ((just s)
     (passo (modello (map (con-lo-stato k s) (Modello.elenco m)) (Modello.aperta m) nothing)
            (list (di (concat k (concat ": ora è " (fra-virgolette s)))))))))

; §aggiorna
(claim aggiorna (→ Modello Messaggio (Passo Modello)))
(define (aggiorna m msg)
  (match msg
    ((arrivate is)    (fermo (modello is (Modello.aperta m) nothing)))
    ((non-capito che) (dicendo m (concat "non ho capito " che)))
    ((apri k)         (fermo (modello (Modello.elenco m) (alterna k (Modello.aperta m)) (Modello.spostando m))))
    ((sposta k)       (da-spostare m (trova k (Modello.elenco m))))
    ((scelto nome)    (con-la-scelta m nome (Modello.spostando m)))
    ((spostata k s)   (confermata m k (stato-da s)))
    (ricarica         (passo m (list (chiama "elenco" "jira/elenco" nil))))))
; §

; --- mostrare ---

(claim riempi (→ String Nat String))            ; s, e spazi fino a n caratteri
(define (riempi s n) (concat s (substring "                    " 0 (∸ n (string-length s)))))

(claim righe-della (→ Issue (Maybe String) (List (Riga Messaggio))))
(define (righe-della i aperta)
  (:: (riga (Issue.chiave i)
            (concat (riempi (Issue.chiave i) 6)
                    (concat (riempi (nome-di (Issue.stato i)) 14) (Issue.titolo i)))
            (list (azione "RET" "apri" (apri (Issue.chiave i)))
                  (azione "s" "sposta" (sposta (Issue.chiave i)))))
      (match aperta
        (nothing nil)
        ((just k) (if (same? k (Issue.chiave i))
                      (list (riga (concat k "/descrizione")
                                  (concat "      " (Issue.descrizione i))
                                  nil))
                      nil)))))

(claim righe-di (→ (List Issue) (Maybe String) (List (Riga Messaggio))))
(define (righe-di is aperta)
  (match is
    (nil nil)
    ((:: i resto) (++ (righe-della i aperta) (righe-di resto aperta)))))

; §mostra
(claim mostra (→ Modello (Schermo Messaggio)))
(define (mostra m)
  (schermo "Le mie issue"
           (righe-di (Modello.elenco m) (Modello.aperta m))
           (list (azione "g" "ricarica" ricarica))))

(claim jira (App Modello Messaggio))
(define jira
  (app (passo (modello nil nothing nothing) (list (chiama "elenco" "jira/elenco" nil)))
       aggiorna
       mostra
       dal-mondo))
; §

; --- un mondo finto, e le sessioni come esempi ---

(claim voce (→ String String String String Dato))
(define (voce k t s d)
  (coppia (stringa k) (coppia (stringa t) (coppia (stringa s) (coppia (stringa d) nulla)))))

(claim tre-issue Dato)
(define tre-issue
  (coppia (voce "AV-1" "Il sito non si costruisce" "da fare" "Manca il flake.lock.")
          (coppia (voce "AV-2" "Il logo è storto" "in corso" "La sfera esce dal blocco.")
                  (coppia (voce "AV-3" "Scrivere il README" "fatta" "Fatto in dicembre.")
                          nulla))))

(claim conferma (→ (List String) (Maybe Dato)))
(define (conferma argomenti)
  (match argomenti
    ((:: k (:: s nil)) (just (coppia (stringa k) (coppia (stringa s) nulla))))
    (_ nothing)))

(claim prima-scelta (→ (List String) (Maybe Dato)))
(define (prima-scelta scelte)
  (match scelte
    (nil nothing)
    ((:: s _) (just (stringa s)))))

; §mondo
; Un Jira finto: ha tre issue, conferma ogni spostamento, e alle domande risponde la prima scelta.
(claim jira-finto Mondo)
(define (jira-finto r)
  (match r
    ((chiama _ servizio argomenti)
     (if (same? servizio "jira/elenco")
         (just tre-issue)
         (if (same? servizio "jira/sposta") (conferma argomenti) nothing)))
    ((domanda _ _ scelte) (prima-scelta scelte))
    ((di _) nothing)))

; Lo stesso, ma alle domande risponde sempre «fatta», che sia fra le scelte o no.
(claim jira-testardo Mondo)
(define (jira-testardo r)
  (match r
    ((domanda _ _ _) (just (stringa "fatta")))
    (_ (jira-finto r))))
; §

; §esempi
; All'avvio l'applicazione chiede l'elenco, e lo mostra.
(claim all-avvio
  (≡ (sessione jira jira-finto nil)
     "Le mie issue\nAV-1  da fare       Il sito non si costruisce\nAV-2  in corso      Il logo è storto\nAV-3  fatta         Scrivere il README"))
(define all-avvio auto)

; RET su una issue ne mostra la descrizione.
(claim aperta-una
  (≡ (sessione jira jira-finto (list (apri "AV-2")))
     "Le mie issue\nAV-1  da fare       Il sito non si costruisce\nAV-2  in corso      Il logo è storto\n      La sfera esce dal blocco.\nAV-3  fatta         Scrivere il README"))
(define aperta-una auto)

; s la sposta: si chiede dove, il mondo conferma, l'elenco cambia e lo si dice.
(claim spostata-una
  (≡ (sessione jira jira-finto (list (sposta "AV-1")))
     "Le mie issue\nAV-1  in corso      Il sito non si costruisce\nAV-2  in corso      Il logo è storto\nAV-3  fatta         Scrivere il README\n» AV-1: ora è «in corso»"))
(define spostata-una auto)
; §

; §rifiuti
; Se la risposta è uno stato a cui non si può andare, al mondo non si chiede niente.
(claim non-si-salta
  (≡ (sessione jira jira-testardo (list (sposta "AV-1")))
     "Le mie issue\nAV-1  da fare       Il sito non si costruisce\nAV-2  in corso      Il logo è storto\nAV-3  fatta         Scrivere il README\n» da «da fare» non si passa a «fatta»"))
(define non-si-salta auto)

; Una issue fatta non offre nessuno stato: non si fa nemmeno la domanda.
(claim fatta-resta-fatta
  (≡ (sessione jira jira-finto (list (sposta "AV-3")))
     "Le mie issue\nAV-1  da fare       Il sito non si costruisce\nAV-2  in corso      Il logo è storto\nAV-3  fatta         Scrivere il README\n» AV-3 è «fatta»: non si sposta più"))
(define fatta-resta-fatta auto)
; §
