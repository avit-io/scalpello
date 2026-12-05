#lang scribble/manual
@; Il sito: nix build .#site. Gli esempi di Emacs Lisp sono valutati mentre si costruisce (elisp.rkt).
@(require "common.rkt")

@title{Scalpello}

@(logo)

Nelle botteghe gli attrezzi non si compravano finiti. Lo scalpellino
batteva alla forgia le punte dei suoi ferri, le temprava, le riaffilava
sulla pietra ogni sera; un ferro che passava di mano in mano prendeva la
forma della mano che lo usava di più. Nessuno pensava che questo fosse
tempo tolto al lavoro. Era il lavoro che cominciava prima.

Scalpello è un attrezzo di questo genere: un Emacs preparato per stare
sul banco di @garzoncello[] e di @bottega[], dove la lingua è Racket, i
colori sono quelli di Ocra e ogni cosa si costruisce con Nix. È fatto per
chi arriva da Neovim, e in particolare dal modo di lavorare che Primeagen
ha reso familiare a molti: un progetto per sessione di tmux, pochi file a
portata di un tasto, una ricerca che non fa aspettare, uno schermo senza
ornamenti. Non prova a rifare Neovim dentro Emacs. Ne prende le idee e le
realizza con ciò che Emacs sa fare meglio di qualunque altro editor:
essere un programma Lisp che si può cambiare mentre lo si usa.

È anche scritto per essere letto, da chi apre Emacs per la prima volta.
I primi sette capitoli sono per chi lo usa. @secref["primo-giorno"] mette
in fila le poche astrazioni su cui Emacs è costruito (il buffer, il punto,
la finestra, il minibuffer, i modi), e conviene leggerlo con Emacs aperto
accanto. @secref["flusso"] racconta una giornata di lavoro.
@secref["leggere"] accompagna chi viene da garzoncello dal Racket del libro
all'Emacs Lisp di tutti i giorni, @secref["banco"] dice come Scalpello
lavora nella bottega. @secref["cuore"] mostra i pezzi scritti in bottega,
con i tipi dipendenti, dimostrati e poi compilati in Emacs Lisp, e
@secref["comando"] insegna a scriverne uno con l'SDK, senza dimostrare
niente; @secref["applicazione"] sale di un piano, a un programma intero
con il suo buffer, e @secref["perimetro"] ne scrive un secondo, la pagina
di chi è di turno. Gli altri quattro capitoli sono per chi vuole
capire com'è fatto, o cambiarlo: i principi, l'architettura, le decisioni
e il cammino che resta. Come nel libro, ogni esempio di codice di queste
pagine è stato valutato da un Emacs vero mentre il sito veniva costruito.

Per provarlo basta Nix:

@verbatim|{
nix run github:avit-io/scalpello              # Emacs, già pronto, nel terminale
nix run github:avit-io/scalpello#sessionizer  # scegli un progetto e aprine la sessione
}|

@table-of-contents[]

@include-section["primo-giorno.scrbl"]
@include-section["flusso.scrbl"]
@include-section["leggere.scrbl"]
@include-section["banco.scrbl"]
@include-section["cuore.scrbl"]
@include-section["comando.scrbl"]
@include-section["applicazione.scrbl"]
@include-section["perimetro.scrbl"]
@include-section["principi.scrbl"]
@include-section["architettura.scrbl"]
@include-section["decisioni.scrbl"]
@include-section["cammino.scrbl"]
