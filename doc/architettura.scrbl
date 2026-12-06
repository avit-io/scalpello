#lang scribble/manual
@(require "common.rkt" racket/runtime-path)
@(define-runtime-path strati "strati.svg")
@(define-runtime-path plan "../mestica/plan.bot")
@(define-runtime-path stacks "../core/stacks.bot")

@title[#:tag "architettura"]{Architettura}

Una bottega del Quattrocento non era una stanza sola. C'era la parte che
dava sulla strada, dove si riceveva e si vendeva; c'era il retro, dove si
macinavano i colori e si preparavano le tavole; e c'era il banco, che
stava in mezzo e su cui passava tutto. Ognuno sapeva in quale parte si
faceva che cosa, e per questo in poche braccia si lavorava senza
pestarsi i piedi.

Scalpello ha tre parti di questo genere. Ci sono i processi, cioè tmux e i
daemon di Emacs, che tengono in piedi le sessioni di lavoro; ci sono i
moduli di Lisp che vivono dentro ogni Emacs; e c'è il pacchetto Nix che
consegna gli uni e gli altri. Questo capitolo le percorre in quell'ordine,
dopo uno sguardo da lontano, a come la casa è pensata.

@section[#:tag "strati"]{Gli strati}

Il muro c'era prima dell'affresco. Emacs sta in fondo, ed è l'unico che
tocca il mondo: lancia i processi, legge e scrive i file, chiama gli URL,
sente quando qualcosa cambia. Tutto ciò che sta sopra gli parla, e non
parla mai con il sistema operativo.

@centered{@image[strati #:scale 1.0]}

Da @tt{sdk/} in su la lingua è bottega. @tt{sdk/} dice con i tipi ciò che
Emacs offre: i dati di Lisp, le posizioni, i comandi, i tasti. @tt{mestica/}
è ciò che Emacs non ha e che si lavora da quello, una volta per tutti: il
confine fra i dati del mondo e i valori di un modello, il modo di dire che
cosa si sa di ciò che vive altrove, e il piano comune, cioè passi uniti da
«poi», «se fallisce» e «secondo la risposta», su cui si enunciano teoremi
(@secref["piano"]).

In cima stanno le applicazioni, tutte di un mondo solo, l'affresco: un
modello, dei messaggi, una pagina, e ciò con cui finiscono
(@secref["applicazione"]). Le issue, Limes, le opere sui cluster, la posta,
le note, il banco e disegno hanno ciascuna il suo vocabolario e le sue
necessità; il piano e l'esecutore sono di tutte. Il banco è la shell in cui
ogni riga è un termine: la controlla il kernel, e il piano che ne esce lo
segue lo stesso esecutore delle altre applicazioni (D29). Disegno dice con
valori ciò che si costruisce, e un piano lo ottiene (D31). Un'applicazione
si apre da un'altra come un passo del piano, e chi la apre va avanti con
ciò con cui finisce (D30): così il banco apre disegno, e uno script è il
banco aperto senza schermo.

Bottega non sta nel mondo: è la lingua di tutto ciò che sta sopra Emacs.
Che il banco abbia bisogno del suo kernel mentre si scrive, perché una riga
si controlla quando la si scrive, è un fatto di come gira, non di dove sta:
Emacs lo offre come una richiesta, @tt{line}, accanto alle altre.

@section[#:tag "piano"]{Il piano}

Un piano è il foglio del garzone: che cosa chiedere, in che ordine, e che
cosa fare di ogni risposta. Sta in @tt{mestica/plan.bot}, perché Emacs
esegue una richiesta alla volta e richiama, ma non ha una parola per
«questo, poi quello, a meno che fallisca». È la parola del vecchio
disegno, ridotta a cinque costruttori.

@(excerpt plan "plan")

Il seguito di una risposta è una funzione di bottega: il piano porta con
sé che cosa fare dopo, e nessuno deve ricordarlo per lui. Le altre forme
si scrivono con queste; per esempio guardare la risposta prima di andare
avanti.

@(excerpt plan "guard")

Un piano non parte mai in bottega. In Emacs lo segue
@tt{lisp/scalpello-plan.el}, passo per passo, chiedendo a Emacs soltanto
ciò che il piano chiede; nel mondo finto lo segue @tt{session}. E in
@tt{mestica/plan.bot} lo si segue contro un elenco di risposte, per dire
che cosa ne fa: come finisce, che cosa ha chiesto, in che ordine. Una
risposta è un dato oppure il rifiuto di Emacs, con le sue parole.

@(excerpt plan "run")

Su questo si enunciano le leggi, per @emph{ogni} risposta che il mondo può
dare, rifiuti compresi.

@(excerpt plan "laws")

Le applicazioni chiedono tutto con un piano: leggere le opere e il confine,
spostare una issue. E il cambio di un'opera, che non è una pagina ma un
comando, è un piano anche lui: chiedere che cosa è dichiarato, giudicare,
scrivere, rileggere, e solo allora il commit; se qualcosa fallisce dopo
che si è cominciato a scrivere, si disfa.

@(excerpt stacks "change")

Di questo piano si dimostra il punto che conta, per ogni luogo, ogni
cambio, ogni risposta: se la rilettura non è ciò che si voleva il commit
non viene chiesto, e se lo è viene chiesto per ultimo.

@(excerpt stacks "change-laws")

Ciò che resta fuori va detto con la stessa precisione (@secref["dimostrare"]):
che git scriva davvero il file, che la rilettura legga il disco e non una
copia, che il commit riesca. Ogni nome del piano è una chiamata della
tavola delle opere (@tt{core/stacks-git.bot}): un piano di richieste
dell'SDK, file dentro la radice, il JSON letto e scritto da Emacs, @tt{git}
e @tt{kubectl} come programmi. Le leggi parlano dei nomi; che cosa i nomi
fanno lo provano i test, sul giro intero (@tt{roundtrip/}).

@section{Processi}

Ogni progetto ha la sua sessione di tmux e il suo daemon di Emacs, e i due
hanno lo stesso nome, ricavato dalla cartella del progetto: @tt{avit.io}
diventa @tt{avit_io}, perché tmux non ama i punti. Li crea insieme il
sessionizer, la prima volta che si sceglie il progetto.

@verbatim|{
terminale
└─ server tmux
   ├─ sessione "garzoncello" ───────── daemon Emacs "garzoncello"
   │  ├─ 1:editor  emacsclient -s garzoncello -t .
   │  └─ 2:shell   nella radice del progetto
   ├─ sessione "bottega" ───────────── daemon Emacs "bottega"
   │  ├─ 1:editor
   │  └─ 2:shell
   └─ popup: intonaco-sessionizer     (prefix f  oppure  C-z f)
}|

Da questa forma vengono alcune comodità che non si sono dovute
programmare. Chiudere la finestra @tt{editor} non perde nulla: il daemon
resta vivo con i suoi buffer, e la finestra, quando Emacs esce, ricade su
una shell invece di sparire. Un progetto non vede i buffer degli altri,
come accade con istanze separate di nvim, e l'elenco dei buffer resta
corto. Dentro Emacs @tt{(daemonp)} restituisce il nome del daemon, che è
anche il nome della sessione: il modulo @tt{intonaco-tmux} sa così a chi
parlare senza doverlo chiedere. E il ciclo di vita dei daemon non va
gestito, perché @tt{emacsclient -s NOME -a ''} ne avvia uno da sé quando
manca.

@section{Moduli Lisp}

Scalpello parte da Intonaco
(@hyperlink["https://github.com/avit-io/intonaco"]{github.com/avit-io/intonaco}),
l'Emacs come lo si vuole, in un repository suo (D32). Il suo
@tt{early-init.el} trova Intonaco e ne legge l'@tt{early-init.el}; il suo
@tt{init.el} carica prima l'@tt{init.el} di Intonaco, poi i propri moduli.
Nessuno dei due configura niente: elencano i moduli nell'ordine in cui
vanno caricati e accendono i modi delle librerie. I moduli sono di due
specie.

I moduli di @emph{configurazione} cambiano Emacs nel momento in cui si
caricano: impostano variabili, accendono modi, configurano pacchetti
esterni. In Intonaco sono @tt{base}, @tt{look}, @tt{search}, @tt{code} e
@tt{keys}; in Scalpello @tt{base} (lo stato, bottega) e @tt{keys}, che
aggiunge i suoi tasti alla mappa di Intonaco.

Le @emph{librerie di casa} invece, quando si caricano, si limitano a
definire: funzioni, comandi, modi, ma nessuno di questi viene acceso.
Dipendono solo da Emacs e l'una dall'altra, e hanno i loro test. In
Intonaco sono @tt{ocra}, @tt{tmux} e @tt{bench}; in Scalpello
@tt{harpoon}, e tutto il guscio del motore.

@verbatim|{
Intonaco
  early-init.el   memoria all'avvio, niente barre, intonaco-state-dir
  init.el         ordina i moduli
    ├─ base       impostazioni di base, pacchetti (Nix o package.el)
    ├─ look     ┐
    ├─ search   ├─ configurazione: cambiano Emacs quando si caricano
    ├─ code     ┘
    ├─ ocra     ┐
    ├─ tmux     ├─ librerie di casa: definiscono e basta
    ├─ bench    ┘
    └─ keys       la mappa leader su C-z

Scalpello
  early-init.el   trova Intonaco, tiene lo stato in .../scalpello
  init.el         Intonaco prima, poi il motore
    ├─ base       lo stato, bottega sul load-path
    ├─ harpoon    libreria di casa, con il cuore in bottega
    ├─ commands, mcp, tavole …   il guscio e le applicazioni
    └─ keys       i tasti di Scalpello, nella mappa di Intonaco
}|

Di Intonaco, qui basta sapere che @tt{base} tiene le abitudini e lo stato,
@tt{look} il tema e la riga di stato, @tt{search} il completamento, @tt{code}
i linguaggi, @tt{ocra}, @tt{tmux} e @tt{bench} i colori, il ponte verso tmux e
le ricette. I moduli di Scalpello:

@headed-table['("Modulo" "Di che cosa si occupa" "Che cosa usa")
 (list @tt{base} "lo stato di Scalpello, bottega sul load-path, bottega-mode" @elem{@tt{intonaco-base}})
 (list @tt{harpoon-core} @elem{il cuore dell'arpione, scritto e dimostrato in bottega (@secref["cuore"])} "nulla: è compilato da bottega")
 (list @tt{harpoon} "pochi file per progetto, e i salti" @elem{project.el, @tt{harpoon-core}})
 (list @tt{sdk-…} @elem{ciò che Emacs offre, detto con i tipi di bottega: i dati di Lisp, posizioni, luoghi e modifiche, il buffer finto, i tasti (@secref["comando"])} "nulla: sono compilati da bottega")
 (list @tt{mestica-…} @elem{ciò che Emacs non ha, lavorato da quello: leggere dal mondo un valore del modello, dire a che punto è ciò che vive altrove, il piano (@secref["piano"]), le richieste con il loro tipo, la Maildir} @elem{@tt{sdk-…}})
 (list @tt{affresco-…} @elem{la forma di un'applicazione e della sua pagina: modello e messaggi, ordini e ascolti, componenti, il mondo finto (@secref["applicazione"])} @elem{@tt{sdk-…}, @tt{mestica-…}})
 (list @tt{sdk} "il guscio dell'SDK: osserva il buffer, esegue i ritocchi che il cuore consegna" @elem{@tt{sdk-command}})
 (list @tt{commands} @elem{i comandi scritti sull'SDK (@tt{core/commands.bot}), vestiti da comandi di Emacs} @elem{@tt{sdk}, @tt{commands-core}})
 (list @tt{asking} @elem{il guscio delle richieste dell'SDK: file dentro una radice, processi senza shell, lettere, una cartella da ascoltare; una volta per tutte le applicazioni} @elem{nulla})
 (list @tt{plan} @elem{il guscio del piano: lo segue in Emacs, e chiede ciò che il piano chiede} @elem{@tt{asking}})
 (list @tt{app} @elem{il guscio delle applicazioni: un buffer, i tasti, i piani; guardare e premere (@secref["applicazione"])} @elem{@tt{affresco-app}, @tt{plan}})
 (list @tt{jira} @elem{le issue: i due servizi che l'applicazione chiama (@tt{core/jira.bot})} @elem{@tt{app}, @tt{jira-core}})
 (list @tt{mail} @elem{la posta: dove sta la Maildir, e nient'altro (@secref["posta"])} @elem{@tt{app}, @tt{mail-core}})
 (list @tt{mcp} @elem{le applicazioni offerte a un agente, con il Model Context Protocol: la gabbia e nient'altro (@secref["agente"])} @elem{@tt{app}})
 (list @tt{limes} @elem{Limes, la guardia al confine: le sonde che interrogano Prometheus (@secref["limes"])} @elem{@tt{app}, @tt{limes-core}})
 (list @tt{keys} "i tasti di Scalpello nella mappa leader di Intonaco, i salti dell'arpione" @elem{@tt{intonaco-keys}, i precedenti})]

@subsection{Regole tra i moduli}

Le regole sono poche, e ognuna ha una ragione.

Una libreria non cambia nulla quando la si carica. @tt{(require
'scalpello-harpoon)} definisce funzioni e un modo, ma non lega tasti, non
aggiunge hook, non assegna variabili globali; a questo pensano
@tt{init.el} e i moduli di configurazione. La ragione è che così una
libreria si può caricare da sola, in un Emacs vuoto, e mettere alla prova.

Una libreria dipende solo da Emacs e dalle altre librerie di casa. Se a un
certo punto avesse bisogno di un pacchetto esterno, quel pezzo di codice
andrebbe spostato in un modulo di configurazione.

I tasti globali stanno tutti in @tt{keys}: quello di Intonaco e quello di
Scalpello, che aggiunge alla stessa mappa. Un modulo può dare tasti al
proprio modo, come fa il menu dell'arpione, ma non tocca la mappa che vale
ovunque. Così esiste una sola pagina che dice che cosa fa ogni tasto.

Ciò che si può dire con un dato si dice con un dato: le face di Ocra e le
ricette del banco sono tabelle, e le funzioni che le traducono sono pure.

Ogni file che Emacs scrive ha il suo posto sotto @tt{intonaco-state-dir},
che per Scalpello è @tt{$XDG_STATE_HOME/scalpello},
e ci arriva passando per la funzione @tt{scalpello-state}.

Se un pacchetto manca, Emacs parte comunque. use-package segnala che cosa
non ha trovato e va avanti, le funzioni di casa restano tutte, e se i
colori di Ocra non si caricano il tema ripiega su @tt{modus-vivendi}.

Ciò che parla col mondo esterno passa per una funzione che si può
sostituire. I test mettono al posto di tmux una funzione che annota le
chiamate, e al posto del progetto vero una cartella temporanea.

Ogni file, infine, insegna: comincia con una pagina per chi comincia, e i
suoi commenti dicono il perché.

@subsection{Dove mettere una cosa nuova}

Una funzione piccola, nostra, che non ha bisogno di pacchetti va in una
libreria nuova, con i suoi test. La configurazione di un pacchetto esterno
va in @tt{search}, in @tt{code} o in un modulo di configurazione nuovo.
Un comando che in un progetto si lancia sempre diventa una ricetta del
banco. Un tasto globale va in @tt{keys}. Un colore si cambia nella tabella
@tt{intonaco-ocra-faces}, oppure, se riguarda tutti, in Ocra stessa,
dentro bottega. Ciò che riguarda tmux va nel modulo omonimo o in
@tt{tmux/intonaco.conf}.

@section{Il pacchetto Nix}

Il flake consegna un Emacs già configurato. Come bottega e garzoncello
segue @tt{nixos-26.05} e per ora pensa soltanto a @tt{x86_64-linux}. Da
bottega prende il sorgente, senza valutarne il flake: il suo Emacs Lisp
(il kernel, il backend, Ocra) e la sua libreria.

Il punto delicato è una catena di wrapper. Quando il sessionizer lancia
@tt{emacsclient -a ''} e il daemon non c'è ancora, emacsclient cerca un
programma che si chiami @tt{emacs} nel @tt{PATH} e lo avvia; bisogna che
trovi il nostro, quello che conosce la configurazione, e non un altro
Emacs installato sulla macchina.

@verbatim|{
intonaco-sessionizer   PATH += bin/ di scalpello, fzf
  └─ emacsclient -s NOME -t -a '' .     PATH += bin/ di scalpello
       └─ emacs --daemon=NOME           wrapper: --init-directory=share/scalpello
            │                           PATH += racket (per racket-mode), ripgrep, direnv
            └─ Emacs + pacchetti + grammatiche (emacs.pkgs.withPackages)
}|

@headed-table['("Uscita del flake" "Che cosa contiene")
 (list @tt{packages.default} @elem{Emacs da terminale (@tt{emacs-nox}) configurato, con @tt{tmux/ocra.conf}})
 (list @tt{packages.scalpello-gui} "lo stesso con l'Emacs grafico")
 (list @tt{packages.intonaco-sessionizer} "il solo sessionizer")
 (list @tt{packages.site} "questo sito, nei colori di Ocra")
 (list @tt{overlays.default} "tutto quanto sopra, per NixOS o home-manager")
 (list @tt{checks} "i test di Lisp e di Go, i nuclei controllati dal kernel, il sito")
 (list @tt{devShells.default} "Go, Racket, tmux, fzf e ripgrep, per lavorare sul repository")]

Senza Nix la stessa configurazione funziona clonando il repository in
@tt{~/.config/emacs}. @tt{scalpello-base} se ne accorge, perché i
pacchetti non sono già nel @tt{load-path}, e li scarica con package.el;
bottega, con i colori di Ocra, viene da un suo clone accanto o da git.
Racket non serve: solo racket-mode lo usa, per chi scrive in Racket.

I server LSP e il Racket con le collezioni di un progetto non fanno parte
del pacchetto: li porta il devShell di ciascun progetto, letto da envrc.

@section{Il sessionizer}

Il sessionizer è scritto in Go: un binario senza dipendenze che parte
all'istante. Tutto ciò che decide sta in una funzione pura, @tt{Plan},
che dato lo stato delle cose (siamo dentro tmux? la sessione esiste già?)
restituisce l'elenco dei comandi di tmux da eseguire. La funzione
@tt{main} legge lo stato ed esegue il piano, e non fa altro; i test
provano @tt{Plan} senza bisogno di tmux.

Accanto c'è @tt{scalpello-mcp}, il ponte fra un agente e un Emacs
(@secref["agente"]): un altro binario senza dipendenze, che copia righe fra
l'entrata e l'uscita dell'agente e il socket di quell'Emacs, e nient'altro.

Due variabili d'ambiente regolano il sessionizer. @tt{INTONACO_PROJECTS} elenca le
cartelle che contengono i progetti, separate da due punti, e vale
@tt{~/projects:~/work} se non la si imposta. @tt{INTONACO_EDITOR} è il
comando della finestra @tt{editor}, dove @tt{{session}} viene sostituito
dal nome; se manca è @tt{emacsclient -s {session} -t -a '' .}.
