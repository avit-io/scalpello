#lang scribble/manual
@(require racket/runtime-path "common.rkt" "elisp.rkt")
@(define-runtime-path jira "../core/jira.bot")
@(define-runtime-path mail "../core/mail.bot")
@(define-runtime-path tavola "../affresco/tavola.bot")
@(define-runtime-path note "../tavole/notes/tavola.bot")
@(define-runtime-path opere "../tavole/stacks/tavola.bot")
@(define-runtime-path stacks-git "../core/stacks-git.bot")
@(define-runtime-path disegno "../core/disegno.bot")
@(define-runtime-path disegno-tavola "../tavole/disegno/tavola.bot")

@title[#:tag "applicazione"]{La prima applicazione}

I colori non si facevano tutti in bottega. L'azzurro oltremare, la lacca,
il cinabro si compravano dallo speziale, lo stesso che vendeva le spezie
e le medicine. Il maestro non lasciava il cavalletto per andarci:
scriveva su un foglio che cosa serviva e mandava il garzone. Il garzone
tornava con un cartoccio, oppure con la notizia che l'azzurro era finito,
e il maestro, saputo questo, decideva che cosa fare. Il lavoro al
cavalletto e le strade della città non si mescolavano mai: in mezzo
c'erano un foglio all'andata e una risposta al ritorno. E il foglio poteva
dire anche il seguito: se l'azzurro è finito, torna; se lo speziale
chiede quanta lacca, rispondi un'oncia, poi passa dal doratore.

Un'applicazione di Scalpello è fatta così. È un programma che ha un
buffer suo, come l'elenco delle issue di questo capitolo, ed è scritta in
@bottega[] sul piano dell'affresco, @tt{affresco/app.bot}. Non esce mai
dalla bottega: quando le serve qualcosa dal mondo scrive un @emph{piano},
che è un dato, e il guscio in Emacs fa da garzone. La forma è quella che
chi conosce Elm chiama la sua architettura, e che qui torna utile per la
stessa ragione: in una lingua totale un programma non può aspettare né
girare in tondo, e allora il giro lo fa qualcun altro.

@section{La forma}

Un'applicazione è un modello, dei messaggi, e tre funzioni. Il
@emph{modello} è ciò che l'applicazione sa in un certo momento. I
@emph{messaggi} sono le cose che possono accadere: un tasto premuto, una
risposta arrivata.

@(excerpt jira "model")

@tt{update} dice come un messaggio cambia il modello, e che cosa
fare dopo. Restituisce un @emph{passo}: il modello nuovo e una lista di
ordini, che sono due: dire una parola, o seguire un piano. Il kernel controlla che ogni messaggio abbia il
suo caso: aggiungerne uno e dimenticare di trattarlo non si può.

@(excerpt jira "update")

@tt{render} dice come il modello appare: uno @emph{schermo}, cioè un
titolo, delle righe, e per ogni riga i tasti che lì valgono, ciascuno con
il messaggio che manda. Il messaggio è un dato scritto nello schermo
stesso, e quindi un tasto mostrato ha sempre chi lo ascolta. Ogni riga ha
anche una chiave, con cui il guscio la riconosce da uno schermo al
successivo e rimette il punto dov'era.

@(excerpt jira "render")

La pagina è scritta con i componenti dell'affresco (@tt{affresco/layout.bot}): una
voce per issue, fatta di celle, e sotto la sua descrizione, che compare
quando la voce è aperta. Non c'è una larghezza: dove va ogni cosa lo
decide l'SDK, e @secref["limes"] racconta come. Allo stesso modo ciò che
arriva dal mondo si legge con i lettori di @tt{mestica/boundary.bot}:
l'applicazione scrive come si riconosce una issue, e @tt{all-of} ne fa il
lettore di un elenco, che o ha la forma giusta per intero o non è un
elenco.

@section{Chiedere e ascoltare}

Un'applicazione non aspetta nessuno. Quando chiede qualcosa al mondo la
risposta arriva dopo, come un messaggio, e nel frattempo la pagina mostra
il modello com'è: per questo ciò che vive altrove sta nel modello con un
tipo che dice a che punto si è, e non con un valore che finge di esserci
sempre (@tt{mestica/remote.bot}: in attesa, non letto, letto, letto ma
vecchio).

E un'applicazione non torna a chiedere per sapere che cosa è cambiato:
@emph{ascolta}. Dichiara, come dato e secondo il modello, ciò che le
interessa, e gli eventi le arrivano come messaggi dalla stessa porta
delle risposte. Si ascolta soltanto ciò che Emacs offre. Il tasto
@key{g}, in ogni buffer che si guarda, è @tt{revert-buffer}: una pagina
che si può rileggere ascolta quello, e non ha un tasto suo. Un processo
che resta vivo e parla, un file che cambia: sono le altre sorgenti, e il
guscio di ogni applicazione dice quali usa.

E il disegno è uno per tutte. La pagina è un dato: se dopo un passo è uguale
a quella di prima non è successo niente, qualunque cosa sia arrivata (l'eco
di un file che abbiamo spostato noi, una lettura che ha trovato lo stesso).
Se è cambiata, la dipinge Emacs quando sta per mostrarla
(@tt{pre-redisplay-functions}): una volta sola, quanti che siano i passi
venuti prima, e per niente finché nessuno la guarda. Prima di cercare un
tasto o di fare una domanda la si dipinge subito, perché i tasti stanno sul
testo. Nessuna applicazione può dipingere troppo, perché nessuna dipinge.

Il giro non è di Scalpello. È quello di Emacs, che chiama quando un tasto
è premuto, quando un processo parla o finisce, quando una risposta
arriva; tutto ciò che accade entra da una porta sola, una cosa alla
volta. Scalpello non parla mai con il sistema operativo: passa sempre da
Emacs.

@section{Che cosa resta a Emacs}

I tasti di una riga stanno sulla riga: ogni riga porta la sua mappa come
proprietà del testo, ed è Emacs a cercare il tasto dov'è il punto, come
fa con i link e i bottoni. I tasti che valgono ovunque sono la mappa del
buffer.

L'SDK non rifà Emacs: gli passa le cose. Ciò che si può chiedere è poco,
e ognuna è un modo di chiedere a Emacs qualcosa che sa già fare.

@headed-table['("Che cosa" "Chi la esegue")
 (list @tt{(say word)} @elem{la riga dei messaggi, con @tt{message}})
 (list @tt{(choose what choices)} @elem{il minibuffer, con @tt{completing-read}: il completamento, e solo le scelte offerte; @key{C-g} è un rifiuto})
 (list @tt{(call service arguments)} @elem{una funzione di Emacs Lisp registrata con quel nome: la rete, un processo, un file. Risponde quando è pronta, con il dato o con il motivo per cui non c'è})]

Le ultime due si chiedono dentro un piano (@secref["piano"]), che dice
anche che cosa fare della risposta: con quale messaggio tornare, che cosa
chiedere dopo, che cosa fare se il mondo rifiuta. Il modello non deve
ricordarsi che cosa aveva chiesto. Gli eventi invece arrivano da soli,
con l'etichetta che l'applicazione ha dato a ciò che ascolta, e
@tt{heard} li trasforma in messaggi. E ci sono
le cose che l'applicazione non chiede nemmeno, perché nel suo buffer
valgono da sé: muoversi con @key{C-n} e @key{C-p}, cercare con
@key{C-s}, chiudere la finestra con @key{q}, dividere lo schermo,
tornare al buffer di prima. I segreti, come un token, restano nel guscio
e nel cuore non entrano.

@section{Il flusso di lavoro, nei tipi}

Una issue passa da uno stato all'altro secondo delle regole, e qui i
tipi dipendenti fanno un lavoro che altrove tocca alla disciplina.

@(excerpt jira "statuses")

Una @tt{Transition} porta con sé la prova di essere ammessa, e la
funzione che scrive la richiesta per il mondo ne vuole una:

@(excerpt jira "move")

Così un passaggio vietato non arriva a essere una richiesta. E premere
@key{s} è un piano solo: chiedere dove, guardare la risposta, e poi
spostare la issue oppure dire perché no.

@(excerpt jira "ask")

Il piano è scritto per intero prima che parta, e il guscio lo segue: la
domanda, il controllo, la richiesta a Jira sono passi di un dato, e
l'applicazione vede soltanto il messaggio con cui il piano finisce. Chi scrive
l'applicazione non dimostra niente nemmeno qui: @tt{legal?} fa il
controllo e, quando riesce, consegna la prova insieme alla risposta.
Quando si preme @key{s} su una issue, poi, la domanda offre soltanto
gli stati a cui si può andare; il controllo sulla risposta resta, perché
il mondo può sempre rispondere altro.

@section{Sessioni come esempi}

Un'applicazione si prova senza Emacs e senza rete. @tt{session} la
avvia, le manda dei messaggi uno dopo l'altro, e a ogni richiesta fa
rispondere un mondo scritto a mano.

@(excerpt jira "world")

Ciò che @tt{session} restituisce è quello che alla fine si vedrebbe: lo
schermo e, dopo un », le parole dette nella riga dei messaggi. Una
sessione intera diventa così un fatto che il kernel controlla.

@(excerpt jira "examples")

Anche i rifiuti si dimostrano.

@(excerpt jira "refusals")

@section{In Emacs, dalla gabbia}

Il guscio, @tt{lisp/scalpello-app.el}, è uno per tutte le applicazioni:
dà loro un buffer, disegna lo schermo, fa dei tasti dei messaggi, segue
i piani. Le issue sono una tavola (@secref["tavole"]): stanno in un file,
@tt{issues.eld}, nella sua radice, e l'applicazione lo legge e lo riscrive
con le richieste dell'SDK; non c'è altro Emacs Lisp. @key{C-z SPC i} apre
l'elenco.

Poiché tutto ciò che passa fra il cuore e il guscio è un dato,
un'applicazione si può guidare anche senza tastiera, con tre funzioni:
@tt{scalpello-app-look} restituisce ciò che si vede, @tt{scalpello-app-press}
preme un tasto su una riga, @tt{scalpello-app-answer} risponde a una
domanda. Chi ha solo queste tre è come un criceto in gabbia: vede lo
schermo così come il cuore l'ha descritto, sa quali tasti valgono su
ogni riga, e non può fare niente che una persona non potrebbe. Se prova
a rispondere uno stato che non è fra le scelte, viene respinto come nel
minibuffer.

@elisp|{
(let ((dir (make-temp-file "issues" t)))
  (copy-file (expand-file-name "tavole/issues/issues.eld" scalpello-tavole--scalpello)
             (expand-file-name "issues.eld" dir))
  (push (list "issues" (cons "issues" dir)) scalpello-tavole-roots)
  (scalpello-tavole-hang)
  (scalpello-tavola-open "issues")
  (mapcar #'cadr (plist-get (scalpello-app-look "*issues*") :rows)))
(nth 2 (car (plist-get (scalpello-app-look "*issues*") :rows)))
(plist-get (scalpello-app-press "s" "AV-1" "*issues*") :question)
(condition-case e (scalpello-app-answer "done" "*issues*") (user-error (cadr e)))
(plist-get (scalpello-app-answer "in progress" "*issues*") :said)
(mapcar #'cadr (plist-get (scalpello-app-press "RET" "AV-2" "*issues*") :rows))
}|

I tasti passano dalla mappa vera del buffer, e quindi anche quelli di
Emacs restano al loro posto: dalla gabbia @key{C-n} scende di una riga
come per chiunque. I test di Scalpello usano queste stesse funzioni per
controllare che una sessione, tasto per tasto, dia in Emacs lo stesso
racconto che @tt{session} dà nel mondo finto.

@section[#:tag "agente"]{Un agente, dalla stessa gabbia}

La gabbia non è solo per i test. @tt{lisp/scalpello-mcp.el} la offre a un
agente, un assistente come Claude, con il Model Context Protocol: è Emacs
stesso a parlarlo, su un socket locale aperto con
@tt{make-network-process}, uno per ogni Emacs, cioè uno per progetto, come
li dà il sessionizer. @tt{scalpello-mcp}, in Go, unisce soltanto l'entrata e
l'uscita dell'agente a quel socket: copia righe, e non sa niente di ciò che
passa.

@headed-table['("Strumento" "Che cosa fa")
 (list @tt{apps} "le applicazioni che si possono aprire, e quelle aperte")
 (list @tt{open} "ne apre una, e la mostra")
 (list @tt{look} "ciò che si vede: righe, tasti di ogni riga, l'ultima parola, la domanda che aspetta")
 (list @tt{press} "un tasto, su una riga; mentre una domanda aspetta vale soltanto C-g, che la lascia")
 (list @tt{answer} "risponde alla domanda, con una delle scelte o, se lo dice, con qualunque testo")
 (list @tt{wait} "aspetta che la pagina cambi: lo dice Emacs quando cambia, nessuno torna a chiedere")]

Non c'è altro: niente @tt{eval}, niente file, niente shell. Un agente può
fare soltanto ciò che potrebbe fare una persona alla tastiera, e quindi ogni
cambio passa dai piani e dalle regole scritti in @bottega[]. Un rifiuto non
è un guasto: torna all'agente come risposta, con le stesse parole che
vedrebbe una persona. Ogni pagina aperta è anche una risorsa,
@tt{scalpello://page/NOME}: chi la sottoscrive viene avvisato quando è
cambiata, come la pagina viene avvisata quando cambia un cluster.

Il primo lavoro provato così è quello delle opere. Sulla pagina delle opere
@key{c} su un componente chiede dove, che cosa (repliche, immagine, pausa),
il valore nuovo mostrando quello di adesso, e poi la conferma; solo con un
«yes» parte il piano del cambio: giudicare, scrivere, rileggere, il commit.
La pagina non si ridipinge da sé: sente git, e poi i cluster quando ArgoCD
li ha portati dove si è dichiarato. Per l'agente è lo stesso giro di una
persona, e lo vede passare con @tt{wait}.

@section[#:tag "posta"]{La posta, e ciò che non si disfa}

La quarta applicazione è la posta (@tt{core/mail.bot}, @key{C-z SPC m}): le
lettere arrivate e le bozze, in una cartella Maildir che un programma
dell'utente (mbsync) tiene allineata con il server, e che Emacs fa girare
quando si rilegge la pagina. Una lettera si apre con @key{RET}, si archivia
con @key{a}, si risponde con @key{r}; una bozza si scrive in un buffer suo
con @key{e}, perché scrivere un testo lungo è di Emacs, e si spedisce con
@key{s}.

La posta è scritta tutta come piani sulle richieste dell'SDK: i file dentro
la radice della posta, il programma che sincronizza, una lettera letta e
composta come la legge e la compone Emacs. La Maildir si lavora in
@tt{mestica/maildir.bot}; la tavola, @tt{tavole/mail}, dice soltanto dove
stanno le cose: la Maildir è una sua radice, le cartelle, l'indirizzo e il
comando che sincronizza sono impostazioni che la persona sceglie.

Qui conta che certe cose non si disfano. Archiviare sposta un file e lo
rilegge dove è andato; nessuna richiesta cancella. Spedire chiede, con una
domanda che soltanto una persona può accettare, a chi va la lettera: un
agente può leggere, archiviare e scrivere bozze, e lì si ferma.

@(excerpt mail "send")

Di questo piano si dimostra, per ogni risposta, che senza un «send» non si
spedisce niente; che, dopo il «send», la bozza si rilegge e se non ha più
i destinatari nominati nella domanda non parte; e che se li ha parte
proprio il testo che è stato riletto e controllato. Che il server consegni,
nessuno lo dimostra.

@(excerpt mail "send-laws")

@section{Che cosa non c'è ancora}

Il Jira è finto: quello vero prenderà il suo posto cambiando le due
funzioni dei servizi, con la rete e i segreti che Emacs ha già, e il
cuore non se ne accorgerà. Un servizio risponde chiamando una di due
funzioni, con il dato o con il motivo per cui non c'è, e quindi può già
rispondere più tardi, quando la rete ha finito. Mancano
ancora il modo di leggere ciò che un servizio vero restituisce (JSON), le
cose che accadono da sole col tempo, e i testi lunghi: per scrivere la
descrizione di una issue l'applicazione dovrà aprire un buffer normale e
riceverne il testo come messaggio, perché un buffer in cui si scrive è
di Emacs.

@section[#:tag "tavole"]{Le tavole}

Un affresco si dipinge sul muro, e resta lì. Una tavola si dipinge in
bottega e si porta dove serve. In Scalpello una @emph{tavola} è
un'applicazione che è un modulo di bottega e nient'altro: una cartella
con un file, @tt{tavola.bot}, che si scrive da sé o si riceve da altri.
Quelle di Scalpello stanno in @tt{tavole/}, quelle di ciascuno in
@tt{~/.config/scalpello/tavole/}; all'avvio Scalpello le appende tutte,
ognuna sotto un tasto dopo @key{C-z SPC}.

Il modulo dice la sua applicazione, come @tt{jira}, e in più che cosa le
serve del mondo:

@(excerpt note "tavola")

Una tavola non ha Emacs Lisp suo: un modulo di bottega non può
raggiungere Emacs, perché @tt{extern} e @tt{builtin} sono soltanto della
libreria. Tutto ciò che fa al mondo è chiedere, con le richieste dei
piani; e ciò che può chiedere si decide in bottega, in
@tt{affresco/tavola.bot}, dalle sue necessità:

@(excerpt tavola "needs")
@(excerpt tavola "permitted")

Il guscio chiede a questa funzione prima di ogni richiesta e di ogni
ascolto, e rifiuta il resto: una tavola che leggesse una radice non
dichiarata si sente dire che non l'ha dichiarata, e la richiesta non
arriva a Emacs. Di ciò che una tavola può chiedere sono dimostrate le
cose che contano, una volta per tutte:

@(excerpt tavola "proved")

Appenderla vuol dire tre cose, e nessuna si decide in Emacs Lisp. Il
kernel controlla il modulo: una tavola con un errore, un @tt{TODO} o una
prova rotta non si appende, e dice la riga. Il suo tasto non deve
scontrarsi con quelli di Scalpello né con quelli delle tavole appese
prima: lo dice @tt{affresco/parete.bot}, con la stessa funzione che
dimostra la mappa dei tasti. Le sue necessità si leggono prima di
aprirla, come i permessi di un'applicazione sul telefono: una radice la
sceglie la persona, la prima volta. Emacs esegue ciò che è deciso qui;
non decide niente.

Una tavola può anche dare un nome a ciò che fa: una @emph{chiamata},
@tt{(call NOME ARGOMENTI)}, il cui significato è un piano della tavola,
fatto di richieste dell'SDK. La pagina delle opere su tutti i cluster
parla di «leggere le opere», «che cosa è dichiarato ora», «scrivere»,
«rileggere», «il commit», «disfare»: le sue leggi e le sue sessioni nel
mondo finto parlano di questi nomi, e che cosa sono sta scritto una volta,
accanto, in @tt{core/stacks-git.bot}:

@(excerpt opere "tavola")
@(excerpt stacks-git "calls")

Il guscio segue il piano al posto della chiamata, e ogni richiesta del
piano passa dalla stessa @tt{permitted?}: una chiamata non è una strada
intorno alle necessità. Le opere leggono e scrivono la loro radice, e
fanno girare @tt{git} dentro di essa (@tt{run-in}) e @tt{kubectl}; il JSON
dei manifest lo legge e lo riscrive Emacs (@tt{parse-json},
@tt{json-text}), una riga per membro, nello stesso ordine; un cluster si
ascolta con un @tt{kubectl} che resta e racconta, un valore JSON alla
volta (@tt{process/json}).

Per scriverne una, @tt{M-x scalpello-tavola-new} la comincia intera,
come quella delle note sotto un altro nome: si controlla e funziona
subito, e si cambia da lì. Nel suo buffer gli errori e i @tt{TODO}
arrivano mentre si scrive; @key{C-c C-c} la riappende e la apre.

@section[#:tag "disegno"]{Il disegno}

Il disegno viene prima del dipinto: sul disegno si decide tutto, e
l'affresco lo segue. Qui il disegno è ciò che un repository costruisce,
scritto come una lista di @emph{lavori}, e costruito con Nix. È
un'applicazione come le altre, appesa su @key{C-z SPC d}: non ha Emacs
Lisp suo e non ha richieste sue. Chiede soltanto ciò che l'SDK offre già,
il testo JSON e un processo, @tt{nix build}.

@(excerpt disegno "disegno")

Un lavoro è un programma con i suoi argomenti, degli strumenti nel
@tt{PATH} e degli ingressi: il repository com'è, o ciò che ha fatto un
lavoro prima di lui. Ogni lavoro diventa una derivazione di Nix, e quindi
gira nella sandbox, senza rete; ciò che fa è un percorso nello store, e lo
stesso lavoro con gli stessi ingressi non si costruisce due volte. Che
cosa un lavoro può usare si sa prima che giri qualcosa: uno strumento è un
percorso già nello store, o un pacchetto di nixpkgs come lo fissa il
@tt{flake.lock} del repository. Non si scarica nient'altro.

Un ingresso viene dal repository o da un lavoro @emph{prima}: così non ci
sono cicli per come è scritto, e l'ordine della lista è un ordine in cui
costruire. Che cosa non va in un disegno lo dice una funzione, e i casi
sono fatti che il kernel controlla:

@(excerpt disegno "well-formed")

Una sola espressione di Nix, sempre la stessa, fa la derivazione di
qualsiasi lavoro dal suo JSON; il lavoro e dove stanno i suoi ingressi
arrivano come argomento, @tt{--argstr}, e nessun testo si cuce dentro il
codice di Nix:

@(excerpt disegno "expression")
@(excerpt disegno "building")

Il modello è fin dove è arrivato ogni lavoro. Dopo ogni risposta un solo
passaggio, nell'ordine del disegno, fa partire ciò che ha pronti i suoi
ingressi, tutto insieme, e fa fallire ciò che aspettava un lavoro fallito:

@(excerpt disegno "settling")

Da dove viene il disegno è anch'esso un piano, @tt{Cmd (List Job)}. La
tavola lo legge dal file @tt{disegno.eld} del repository, che scrive i
valori di sopra come dati di Lisp; chi un disegno ce l'ha già, come
valore, apre la stessa applicazione con @tt{(ret ...)}. E ciò con cui è
finita la dice @tt{outcome}: è ciò che un'altra applicazione, il banco,
leggerà quando aprirà il disegno per averne il risultato.

@(excerpt disegno "app")
@(excerpt disegno "outcome")
@(excerpt disegno-tavola "tavola")

Le sessioni, con un Nix finto scritto in bottega:

@(excerpt disegno "sessions")

E in Emacs, con il Nix vero e un busybox già nello store, la stessa
pagina, a parte gli hash: un test lo verifica.

@section{Esercizi}

@itemlist[#:style 'ordered
  @item{Si aggiunga al flusso uno stato @tt{blocked}, a cui si arriva da
        @tt{in-progress} e da cui si torna a @tt{in-progress}. Quali funzioni
        il kernel chiede di completare? Si scriva la sessione che lo
        mostra.}

  @item{Si aggiunga un tasto @key{c} che mostra, nella riga dei
        messaggi, quante issue ci sono in ogni stato. Serve un messaggio
        nuovo: dove va aggiunto, e che cosa succede se lo si dimentica in
        @tt{update}?}

  @item{Si scriva un terzo mondo finto, il cui @tt{issues.eld} non ha la
        forma di un elenco, e la sessione corrispondente. Che cosa si vede?
        Dove è stato deciso?}

  @item{Dalla gabbia: usando solo @tt{scalpello-app-look},
        @tt{scalpello-app-press} e @tt{scalpello-app-answer}, si porti
        @tt{AV-1} fino a @tt{done}. Quanti tasti servono, e perché non
        meno?}]
