#lang scribble/manual
@; Il sito: nix build .#site. Gli esempi di Emacs Lisp sono valutati mentre si costruisce (elisp.rkt).
@(require "comune.rkt")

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

È anche scritto per essere letto. Chi apre Emacs per la prima volta trova
in testa a ogni file una pagina che spiega le forme di Lisp che vi
compaiono, e il capitolo @secref["leggere"] accompagna chi viene da
garzoncello dal Racket del libro all'Emacs Lisp di tutti i giorni. Come
nel libro, ogni esempio di codice di queste pagine è stato valutato da un
Emacs vero mentre il sito veniva costruito.

Per provarlo basta Nix:

@verbatim|{
nix run github:avit-io/scalpello              # Emacs, già pronto, nel terminale
nix run github:avit-io/scalpello#sessionizer  # scegli un progetto e aprine la sessione
}|

@table-of-contents[]

@include-section["principi.scrbl"]
@include-section["architettura.scrbl"]
@include-section["flusso.scrbl"]
@include-section["banco.scrbl"]
@include-section["leggere.scrbl"]
@include-section["decisioni.scrbl"]
@include-section["cammino.scrbl"]
