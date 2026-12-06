#lang scribble/manual
@(require "common.rkt")

@title[#:tag "decisioni"]{Decisioni}

Nelle botteghe le ricette passavano di mano scritte su fogli sciolti, e
chi le ricopiava aggiungeva a margine perché una certa terra andava
macinata più fine, o perché quella colla non si scaldava. Senza quelle
note la ricetta si eseguiva ancora, ma non si poteva più cambiare con
giudizio.

Questo capitolo raccoglie le note a margine di Scalpello. Ogni decisione
dice il problema, la scelta fatta, le strade lasciate e il loro perché, e
che cosa la scelta costa. Alcune sono @italic{accettate}; altre sono
@italic{provvisorie}, e si riapriranno dopo un mese di lavoro quotidiano,
alla luce degli attriti annotati nel frattempo.

@decision[#:number 1
 #:title "Tasti nativi e leader C-z, senza evil"
 #:status "provvisoria"
 #:context @elem{Arrivando da Neovim il riflesso è installare evil. Ma
   evil ricostruisce Vim dentro Emacs: buona parte della configurazione
   diventa adattare pacchetti a evil, e i tasti di Emacs (che la
   documentazione e i pacchetti danno per scontati) restano estranei.}
 #:choice @elem{Tasti nativi di Emacs più una mappa leader su
   @tt{C-z}, che dentro tmux non serve a sospendere nulla e arriva intatto
   in ogni terminale.}
 #:alternatives @elem{@bold{evil}: è il «rifare Neovim» che non vogliamo.
   @bold{meow}: modale ma pensato per Emacs, ed è il candidato se i tasti
   nativi stancano le mani; andrebbe in un modulo @tt{scalpello-modal}
   facoltativo. @bold{god-mode}: un compromesso, da valutare con meow.}
 #:consequences @elem{Un mese di attrito sui movimenti. In cambio, ogni
   pacchetto funziona come dice la sua documentazione.}]

@decision[#:number 2
 #:title "Un daemon Emacs per sessione tmux"
 #:status "accettata"
 #:context @elem{Primeagen apre un nvim per progetto, dentro la sua
   sessione. Emacs può fare lo stesso (@tt{emacs -nw} per finestra) o
   tenere tutto in un solo processo.}
 #:choice @elem{Ogni sessione ha un daemon con lo stesso nome; la
   finestra @tt{editor} è un @tt{emacsclient -s NOME -t}.}
 #:alternatives @elem{@bold{emacs -nw per finestra}: avvio a ogni apertura
   e buffer persi alla chiusura. @bold{Un daemon unico}: buffer di tutti i
   progetti mescolati, e un errore blocca tutto.}
 #:consequences @elem{Isolamento come in Neovim, persistenza come in Emacs.
   Servirà un comando per elencare e chiudere i daemon (vedi
   @secref["cammino"]).}]

@decision[#:number 3
 #:title "L'arpione si scrive in casa"
 #:status "accettata"
 #:context @elem{Esiste un port di harpoon per Emacs. La funzione però
   è piccola, ed è il primo pezzo dove usare Lisp per davvero.}
 #:choice @elem{@tt{scalpello-harpoon.el}: liste per progetto in un
   file @tt{lisp-data}, menu come testo modificabile, comandi di salto
   generati da una macro.}
 #:alternatives @elem{@bold{harpoon.el}: più funzioni di quante ne
   servano. @bold{Segnalibri di Emacs}: globali, non per progetto, senza
   un ordine.}
 #:consequences @elem{Un centinaio di righe da mantenere, con test. Si
   cambia mentre Emacs gira.}]

@decision[#:number 4
 #:title "Pacchetti da Nix, package.el come riserva"
 #:status "accettata"
 #:context @elem{La configurazione deve arrivare pronta via flake, ma
   anche funzionare clonata in @tt{~/.config/emacs}.}
 #:choice @elem{Il flake mette i pacchetti nel @tt{load-path} con
   @tt{emacs.pkgs.withPackages}. @tt{scalpello-base} se ne accorge e in
   quel caso non usa package.el; altrimenti scarica da GNU ELPA, NonGNU
   ELPA e MELPA con @tt{use-package :ensure}.}
 #:alternatives @elem{@bold{straight.el} o @bold{elpaca}: un terzo
   gestore di versioni accanto a Nix e a package.el. @bold{Solo Nix}: chi
   non usa Nix non potrebbe provarla.}
 #:consequences @elem{Con Nix le versioni sono fissate da @tt{flake.lock};
   senza, sono quelle degli archivi del giorno.}]

@decision[#:number 5
 #:title "Completamento: vertico, orderless, marginalia, consult"
 #:status "accettata"
 #:context "Serve il posto di Telescope: trovare file, buffer, testo."
 #:choice @elem{Pacchetti piccoli che migliorano @tt{completing-read}
   invece di sostituirlo: ogni comando di Emacs ne approfitta.}
 #:alternatives @elem{@bold{helm} e @bold{ivy}: interfacce proprie, più
   pesanti, più lontane da Emacs. @bold{icomplete/fido}: inclusi, ma più
   poveri; da rivalutare se si vuole ridurre i pacchetti.}
 #:consequences "Quattro pacchetti, ciascuno sostituibile da solo."]

@decision[#:number 6
 #:title "LSP con eglot"
 #:status "accettata"
 #:context "lsp-zero in Neovim; in Emacs ci sono eglot e lsp-mode."
 #:choice @elem{eglot, incluso in Emacs dalla 29: si appoggia a
   flymake, xref, eldoc, cioè a ciò che Emacs ha già.  Non per Racket,
   che ha racket-mode (@secref["D10"]).}
 #:alternatives @elem{@bold{lsp-mode}: più funzioni e più interfaccia,
   contro il principio di grafica essenziale.}
 #:consequences @elem{I server LSP vanno nel @tt{PATH}: per i progetti Nix
   li porta envrc dal devShell.}]

