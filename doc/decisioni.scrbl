#lang scribble/manual
@(require "comune.rkt")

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

@decisione[#:numero 1
 #:titolo "Tasti nativi e leader C-z, senza evil"
 #:stato "provvisoria"
 #:contesto @elem{Arrivando da Neovim il riflesso è installare evil. Ma
   evil ricostruisce Vim dentro Emacs: buona parte della configurazione
   diventa adattare pacchetti a evil, e i tasti di Emacs (che la
   documentazione e i pacchetti danno per scontati) restano estranei.}
 #:scelta @elem{Tasti nativi di Emacs più una mappa leader su
   @tt{C-z}, che dentro tmux non serve a sospendere nulla e arriva intatto
   in ogni terminale.}
 #:alternative @elem{@bold{evil}: è il «rifare Neovim» che non vogliamo.
   @bold{meow}: modale ma pensato per Emacs, ed è il candidato se i tasti
   nativi stancano le mani; andrebbe in un modulo @tt{scalpello-modale}
   facoltativo. @bold{god-mode}: un compromesso, da valutare con meow.}
 #:conseguenze @elem{Un mese di attrito sui movimenti. In cambio, ogni
   pacchetto funziona come dice la sua documentazione.}]

@decisione[#:numero 2
 #:titolo "Un daemon Emacs per sessione tmux"
 #:stato "accettata"
 #:contesto @elem{Primeagen apre un nvim per progetto, dentro la sua
   sessione. Emacs può fare lo stesso (@tt{emacs -nw} per finestra) o
   tenere tutto in un solo processo.}
 #:scelta @elem{Ogni sessione ha un daemon con lo stesso nome; la
   finestra @tt{editor} è un @tt{emacsclient -s NOME -t}.}
 #:alternative @elem{@bold{emacs -nw per finestra}: avvio a ogni apertura
   e buffer persi alla chiusura. @bold{Un daemon unico}: buffer di tutti i
   progetti mescolati, e un errore blocca tutto.}
 #:conseguenze @elem{Isolamento come in Neovim, persistenza come in Emacs.
   Servirà un comando per elencare e chiudere i daemon (vedi
   @secref["cammino"]).}]

@decisione[#:numero 3
 #:titolo "L'arpione si scrive in casa"
 #:stato "accettata"
 #:contesto @elem{Esiste un port di harpoon per Emacs. La funzione però
   è piccola, ed è il primo pezzo dove usare Lisp per davvero.}
 #:scelta @elem{@tt{scalpello-arpione.el}: liste per progetto in un
   file @tt{lisp-data}, menu come testo modificabile, comandi di salto
   generati da una macro.}
 #:alternative @elem{@bold{harpoon.el}: più funzioni di quante ne
   servano. @bold{Segnalibri di Emacs}: globali, non per progetto, senza
   un ordine.}
 #:conseguenze @elem{Un centinaio di righe da mantenere, con test. Si
   cambia mentre Emacs gira.}]

@decisione[#:numero 4
 #:titolo "Pacchetti da Nix, package.el come riserva"
 #:stato "accettata"
 #:contesto @elem{La configurazione deve arrivare pronta via flake, ma
   anche funzionare clonata in @tt{~/.config/emacs}.}
 #:scelta @elem{Il flake mette i pacchetti nel @tt{load-path} con
   @tt{emacs.pkgs.withPackages}. @tt{scalpello-nucleo} se ne accorge e in
   quel caso non usa package.el; altrimenti scarica da GNU ELPA, NonGNU
   ELPA e MELPA con @tt{use-package :ensure}.}
 #:alternative @elem{@bold{straight.el} o @bold{elpaca}: un terzo
   gestore di versioni accanto a Nix e a package.el. @bold{Solo Nix}: chi
   non usa Nix non potrebbe provarla.}
 #:conseguenze @elem{Con Nix le versioni sono fissate da @tt{flake.lock};
   senza, sono quelle degli archivi del giorno.}]

