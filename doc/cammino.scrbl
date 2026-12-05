#lang scribble/manual
@(require "common.rkt")

@title[#:tag "cammino"]{Cammino}

Un attrezzo nuovo non si giudica il giorno in cui esce dalla forgia, ma
dopo che ha lavorato. Questo capitolo dice che cosa è già fatto, che cosa
si aspetta di imparare usandolo, e quali domande restano aperte.

@section{Fase 0 — Le fondamenta}

La prima fase è quella di questo repository. Ci sono i moduli di Lisp,
divisi secondo le regole del capitolo @secref["architettura"], con le
quattro librerie di casa (l'arpione, il ponte verso tmux, il banco e il
tema di Ocra) e i loro test. C'è il sessionizer in Go, anch'esso con i
suoi test, e il frammento di configurazione per tmux. C'è il flake, che
consegna Emacs già pronto e controlla che tutto torni, compreso
l'accordo dei colori con Ocra. E ci sono queste pagine, insieme ai
commenti che in ogni file accompagnano chi comincia.

@section{Fase 1 — Viverci dentro}

Un mese di lavoro quotidiano con Scalpello soltanto. Ogni attrito si
annota appena lo si sente: un tasto scomodo, un comando che manca,
un'attesa di troppo. Le note vanno in un file del repository o in una
segnalazione, e alla fine del mese si rileggono tutte insieme; è con
quelle in mano che si riaprono le decisioni provvisorie.

@section{Fase 2 — Lacune note}

Alcune mancanze sono già visibili, e per ciascuna c'è almeno un'idea di
dove andrebbe il rimedio.


@headed-table['("Lacuna" "Idea" "Dove")
 (list "Daemon orfani" @elem{@tt{scalpello-sessionizer -l} per elencarli e @tt{-k NOME} per chiuderli} "sessionizer")
 (list "Errori dei comandi lanciati in tmux" @elem{leggere l'output del pannello con @tt{capture-pane} in un buffer @tt{compilation-mode}} @tt{tmux})
 (list "Spostarsi tra finestre Emacs e pannelli tmux" "come vim-tmux-navigator, se si usano i pannelli" @tt{tmux})
 (list "Modulo home-manager" @elem{@tt{programs.scalpello.enable} che installa il pacchetto e include il frammento tmux} @tt{flake.nix})
 (list "Compilazione anticipata" "byte e native compile della configurazione nel derivato Nix" @tt{nix/})
 (list "Un Jira vero" @elem{i due servizi con la rete e i segreti di Emacs (@tt{url}, @tt{auth-source}), e leggere il JSON che torna} @elem{@tt{jira}, bottega})
 (list "Il tramite: a Emacs ciò che è di Emacs" @elem{le tabelle a @tt{tabulated-list} o @tt{vtable} invece di spazi contati, le voci che si piegano con i mezzi di Emacs, i tasti per riga come proprietà del testo; senza toccare ciò che le applicazioni scrivono} @tt{app})
 (list "Limes senza aspettare" @elem{le domande a Prometheus con @tt{url-retrieve}, che richiama quando la risposta c'è} @tt{limes})
 (list "Ascoltare ciò che è dichiarato" @elem{il repository delle opere è fatto di file: quando cambia, Emacs lo sa (@tt{filenotify})} @tt{stacks})
 (list "Cambiare dalla pagina delle opere" @elem{i tasti per dichiarare un cambio: il giudizio del modello, la conferma, il commit; e un obiettivo per servizio in Limes} @elem{@tt{stacks}, @tt{limes}})
 (list "L'allineamento, dimostrato" @elem{la larghezza di una colonna non è mai minore di una sua cella: la parte del layout che è fatta di numeri} @tt{sdk/})
 (list "Testi lunghi in un'applicazione" @elem{aprire un buffer normale per scrivere, e riceverne il testo come messaggio} @tt{app})
 (list "Vedere i buchi in Emacs" @elem{un @tt{bottega-mode}: controllare il modulo e leggere l'obiettivo di un @tt{TODO} senza uscire dal buffer} @tt{code})
 (list "Comandi che guardano il testo" @elem{una vista che porta anche il testo della riga o della regione, per «duplica la riga» e simili} @tt{sdk/})
 (list "Il punto, dopo un comando" @elem{dire dove lasciare il punto, e mostrarlo nel buffer finto} @tt{sdk/})
 (list "Ocra per Emacs in bottega" @elem{un'uscita @tt{emacs} in @tt{ocra/main.rkt}, al posto di @tt{tools/ocra-emacs.rkt}} "bottega")
 (list "I colori del terminale" @elem{le 16 tinte ANSI di Ocra per @tt{ansi-color} e i buffer di compilazione} @tt{ocra})
 (list "Le ricette dichiarate dai progetti" @elem{leggere le @tt{apps} del flake di un progetto come ricette} @tt{bench})
 (list "Seguire garzoncello" @elem{dal quaderno, aprire il capitolo di garzoncello che si sta studiando} @tt{bench})]

@section{Domande aperte}

E ci sono domande che è presto per decidere.


@itemlist[
 @item{Modale o no? Dopo la fase 1: restare sui tasti nativi o provare
       meow (@secref["D1"]).}
 @item{Il menu dell'arpione deve mostrare anche i posti vuoti, come
       harpoon?}
 @item{Il quaderno di bottega dovrebbe richiedere le librerie più usate
       (@tt{bottega/lib/paths}…) già nella prima riga?}
 @item{Ha senso un daemon anche per la finestra @tt{shell}, cioè
       @tt{eshell} o @tt{vterm} al posto della shell di tmux? Per ora no:
       tmux gestisce, Emacs scrive.}
]