@decision[#:number 7
 #:title "Sessionizer in Go"
 #:status "accettata"
 #:context @elem{L'originale è uno script shell. Qui fa una cosa in più
   (le due finestre e il daemon) e deve essere affidabile.}
 #:choice @elem{Un binario Go senza dipendenze; la logica è nella
   funzione pura @tt{Plan}, testata senza tmux.}
 #:alternatives @elem{@bold{shell}: più corto, ma difficile da testare.
   @bold{Racket}: coerente con la documentazione, ma avvio più lento per un
   comando lanciato di continuo.}
 #:consequences @elem{Si compila: con Nix non se ne accorge nessuno; senza,
   basta @tt{go install ./cmd/intonaco-sessionizer}.}]

@decision[#:number 8
 #:title "Documentazione in Scribble"
 #:status "accettata"
 #:context @elem{Il documento deve crescere con il progetto, avere
   rimandi interni e tabelle, e diventare un sito.}
 #:choice @elem{Scribble: è un programma Racket, quindi le parti
   ripetitive (come questa scheda delle decisioni) sono funzioni in
   @tt{doc/common.rkt}.}
 #:alternatives @elem{@bold{Org}: naturale in Emacs, meno adatto a
   strutture riusabili. @bold{Markdown}: niente rimandi né astrazioni.}
 #:consequences @elem{Serve Racket per costruirla: c'è nel devShell, e
   @tt{nix build .#site} la produce.}]

@decision[#:number 9
 #:title "Ocra è la fonte unica dei colori"
 #:status "accettata"
 #:context @elem{Ocra, in bottega, genera già i colori per il sito, Neovim,
   tmux e i terminali. Un tema di Emacs scritto a mano se ne
   allontanerebbe al primo cambiamento.}
 #:choice @elem{Scalpello legge la tavolozza di bottega,
   @tt{bottega-ocra.eld}, con @tt{read}; una tabella in @tt{intonaco-ocra}
   dice quale ruolo colora quale face, sullo stampo di @tt{nvim-groups}.
   Fino a @secref["D28"] un programma Racket la copiava nel repository, e
   il flake controllava che la copia fosse allineata.}
 #:alternatives @elem{@bold{Un tema scritto a mano}: deriva.
   @bold{Generare il tema intero in bottega}: si perderebbe la tabella
   leggibile in Lisp, che è anche un esercizio.}
 #:consequences @elem{Emacs legge un file di bottega all'avvio: bottega
   c'è comunque, perché i pezzi di Scalpello sono scritti in bottega.}]

@decision[#:number 10
 #:title "Racket con racket-mode, non con LSP"
 #:status "accettata"
 #:context @elem{Racket è la lingua di garzoncello (e lo era di bottega,
   fino a @secref["D26"]). Si può
   usare tramite eglot e racket-langserver, oppure con racket-mode.}
 #:choice @elem{racket-mode con @tt{racket-xp-mode}: un prompt vero
   (@key{C-c C-k}), analisi del file mentre si scrive, e gli errori di
   compilazione al loro posto. Gli Scribble in @tt{racket-hash-lang-mode}.}
 #:alternatives @elem{@bold{eglot + racket-langserver}: un server in più
   da installare, e niente prompt.}
 #:consequences @elem{Racket deve essere nel @tt{PATH}: il wrapper del
   flake lo aggiunge in coda, e il devShell del progetto (via envrc)
   può sostituirlo.}]

@decision[#:number 11
 #:title "Le ricette dei progetti sono una tabella Lisp"
 #:status "provvisoria"
 #:context @elem{Ogni progetto della bottega ha i suoi comandi
   ricorrenti, e vanno lanciati dal posto giusto e nell'ambiente giusto.}
 #:choice @elem{@tt{intonaco-bench-workshops}: un progetto si riconosce
   da un file segno, e le sue ricette sono liste. Scalpello le esegue in
   un buffer di compilazione, dentro @tt{nix develop} se serve.}
 #:alternatives @elem{@bold{.dir-locals.el in ogni repo}: scriverebbe
   Emacs nei progetti degli altri. @bold{Un Makefile ovunque}: non tutti
   i progetti lo vogliono. @bold{Solo @tt{project-compile}}: ricorda
   l'ultimo comando, non i comandi.}
 #:consequences @elem{Le ricette di garzoncello e bottega stanno in
   Scalpello: se cambiano là, vanno cambiate qui. Da rivedere se i
   progetti cominceranno a dichiararle loro (per esempio come app del
   flake).}]

@decision[#:number 12
 #:title "Il codice spiega se stesso a chi comincia"
 #:status "accettata"
 #:context @elem{Scalpello è anche il primo Emacs di chi lo usa, e il
   Lisp con cui si convive ogni giorno dopo il Racket di garzoncello.}
 #:choice @elem{Ogni file si apre con «Per chi comincia», che spiega i
   costrutti che vi compaiono; i commenti dicono il perché; il capitolo
   @secref["leggere"] fa da guida.}
 #:alternatives @elem{@bold{Una configurazione letterata in Org}: un
   passaggio in più tra il testo e il codice che gira, e un file unico
   invece di moduli. @bold{Commenti minimi}: più corto, ma solo per chi
   sa già.}
 #:consequences @elem{File più lunghi. I commenti vanno tenuti veri come
   il codice: una revisione guarda anche quelli.}]