@decisione[#:numero 5
 #:titolo "Completamento: vertico, orderless, marginalia, consult"
 #:stato "accettata"
 #:contesto "Serve il posto di Telescope: trovare file, buffer, testo."
 #:scelta @elem{Pacchetti piccoli che migliorano @tt{completing-read}
   invece di sostituirlo: ogni comando di Emacs ne approfitta.}
 #:alternative @elem{@bold{helm} e @bold{ivy}: interfacce proprie, più
   pesanti, più lontane da Emacs. @bold{icomplete/fido}: inclusi, ma più
   poveri; da rivalutare se si vuole ridurre i pacchetti.}
 #:conseguenze "Quattro pacchetti, ciascuno sostituibile da solo."]

@decisione[#:numero 6
 #:titolo "LSP con eglot"
 #:stato "accettata"
 #:contesto "lsp-zero in Neovim; in Emacs ci sono eglot e lsp-mode."
 #:scelta @elem{eglot, incluso in Emacs dalla 29: si appoggia a
   flymake, xref, eldoc, cioè a ciò che Emacs ha già.  Non per Racket,
   che ha racket-mode (@secref["D10"]).}
 #:alternative @elem{@bold{lsp-mode}: più funzioni e più interfaccia,
   contro il principio di grafica essenziale.}
 #:conseguenze @elem{I server LSP vanno nel @tt{PATH}: per i progetti Nix
   li porta envrc dal devShell.}]

@decisione[#:numero 7
 #:titolo "Sessionizer in Go"
 #:stato "accettata"
 #:contesto @elem{L'originale è uno script shell. Qui fa una cosa in più
   (le due finestre e il daemon) e deve essere affidabile.}
 #:scelta @elem{Un binario Go senza dipendenze; la logica è nella
   funzione pura @tt{Piano}, testata senza tmux.}
 #:alternative @elem{@bold{shell}: più corto, ma difficile da testare.
   @bold{Racket}: coerente con la documentazione, ma avvio più lento per un
   comando lanciato di continuo.}
 #:conseguenze @elem{Si compila: con Nix non se ne accorge nessuno; senza,
   basta @tt{go install ./cmd/scalpello-sessionizer}.}]

@decisione[#:numero 8
 #:titolo "Documentazione in Scribble"
 #:stato "accettata"
 #:contesto @elem{Il documento deve crescere con il progetto, avere
   rimandi interni e tabelle, e diventare un sito.}
 #:scelta @elem{Scribble: è un programma Racket, quindi le parti
   ripetitive (come questa scheda delle decisioni) sono funzioni in
   @tt{doc/comune.rkt}.}
 #:alternative @elem{@bold{Org}: naturale in Emacs, meno adatto a
   strutture riusabili. @bold{Markdown}: niente rimandi né astrazioni.}
 #:conseguenze @elem{Serve Racket per costruirla: c'è nel devShell, e
   @tt{nix build .#site} la produce.}]

@decisione[#:numero 9
 #:titolo "Ocra è la fonte unica dei colori"
 #:stato "accettata"
 #:contesto @elem{Ocra, in bottega, genera già i colori per il sito, Neovim,
   tmux e i terminali. Un tema di Emacs scritto a mano se ne
   allontanerebbe al primo cambiamento.}
 #:scelta @elem{@tt{tools/ocra-emacs.rkt} legge la tavolozza da
   @tt{ocra/main.rkt} e la scrive come lista Lisp nel repo; una tabella in
   @tt{scalpello-ocra} dice quale ruolo colora quale face, sullo stampo di
   @tt{nvim-groups}. Il flake controlla che il file sia allineato.}
 #:alternative @elem{@bold{Un tema scritto a mano}: deriva.
   @bold{Generare il tema intero in Racket}: si perderebbe la tabella
   leggibile in Lisp, che è anche un esercizio. @bold{Leggere Ocra a ogni
   avvio}: Emacs dipenderebbe da Racket e da bottega per partire.}
 #:conseguenze @elem{Un file generato nel repo. Quando Ocra avrà
   un'uscita @tt{emacs} sua, @tt{tools/ocra-emacs.rkt} sparisce.}]