@decision[#:number 13
 #:title "Alcuni pezzi si scrivono in bottega, con le loro prove"
 #:status "provvisoria"
 #:context @elem{Scalpello è scritto in Emacs Lisp, che non ha tipi e
   non sa dimostrare niente. Per i pezzi in cui una proprietà conta si
   vuole scrivere in una lingua come Pie, dove le proposizioni sono tipi e
   le prove programmi, senza rinunciare a Curry–Howard.}
 #:choice @elem{Il cuore di un pezzo si scrive in bottega, in
   @tt{core/}, con i suoi teoremi. bottega lo controlla e lo compila in
   Emacs Lisp (@tt{bottega/elisp.rkt}), cancellando soltanto gli argomenti di tipo e i
   teoremi. Il guscio, che agisce su Emacs, resta in Emacs Lisp. Il primo
   pezzo è il cuore dell'arpione.}
 #:alternatives @elem{@bold{Eseguire bottega accanto a Emacs}, in un
   processo Racket interrogato a ogni comando: niente compilatore, ma un
   processo da tenere vivo e un'attesa a ogni tasto. @bold{Scrivere Emacs
   intero in bottega}: gli effetti dovrebbero entrare nella logica, e con
   loro la possibilità di dimostrare.}
 #:consequences @elem{Un file generato nel repository, ricontrollato dal
   flake. La modifica dal vivo si perde per i pezzi portati in bottega, e
   le proprietà sulle stringhe chiedono un'altra rappresentazione.}]

@decision[#:number 14
 #:title "L'SDK fa il lavoro: luoghi con un nome, prove fatte una volta"
 #:status "provvisoria"
 #:context @elem{Il primo strato dell'SDK metteva nel tipo di ogni
   azione la taglia del buffer prima e dopo. Diceva il vero, ma il secondo
   inserimento di un comando chiedeva a chi scriveva un lemma di
   aritmetica: dieci righe di prova per un comando di quattro. Un SDK così
   controlla e non aiuta.}
 #:choice @elem{Chi scrive un comando usa luoghi con un nome e modifiche
   che parlano tutte del buffer osservato; non scrive numeri né prove.
   L'SDK trova i posti, li porta dentro il testo, ordina i ritocchi dal
   fondo verso la testa e controlla che non si pestino, e al guscio
   consegna solo un piano con quella prova. Gli esempi si dimostrano su un
   buffer finto. Dove l'SDK non può fare da sé c'è una porta sola,
   @tt{chosen}, in cui chiede una posizione; e un controllo che fallisce
   deve nominare ciò che non va.}
 #:alternatives @elem{@bold{Tenere le taglie nei tipi di superficie}:
   garanzie più forti a ogni passo, pagate da chi scrive.
   @bold{Togliere i tipi dalla superficie del tutto}: resterebbe Emacs
   Lisp con un'altra sintassi, senza gli esempi dimostrati e senza i
   rifiuti puliti.}
 #:consequences @elem{Alcuni errori si scoprono quando il comando gira
   (manca il segno, due modifiche sullo stesso tratto) e non quando lo si
   scrive: il comando si rifiuta per intero e lo dice. Un comando non può
   ancora guardare il testo.}]

@decision[#:number 15
 #:title "Le applicazioni hanno la forma di Elm, e tutto ciò che passa è un dato"
 #:status "provvisoria"
 #:context @elem{Oltre ai comandi servono programmi con un buffer loro
   (l'elenco delle issue è il primo), che parlano con la rete e aspettano
   risposte. Ogni programma del genere rischia di reinventare lo stesso
   giro, e bottega, che è totale e pura, quel giro non lo può fare.}
 #:choice @elem{Un'applicazione è un modello, dei messaggi, @tt{update}
   e @tt{render} (@tt{affresco/app.bot}). Richieste, schermo e risposte sono
   dati; un guscio solo, in Emacs Lisp, li esegue per tutte. L'SDK è un
   tramite verso ciò che Emacs ha già (minibuffer, messaggi, movimento,
   rete) e non lo rifà. Le richieste portano un'etichetta invece di una
   funzione, così si possono stampare e rifare. Tre funzioni,
   @tt{look}, @tt{press} e @tt{answer}, bastano a guidare un'applicazione da fuori,
   e un mondo finto a dimostrarne le sessioni.}
 #:alternatives @elem{@bold{Componenti annidati}, ognuno con il suo
   piccolo giro: è dove questa forma diventa burocrazia.
   @bold{Modellare anche i buffer in cui si scrive}: quel testo è di
   Emacs, e a ogni tasto si lotterebbe con lui. @bold{Scrivere le
   applicazioni direttamente in Emacs Lisp}: niente sessioni dimostrate,
   e il flusso di lavoro affidato alla disciplina.}
 #:consequences @elem{Ridisegnare vuol dire riscrivere il buffer: basta
   per un elenco, non per migliaia di righe. I vocabolari crescono solo
   quando un'applicazione vera lo chiede; la seconda dirà che cosa è
   davvero comune.}]

@decision[#:number 16
 #:title "Il codice in inglese, il sito in italiano"
 #:status "presa"
 #:context @elem{Scalpello è nato in italiano da cima a fondo: nomi,
   commenti, messaggi. Ma il codice si legge accanto a Emacs, a
   Kubernetes, a bottega stessa, che parlano inglese, e un nome come
   @tt{Promise} o @tt{Service} porta già con sé un significato che va
   rispettato o evitato.}
 #:choice @elem{Tutto ciò che è codice è in inglese: i nomi, i commenti,
   le docstring, i messaggi, le stringhe che il modello produce. Il sito
   e il README restano in italiano, con la voce di garzoncello. Le parole
   del modello sono scelte una volta: @tt{Stack} e @tt{Component},
   @tt{Declared} e @tt{Observed}, @tt{Pledge} per ciò che un'opera
   promette (non @tt{Promise}, che in informatica è già un'altra cosa),
   @tt{Capability} per ciò che un adattatore sa scrivere.}
 #:alternatives @elem{@bold{Tutto in italiano}: bello da leggere qui,
   faticoso appena il codice tocca il mondo. @bold{Tutto in inglese},
   sito compreso: si perderebbe la lingua in cui garzoncello insegna.}
 #:consequences @elem{Chi legge il sito trova nomi inglesi dentro una
   prosa italiana, e ogni capitolo deve dire una volta a che cosa
   corrisponde ciascun nome. Gli esempi didattici scritti nel testo, che
   non sono codice di Scalpello, restano in italiano.}]

@decision[#:number 17
 #:title "Il layout: componenti, geometria in bottega, pittura in Emacs"
 #:status "provvisoria"
 #:context @elem{Ogni applicazione metteva in colonna il suo testo a
   mano, con larghezze scelte a occhio, e non aveva modo di dire che una
   parola è grave senza dire di che colore è. Con i nomi veri che
   arrivano dal mondo le colonne saltavano.}
 #:choice @elem{Tre piani. L'applicazione scrive @emph{componenti}
   (intestazione, nota, tabella con dettagli) fatti di celle con un tono.
   La @emph{geometria} è dell'SDK, in bottega (@tt{affresco/layout.bot}): la
   larghezza di una colonna è quella della sua cella più larga. La
   @emph{pittura} è di Emacs: una tabella da tono a faccia, uguale per
   tutte. Il layout è ortogonale alla forma di Elm: cambia ciò che
   @tt{render} restituisce, non come il modello cambia.}
 #:alternatives @elem{@bold{La geometria in Emacs}, come in un vero CSS:
   si adatterebbe alla finestra, ma il testo nel buffer non sarebbe più
   quello dimostrato nel mondo finto. @bold{Un motore di layout
   generale}: Emacs sa fare bene righe, facce e poco altro, e il
   vocabolario segue quello. @bold{Componenti con uno stato proprio}: è
   la burocrazia che D15 ha già scartato.}
 #:consequences @elem{Le larghezze contano i caratteri, non le colonne
   dello schermo: con caratteri larghi il doppio l'allineamento salta.
   Quale voce è aperta resta nel modello; cederlo a Emacs, come fa con
   il punto, è una scelta ancora da fare.}]

@decision[#:number 18
 #:title "Il giro è di Emacs: si chiede senza aspettare, e si ascolta ciò che Emacs offre"
 #:status "presa"
 #:context @elem{Le applicazioni erano bloccanti: una richiesta era
   eseguita dentro il passo che la emetteva, Emacs restava fermo finché
   kubectl o la rete non rispondevano, e lo stato «sto leggendo» non si
   vedeva mai. Per sapere che cosa era cambiato si poteva solo richiedere
   tutto.}
 #:choice @elem{Due cose, in due piani. Nel piano dell'applicazione: una
   richiesta risponde dopo, con un messaggio; ciò che vive altrove ha un
   tipo che dice a che punto si è; e ciò che si ascolta è un dato,
   funzione del modello. Nel tramite: ogni sorgente è una cosa di Emacs
   (@tt{revert-buffer}, un processo con il suo filtro e la sua sentinella,
   una notifica), e ogni messaggio entra da una porta sola. Scalpello non
   parla con il sistema operativo: passa sempre da Emacs.}
 #:alternatives @elem{@bold{Un timer che rilegge}: è un meccanismo
   costruito sopra, e chiede tutto per sapere poco. @bold{Riconnettersi
   da soli} quando un ascolto cade: un ciclo di tentativi è di nuovo un
   meccanismo; la pagina dice che ciò che mostra è vecchio, e riascoltare
   è di chi guarda, con @key{g}.}
 #:consequences @elem{La pagina delle opere segue i cluster un componente
   alla volta, con un @tt{kubectl} che resta in ascolto, e sente quando
   cambiano i file di ciò che è dichiarato. Limes non ha niente da
   ascoltare, perché Prometheus risponde e basta: gli chiede tutto
   insieme senza aspettarlo, e si rilegge con @key{g}. Una domanda a cui
   Prometheus non risponde mai lascia la pagina in attesa: un tempo
   massimo sarebbe un meccanismo, e non c'è.}]

@decision[#:number 19
 #:title "Tre posti: ciò che Emacs offre, ciò che se ne lavora, l'affresco"
 #:status "presa"
 #:context @elem{Sotto il nome di SDK erano finite tre cose diverse: il
   modello di ciò che Emacs ha, la forma delle applicazioni, e qualche
   attrezzo che Emacs non ha. Mescolate, non si vedeva più quando si
   stava porgendo Emacs e quando lo si stava rifacendo.}
 #:choice @elem{Di Emacs non si butta via niente, come del maiale: se una
   cosa la offre, non la si reinventa. I posti sono tre. @tt{sdk/} è ciò
   che Emacs offre, detto con i tipi: i dati di Lisp, le posizioni, i
   comandi, i tasti. @tt{mestica/} è ciò che Emacs non ha e che va
   composto da quello, come nella bottega il colore già lavorato e
   tenuto pronto nel suo vasetto: il confine, e il tipo per ciò che vive
   altrove. @tt{affresco/} è la forma di un'applicazione e della sua
   pagina, alla maniera di Elm: si dipinge su un muro che c'era già, con
   ciò che la bottega ha pronto. Il layout sta qui, perché è della
   pittura e non del muro.}
 #:alternatives @elem{@bold{Tenere tutto in @tt{sdk/}}: è come si è
   arrivati a contare gli spazi in bottega. @bold{Una libreria per ogni
   cosa nuova}: una mestica si prepara solo quando un colore serve
   davvero, e solo se la terra non lo dà già.}
 #:consequences @elem{Ogni cosa nuova si deve chiedere prima da che parte
   sta: se Emacs la offre va porta da @tt{sdk/}, e solo altrimenti si
   lavora. Il modello delle opere non dipende più dall'affresco. Il
   guscio in Emacs Lisp, che ancora rifà alcune cose di Emacs, si
   riordina con la stessa domanda.}]