@decisione[#:numero 10
 #:titolo "Racket con racket-mode, non con LSP"
 #:stato "accettata"
 #:contesto @elem{Racket è la lingua di garzoncello e di bottega. Si può
   usare tramite eglot e racket-langserver, oppure con racket-mode.}
 #:scelta @elem{racket-mode con @tt{racket-xp-mode}: un prompt vero
   (@tasto{C-c C-k}), analisi del file mentre si scrive, e gli errori di
   compilazione, che per @tt{#lang bottega} sono errori di tipo, al loro
   posto. Gli Scribble in @tt{racket-hash-lang-mode}.}
 #:alternative @elem{@bold{eglot + racket-langserver}: un server in più
   da installare, e niente prompt.}
 #:conseguenze @elem{Racket deve essere nel @tt{PATH}: il wrapper del
   flake lo aggiunge in coda, e il devShell del progetto (via envrc)
   può sostituirlo.}]

@decisione[#:numero 11
 #:titolo "Le ricette dei progetti sono una tabella Lisp"
 #:stato "provvisoria"
 #:contesto @elem{Ogni progetto della bottega ha i suoi comandi
   ricorrenti, e vanno lanciati dal posto giusto e nell'ambiente giusto.}
 #:scelta @elem{@tt{scalpello-banco-botteghe}: un progetto si riconosce
   da un file segno, e le sue ricette sono liste. Il banco le esegue in
   un buffer di compilazione, dentro @tt{nix develop} se serve.}
 #:alternative @elem{@bold{.dir-locals.el in ogni repo}: scriverebbe
   Emacs nei progetti degli altri. @bold{Un Makefile ovunque}: non tutti
   i progetti lo vogliono. @bold{Solo @tt{project-compile}}: ricorda
   l'ultimo comando, non i comandi.}
 #:conseguenze @elem{Le ricette di garzoncello e bottega stanno in
   Scalpello: se cambiano là, vanno cambiate qui. Da rivedere se i
   progetti cominceranno a dichiararle loro (per esempio come app del
   flake).}]

@decisione[#:numero 12
 #:titolo "Il codice spiega se stesso a chi comincia"
 #:stato "accettata"
 #:contesto @elem{Scalpello è anche il primo Emacs di chi lo usa, e il
   Lisp con cui si convive ogni giorno dopo il Racket di garzoncello.}
 #:scelta @elem{Ogni file si apre con «Per chi comincia», che spiega i
   costrutti che vi compaiono; i commenti dicono il perché; il capitolo
   @secref["leggere"] fa da guida.}
 #:alternative @elem{@bold{Una configurazione letterata in Org}: un
   passaggio in più tra il testo e il codice che gira, e un file unico
   invece di moduli. @bold{Commenti minimi}: più corto, ma solo per chi
   sa già.}
 #:conseguenze @elem{File più lunghi. I commenti vanno tenuti veri come
   il codice: una revisione guarda anche quelli.}]

@decisione[#:numero 13
 #:titolo "Alcuni pezzi si scrivono in bottega, con le loro prove"
 #:stato "provvisoria"
 #:contesto @elem{Scalpello è scritto in Emacs Lisp, che non ha tipi e
   non sa dimostrare niente. Per i pezzi in cui una proprietà conta si
   vuole scrivere in una lingua come Pie, dove le proposizioni sono tipi e
   le prove programmi, senza rinunciare a Curry–Howard.}
 #:scelta @elem{Il cuore di un pezzo si scrive in bottega, in
   @tt{cuore/}, con i suoi teoremi. bottega lo controlla e lo compila in
   Emacs Lisp (@tt{bottega/elisp.rkt}, per ora sul ramo
   @tt{verso-emacs}), cancellando soltanto gli argomenti di tipo e i
   teoremi. Il guscio, che agisce su Emacs, resta in Emacs Lisp. Il primo
   pezzo è il cuore dell'arpione.}
 #:alternative @elem{@bold{Eseguire bottega accanto a Emacs}, in un
   processo Racket interrogato a ogni comando: niente compilatore, ma un
   processo da tenere vivo e un'attesa a ogni tasto. @bold{Scrivere Emacs
   intero in bottega}: gli effetti dovrebbero entrare nella logica, e con
   loro la possibilità di dimostrare.}
 #:conseguenze @elem{Un file generato nel repository, ricontrollato dal
   flake. La modifica dal vivo si perde per i pezzi portati in bottega, e
   le proprietà sulle stringhe chiedono un'altra rappresentazione.}]