@decision[#:number 20
 #:title "Si dimostra com'è fatto il piano, non che il mondo lo esegua"
 #:status "presa"
 #:context @elem{Con i tipi dipendenti è facile lasciar credere troppo:
   che, se un piano è dimostrato, il file comparirà, il cluster si
   allineerà, la risposta arriverà. Non è così, e va detto prima che
   qualcuno lo pensi.}
 #:choice @elem{Bottega dimostra cose sui dati: sui piani, sulle
   richieste, su ciò che un modello fa di una risposta. Ciò che accade nel
   mondo lo fa Emacs, e lo si sa guardando: la risposta torna come
   messaggio, passa dal confine, e il fallimento ha un tipo. Ogni garanzia
   dice il suo grado: dimostrata, controllata mentre gira, provata, fidata
   (@secref["dimostrare"]). I teoremi sul piano comune di @tt{mestica/}
   saranno, come nel vecchio disegno, per ogni storia possibile e quindi per
   ogni risposta del mondo; non sul mondo.}
 #:alternatives @elem{@bold{Modellare il mondo nel tipo}, con assiomi su
   ciò che un processo o un file fanno: sarebbero assiomi, cioè fiducia
   travestita da prova. @bold{Non dirlo}: chi legge «dimostrato» capirebbe
   di più di quello che c'è.}
 #:consequences @elem{Un esempio in un mondo finto si chiama fatto su una
   storia, non garanzia. Una scrittura si rilegge prima del commit, perché
   nessun teorema lo può sostituire. Il guscio e il backend restano
   fidati, e per questo piccoli.}]

@decision[#:number 21
 #:title "Si chiede con un piano, e il seguito è una funzione"
 #:status "presa"
 #:context @elem{Le applicazioni chiedevano al mondo con richieste
   etichettate, e la risposta tornava con l'etichetta; il modello doveva
   ricordarsi che cosa aveva chiesto (le issue tenevano a mente quale si
   stava spostando). Il cambio di un'opera, invece, era una sequenza
   scritta in Emacs Lisp: giudicare, scrivere, rileggere, fare il commit.
   Di nessuna delle due cose si poteva dire niente in bottega.}
 #:choice @elem{Un piano solo, in @tt{mestica/plan.bot}, con cinque
   costruttori: @tt{ret}, @tt{fail}, @tt{ask}, @tt{bind}, @tt{recover}. Il
   seguito di una risposta è una funzione di bottega, che il backend porta
   in Emacs come chiusura (@secref["piano"]). Un'applicazione restituisce
   ordini, dire o seguire un piano; il guscio lo segue chiedendo a Emacs
   soltanto ciò che chiede. Il mondo può rifiutare: una risposta è un dato
   o il motivo, e @key{C-g} nel minibuffer è un rifiuto. Le leggi si
   enunciano sul piano, per ogni risposta.}
 #:alternatives @elem{@bold{Tenere le etichette}: ogni seguito diventa un
   messaggio e un campo del modello, e il piano non si vede da nessuna
   parte. @bold{Seguiti come dati}, un costruttore per ogni «poi»: si
   potrebbero confrontare e mostrare, ma è una lingua nella lingua, e
   le funzioni ci sono già. @bold{Due funzioni che si chiamano a vicenda}
   per seguire il piano: bottega non le ammette, e la forma con le
   continuazioni è anche quella con cui Emacs richiama.}
 #:consequences @elem{Le issue non ricordano più quale si stava
   spostando, e premere @key{s} è un piano solo. I servizi hanno due
   uscite. Il cambio di un'opera è un piano con due teoremi sul commit,
   e scrivendone il test si è trovato un errore vero: disfare dal
   @emph{index} lasciava la scrittura, se il commit falliva dopo
   @tt{git add}; ora si disfa da @tt{HEAD}. Un seguito è una funzione e
   quindi non si stampa: per vedere un piano bisogna seguirlo, contro il
   mondo finto o contro un elenco di risposte.}]

@decision[#:number 22
 #:title "Un agente entra dalla gabbia, e il server è Emacs"
 #:status "presa"
 #:context @elem{Un assistente può lavorare meglio se vede ciò che si vede
   in Emacs e può agire. La strada più corta sarebbe dargli
   @tt{emacsclient -e}: tutto Emacs, e quindi tutto il sistema.}
 #:choice @elem{Le applicazioni si offrono con il Model Context Protocol,
   parlato da Emacs su un socket locale (@secref["agente"]). Gli strumenti
   sono quelli della gabbia: aprire, guardare, premere, rispondere, e
   aspettare che Emacs dipinga. Una per tutte le applicazioni: nessuna ne
   scrive una sua, perché la pagina è già un dato e i suoi tasti hanno un
   nome. Il ponte in Go copia righe e basta.}
 #:alternatives @elem{@bold{@tt{emacsclient -e}}: nessun recinto, e i
   permessi del client non distinguono guardare da cambiare. @bold{Un
   server per applicazione}: ripeterebbe ciò che l'affresco dà già.
   @bold{Un server fuori da Emacs} che parla con il sistema: contro la
   regola che si passa sempre da Emacs.}
 #:consequences @elem{Ciò che un agente cambia passa dai piani e dalle
   regole, come per una persona, e un rifiuto gli arriva come risposta. La
   gabbia ha dovuto crescere un poco: una domanda che vuole testo libero
   (@tt{enter}), @key{C-g} per lasciare una domanda, l'ultima parola mostrata
   solo se è nuova. Una pagina guidata da un agente tiene le sue domande in
   attesa invece di aprire il minibuffer.}]

@decision[#:number 23
 #:title "Certe domande sono soltanto per una persona"
 #:status "presa"
 #:context @elem{Nella gabbia un agente fa ciò che fa una persona, e quindi
   anche rispondere «sì». Per un commit va bene, perché le regole lo
   giudicano comunque; una lettera spedita a nome di qualcuno non si
   riprende.}
 #:choice @elem{Una richiesta @tt{in-person}: come @tt{choose}, ma un agente
   non può rispondere. Il guscio ricorda chi ha avviato ogni piano, anche
   quando la domanda arriva dopo la risposta di un servizio; il piano di un
   agente si ferma lì con il perché, e se la domanda l'ha fatta il piano di
   una persona l'agente non può rispondere al suo posto. L'agente scrive
   bozze; spedisce una persona.}
 #:alternatives @elem{@bold{Togliere il tasto all'agente}: la pagina
   dovrebbe sapere chi la guarda, e sarebbe diversa per i due.
   @bold{Fidarsi}: una lettera non si disfa.}
 #:consequences @elem{Che un agente non risponda è garantito dal guscio,
   non dimostrato: è fidato e provato dai test. Dimostrato è il resto, per
   ogni risposta: senza «send» non si spedisce, e un rifiuto ferma il piano
   prima di spedire.}]

@decision[#:number 24
 #:title "Le richieste a Emacs hanno un tipo, e il guscio le fa una volta"
 #:status "presa"
 #:context @elem{Le applicazioni chiedevano a Emacs con
   @tt{(call servizio argomenti)}: una porta senza tipo. Ogni guscio ci aveva
   messo i suoi servizi, e dentro ai servizi logica vera in Emacs Lisp: i nomi
   della Maildir, il controllo sui destinatari, la lettura del JSON. Il guscio
   della posta era di 321 righe, quello delle opere di 541.}
 #:choice @elem{Le richieste dell'SDK sono ciò che Emacs fa già: file
   (elencare, leggere, scrivere, spostare dentro una radice), un buffer da
   scrivere, un nome nuovo, un programma con i suoi argomenti, una lettera
   letta, composta, spedita, il minibuffer. Ogni risposta si legge in un
   valore con un tipo, una volta, in @tt{sdk/} e @tt{mestica/emacs.bot}. Il
   lavorato sta in @tt{mestica/} (la Maildir); il guscio delle richieste,
   @tt{lisp/scalpello-asking.el}, è uno per tutti. La posta è passata per
   prima: il suo guscio è sceso a 49 righe, di cui 28 di codice, e dice
   soltanto dove stanno le cose.}
 #:alternatives @elem{@bold{Tenere i servizi per nome}, e scriverne meglio
   il Lisp: la fiducia resterebbe sparsa, app per app. @bold{Tutto nei
   tipi}, anche chi può rispondere: un costruttore lo scrive chiunque, e si
   fingerebbe una prova.}
 #:consequences @elem{Le leggi parlano di richieste che significano
   qualcosa: «si rilegge la bozza, e si spedisce quel testo». Le garanzie
   per assenza (niente cancellazioni, niente shell, niente fuori dalla
   radice) valgono per ogni app senza dimostrarle. @tt{call} resta per le
   opere e Limes finché non passano anche loro.}]

@decision[#:number 25
 #:title "Un solo modo di dipingere, nel giro di Emacs"
 #:status "presa"
 #:context @elem{Misurando la posta: una bozza scritta faceva ridipingere
   la pagina sette volte, una lettera vista tre. Ogni passo finiva con un
   disegno, anche quando la pagina era la stessa, e gli eventi dei file
   (gli echi dei nostri spostamenti, i lock di Emacs) erano passi. Si poteva
   correggere app per app; ma il problema sarebbe tornato alla prossima.}
 #:choice @elem{Dopo ogni giro il guscio descrive la pagina, che è un dato;
   se è uguale a quella di prima non è cambiato niente. Se è cambiata la
   dipinge Emacs, quando sta per mostrare il buffer
   (@tt{pre-redisplay-functions}): una volta, quanti che siano i passi, e
   mai per un buffer che nessuno guarda. Un nuovo foglio di stile è una
   ragione per ridipingere, come una nuova pagina. Prima di cercare un tasto
   o di aprire il minibuffer si dipinge subito. All'agente si dice che la
   pagina è cambiata, non che è stata dipinta.}
 #:alternatives @elem{@bold{Raccogliere gli eventi con un timer}: un
   meccanismo nostro sopra Emacs, che indovina quanto aspettare. @bold{Ogni
   app segue gli eventi con cura}: utile, ma non basta a impedire che
   un'altra app ridipinga a vuoto.}
 #:consequences @elem{In un terminale vero, trenta passi che tornano dove
   erano non dipingono niente; trentuno dipingono una volta. Le letture
   provocate dagli eventi restano, e costano: seguire un evento alla volta,
   con ciò che l'evento dice, è il passo che resta per le app.}]

@decision[#:number 26
 #:title "bottega in Emacs Lisp, e nessun file generato"
 #:status "provvisoria"
 #:context @elem{bottega serviva a Scalpello e a nient'altro, ma stava in
   Racket: ogni modulo passava da @tt{racket -l bottega/elisp}, che scriveva
   un file @tt{lisp/scalpello-*-core.el} da versionare, e il flake lo
   rigenerava per vedere che fosse lo stesso. Ventitré file, più di
   dodicimila righe, che nessuno doveva toccare; e un modulo si controllava
   solo fuori dall'editor che lo usa.}
 #:choice @elem{Il nucleo di bottega e il suo backend sono portati in Emacs
   Lisp (nel ramo @tt{toelisp} di bottega), forma per forma: sui ventitré
   moduli i due backend scrivono gli stessi file, byte per byte. I moduli
   diventano file @tt{.bot}, con la stessa sintassi, e ogni file generato
   diventa una riga, @tt{(bottega-require "../core/harpoon.bot"
   scalpello-harpoon-core)}: il kernel controlla il modulo quando il file si
   compila, e la forma diventa le stesse @tt{defun}. Compilato, il file si
   carica senza bottega; non compilato, si controlla la prima volta e si
   tiene ciò che ne esce.}
 #:alternatives @elem{@bold{Tenere Racket}, e i file generati: funziona, ma
   due linguaggi per un pezzo solo, e un passo a mano tra il cartone e il
   muro. @bold{Generare i file con Emacs invece che con Racket}: toglie
   Racket dalla catena, non i file.}
 #:consequences @elem{Racket restava per Ocra e per questo sito; poi solo
   per il sito (@secref["D28"]). Il pacchetto
   di Nix compila i file dei moduli mentre si costruisce: una prova rotta
   ferma il build, alla sua riga. In un clone senza Nix serve bottega
   accanto, o package.el lo prende; la prima partenza controlla ciò che
   carica. In un buffer @tt{.bot} gli errori e i @tt{TODO} arrivano da
   flymake mentre si scrive.}]