@decisione[#:numero 14
 #:titolo "L'SDK fa il lavoro: luoghi con un nome, prove fatte una volta"
 #:stato "provvisoria"
 #:contesto @elem{Il primo strato dell'SDK metteva nel tipo di ogni
   azione la taglia del buffer prima e dopo. Diceva il vero, ma il secondo
   inserimento di un comando chiedeva a chi scriveva un lemma di
   aritmetica: dieci righe di prova per un comando di quattro. Un SDK così
   controlla e non aiuta.}
 #:scelta @elem{Chi scrive un comando usa luoghi con un nome e modifiche
   che parlano tutte del buffer osservato; non scrive numeri né prove.
   L'SDK trova i posti, li porta dentro il testo, ordina i ritocchi dal
   fondo verso la testa e controlla che non si pestino, e al guscio
   consegna solo un piano con quella prova. Gli esempi si dimostrano su un
   buffer finto. Dove l'SDK non può fare da sé c'è una porta sola,
   @tt{scelto}, in cui chiede una posizione; e un controllo che fallisce
   deve nominare ciò che non va.}
 #:alternative @elem{@bold{Tenere le taglie nei tipi di superficie}:
   garanzie più forti a ogni passo, pagate da chi scrive.
   @bold{Togliere i tipi dalla superficie del tutto}: resterebbe Emacs
   Lisp con un'altra sintassi, senza gli esempi dimostrati e senza i
   rifiuti puliti.}
 #:conseguenze @elem{Alcuni errori si scoprono quando il comando gira
   (manca il segno, due modifiche sullo stesso tratto) e non quando lo si
   scrive: il comando si rifiuta per intero e lo dice. Un comando non può
   ancora guardare il testo.}]

@decisione[#:numero 15
 #:titolo "Le applicazioni hanno la forma di Elm, e tutto ciò che passa è un dato"
 #:stato "provvisoria"
 #:contesto @elem{Oltre ai comandi servono programmi con un buffer loro
   (l'elenco delle issue è il primo), che parlano con la rete e aspettano
   risposte. Ogni programma del genere rischia di reinventare lo stesso
   giro, e bottega, che è totale e pura, quel giro non lo può fare.}
 #:scelta @elem{Un'applicazione è un modello, dei messaggi, @tt{aggiorna}
   e @tt{mostra} (@tt{emacs/app.rkt}). Richieste, schermo e risposte sono
   dati; un guscio solo, in Emacs Lisp, li esegue per tutte. L'SDK è un
   tramite verso ciò che Emacs ha già (minibuffer, messaggi, movimento,
   rete) e non lo rifà. Le richieste portano un'etichetta invece di una
   funzione, così si possono stampare e rifare. Tre funzioni,
   guarda, premi e rispondi, bastano a guidare un'applicazione da fuori,
   e un mondo finto a dimostrarne le sessioni.}
 #:alternative @elem{@bold{Componenti annidati}, ognuno con il suo
   piccolo giro: è dove questa forma diventa burocrazia.
   @bold{Modellare anche i buffer in cui si scrive}: quel testo è di
   Emacs, e a ogni tasto si lotterebbe con lui. @bold{Scrivere le
   applicazioni direttamente in Emacs Lisp}: niente sessioni dimostrate,
   e il flusso di lavoro affidato alla disciplina.}
 #:conseguenze @elem{Ridisegnare vuol dire riscrivere il buffer: basta
   per un elenco, non per migliaia di righe. I vocabolari crescono solo
   quando un'applicazione vera lo chiede; la seconda dirà che cosa è
   davvero comune.}]