@decision[#:number 27
 #:title "Le tavole: un'applicazione è un modulo di bottega"
 #:status "provvisoria"
 #:context @elem{Aggiungere un'applicazione voleva dire toccare sei posti:
   il modulo, il file che lo compila, un guscio in Emacs Lisp con i suoi
   servizi, la mappa dei tasti e la sua prova, l'elenco dell'agente,
   @tt{init.el}. E solo chi lavora su Scalpello poteva farlo. Con bottega in
   Emacs Lisp (D26) Emacs sa controllare un modulo mentre gira.}
 #:choice @elem{Una tavola è una cartella con @tt{tavola.bot}, che
   definisce @tt{tavola}: nome, a che cosa serve, tasto, necessità,
   applicazione (@tt{affresco/tavola.bot}). Soltanto bottega: niente Emacs
   Lisp, quindi niente servizi. Ciò che può chiedere lo decide
   @tt{permitted?} dalle sue necessità, con le sue prove; i conflitti dei
   tasti li trova @tt{affresco/parete.bot}, con la funzione di
   @tt{sdk/keys.bot}; il guscio esegue e rifiuta. Il sistema si regge su
   Emacs, ma una volta costruito ha la sua identità: totale, e fondato
   sulla teoria dei tipi di Martin-Löf.}
 #:alternatives @elem{@bold{Tavole con un loro Emacs Lisp}: più potenti,
   ma ciò che fanno non si potrebbe più dire dalle necessità, e una tavola
   ricevuta andrebbe letta tutta per fidarsene. @bold{Le necessità nei
   tipi dei piani}, un @tt{Cmd} indicizzato da ciò che è permesso: ogni
   piano sarebbe permesso per costruzione, ma va rifatto tutto il piano, e
   un URL calcolato chiede una prova a ogni passo.}
 #:consequences @elem{Le applicazioni di Scalpello sono tutte tavole: le
   issue, Limes e la posta con le richieste con un tipo (D24), le opere con
   le loro @emph{chiamate}, nomi che la tavola dà ai suoi piani
   (@tt{core/stacks-git.bot}): le leggi e le sessioni parlano dei nomi, e
   il guscio segue il piano al posto della chiamata, richiesta per
   richiesta, ciascuna permessa o rifiutata come le altre. Per le opere
   l'SDK ha avuto tre cose: un programma dentro una radice (@tt{run-in}),
   il JSON riscritto (@tt{json-text}), un programma che resta e racconta
   un valore JSON alla volta (@tt{process/json}). La prima tavola,
   @tt{tavole/notes}, è scritta come la scriverebbe chiunque. Una tavola
   nuova si controlla la prima volta che si appende, e poi non più finché
   non cambia.}]

@decision[#:number 28
 #:title "Fuori da Racket, tranne Scribble"
 #:status "provvisoria"
 #:context @elem{Con bottega in Emacs Lisp (D26) e le applicazioni come
   tavole (D27), Racket restava in tre posti: l'implementazione di bottega
   che non si usava più, Ocra (i colori, scritti in Racket e copiati qui da
   un programma Racket) e i due loghi a puntini.}
 #:choice @elem{Tutto in Emacs Lisp, tranne i siti. bottega lascia la sua
   implementazione Racket: i moduli, il libro e i test sono suoi in Emacs
   (@tt{make test}). Ocra diventa @tt{bottega-ocra.el}, con la tavolozza
   come dato, @tt{bottega-ocra.eld}, che Scalpello legge senza copiarla; le
   sue uscite sono quelle di prima, byte per byte. I loghi si disegnano con
   @tt{tools/logo.el}, con il generatore di Racket (MRG32k3a) partito dallo
   stesso seme: gli stessi puntini. Scribble resta, per questo sito e per
   quello di bottega: Racket costruisce le pagine, Emacs controlla e calcola
   ciò che mostrano.}
 #:alternatives @elem{@bold{Rifare i siti, per esempio in org}: possibile,
   ma i siti funzionano, e non è il momento. @bold{Tenere l'implementazione
   Racket accanto}: due nuclei da tenere uguali, per niente.}
 #:consequences @elem{Il pacchetto non ha più bisogno di Racket per
   costruirsi; lo mette nel @tt{PATH} solo per racket-mode, per chi scrive
   in Racket. Il devShell lo tiene, per il sito.}]

@decision[#:number 29
 #:title "Il banco: una shell dove la riga è un termine"
 #:status "provvisoria"
 #:context @elem{Il banco era stato pensato come bottega fatta shell, e si era
   fermato quando al suo prompt furono tolti @tt{bind} e @tt{fmap}: una
   risposta non si poteva più lavorare con le funzioni del linguaggio.}
 #:choice @elem{Il banco è un'applicazione dell'affresco (@tt{core/banco.bot},
   @key{C-z SPC b}). Una riga la controlla il kernel dopo ciò che la sessione
   ha dichiarato; poi, secondo il tipo: le dichiarazioni restano, un piano
   @tt{Cmd A} si segue e la risposta si scrive come termine di @tt{A}, i
   processi (@tt{Proc}) girano, il resto si mostra. Le parole sono quelle di
   @tt{mestica/shell.bot} e di disegno; @tt{(require "k8s.bot")} porta un
   modulo dalla directory in cui si è, tenuto con il suo percorso intero e
   ricontrollato quando cambia: una parola sola, quella di bottega. La sessione è uno script, e
   @tt{bin/banco SCRIPT} lo esegue senza schermo. Al banco Emacs offre una sola
   richiesta sua, @tt{line}: il piano della riga chiede le stesse richieste,
   con lo stesso esecutore e le stesse necessità (@tt{shell}) di ogni
   applicazione. Un agente lo apre solo se la persona ha detto sì
   (@tt{agents}).}
 #:alternatives @elem{@bold{Un prompt che descrive}, senza @tt{bind}: è dove si
   era rotto. @bold{Righe come testo con parole nude}, @tt{git log}: un nome in
   scope e un'opzione si confondono (la scelta S2 del vecchio progetto).}
 #:consequences @elem{La riga si scrive nel minibuffer; l'uscita arriva quando il
   processo finisce; il risultato di una riga non si nomina per le righe dopo,
   solo le dichiarazioni restano. Il JSON si legge con i lettori di
   @tt{mestica/json.bot}, non ancora per tipo.}]

@decision[#:number 30
 #:title "Aprire un'applicazione è un passo del piano"
 #:status "provvisoria"
 #:context @elem{I principi del vecchio disegno chiedevano che un programma
   dell'affresco fosse un passo di una riga del banco, con un valore tipato, e
   un solo @tt{apply}. Aprire una tavola per nome, con un @tt{Datum} come
   risposta, faceva di ogni tavola un mondo.}
 #:choice @elem{@tt{App M Msg R}: un'applicazione dice con che cosa finisce, e
   l'ordine @tt{finish} porta un @tt{R}. @tt{Cmd} è aperto, e
   @tt{affresco/app.bot} gli aggiunge @tt{(open a) : Cmd R}. Un'applicazione
   aperta ha una pagina sua e chiede a nome di chi l'ha aperta; chiusa prima
   di finire, il passo fallisce. Nel mondo finto si apre con lo stesso mondo,
   e i fatti compongono.}
 #:alternatives @elem{@bold{Per nome}, @tt{(open "disegno" dato)}: funziona, ma
   il tipo si perde al confine e la tavola diventa un indirizzo. @bold{Un
   interprete per ogni applicazione}: un eval annidato, che il piano comune non
   vede.}
 #:consequences @elem{Le applicazioni che nessuno aspetta hanno @tt{R = ⊥}. Il
   kernel di bottega ora vede la positività attraverso i tipi che un
   @tt{extend} nomina; resta un suo limite, una @tt{match} su un valore
   calcolato dentro un caso che raffina l'indice, dentro un'altra
   @tt{match}: in @tt{affresco/session.bot} si scrive a parte.}]

@decision[#:number 31
 #:title "Disegno: valori, e un motore"
 #:status "provvisoria"
 #:context @elem{Dagger funzionava perché la pipeline è un programma in un
   linguaggio vero: contenitori e directory sono valori. Una lista di lavori
   non lo è; un'algebra da scrivere a mano è una penitenza; Nix non deve
   affiorare.}
 #:choice @elem{@tt{Container} e @tt{Dir} sono valori (@tt{core/disegno.bot}),
   fatti con @tt{pipe}: @tt{with-tool}, @tt{with-env}, @tt{with-dir},
   @tt{with-new-file}, @tt{with-workdir}, @tt{with-exec}, @tt{dir-of}; una
   directory viene dal repository (@tt{host}), da un pacchetto fissato dal suo
   @tt{flake.lock}, o da un altro contenitore. Niente gira finché un piano non
   la chiede: @tt{realize}, @tt{export}, @tt{passes?}; oppure
   @tt{(open (disegno d))}, che mostra il disegno e finisce con ciò che ha
   fatto. Un'espressione di Nix, sempre la stessa, è il motore: legge il
   disegno in JSON e fa una derivazione per contenitore. Disegno parla al
   mondo solo con le parole di una shell.}
 #:alternatives @elem{@bold{Lavori in lista, con nomi}: un Makefile con i tipi.
   @bold{Nix e un motore di contenitori}: due modi di costruire.}
 #:consequences @elem{Qui la costruzione vera non si è potuta provare: lo store
   ha un busybox con la sola shell, senza @tt{cp} né @tt{mkdir}. È provato che
   Nix fa del disegno la derivazione giusta, che il suo script fa ciò che deve
   (eseguito dalla shell della macchina), che un disegno sbagliato si rifiuta
   prima, e le sessioni nel mondo finto. I servizi, i registri, i segreti del
   vecchio disegno non ci sono ancora.}]

@decision[#:number 32
 #:title "Intonaco: l'Emacs, in un repository suo"
 #:status "provvisoria"
 #:context @elem{Scalpello teneva insieme due cose che cambiano a ritmi diversi:
   l'Emacs come lo si vuole (i colori, la ricerca, i linguaggi, tmux, le
   ricette, i tasti) e il motore scritto in bottega. Chi voleva solo il primo
   doveva prendersi anche bottega, e un guasto nel motore toccava l'editor.}
 #:choice @elem{Il primo è @hyperlink["https://github.com/avit-io/intonaco"]{Intonaco},
   un flake suo: un pacchetto, un overlay, un modulo per home-manager, e un
   test che lo avvia da solo, senza bottega. Scalpello lo prende come input
   (con gli stessi nixpkgs e lo stesso bottega), carica il suo
   @tt{early-init.el} e il suo @tt{init.el}, e poi i propri moduli: aggiunge i
   suoi tasti a @tt{intonaco-leader-map} e l'arpione alla mode line
   (@tt{intonaco-look-segments}). Lo stato resta in
   @tt{$XDG_STATE_HOME/scalpello}.}
 #:alternatives @elem{@bold{Due strati nello stesso repository}: la regola
   «la base non richiede il motore» resterebbe un'abitudine, e la base non si
   installerebbe da sola.}
 #:consequences @elem{Senza Nix i cloni sono tre, uno accanto all'altro. Una
   modifica che tocca un tasto di tutti e due sono due commit. Di bottega,
   Intonaco usa solo la tavolozza di Ocra. Il sito resta qui per ora, anche
   nelle parti che raccontano Intonaco.}]

