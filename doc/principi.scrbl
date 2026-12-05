#lang scribble/manual
@(require "comune.rkt")

@title[#:tag "principi"]{Principi}

A metà del Cinquecento Benedetto Varchi chiese agli artisti fiorentini
quale fosse la più nobile tra pittura e scultura. Michelangelo rispose con
una lettera breve, e con una distinzione: c'è la scultura che si fa «per
via di porre», aggiungendo creta alla creta, e quella che si fa «per forza
di levare», togliendo marmo finché resta la figura. La seconda, per lui,
era la scultura vera.

Una configurazione di Emacs si fa quasi sempre per via di porre: un
pacchetto, poi un altro, poi uno che rimedia ai due precedenti. Scalpello
prova a farsi per forza di levare. Le regole che seguono sono il modo in
cui decide che cosa togliere; quando una scelta futura sarà in dubbio, si
deciderà con queste.

@section{Non rifare Neovim}

Il modo di lavorare si conserva; i tasti e i plugin no. Harpoon, Telescope
e il sessionizer di tmux non sono programmi da tradurre ma idee da capire:
che bastano pochi file per volta, che cercare non deve costare, che ogni
progetto merita un contesto suo. In Emacs queste idee hanno già una casa
(@tt{completing-read}, @tt{project.el}, i daemon) e lì vanno messe. Per lo
stesso motivo i tasti sono quelli di Emacs, con l'aggiunta di una mappa
che fa da leader: un emulatore di Vim porterebbe con sé tutto Vim, e il
lavoro diventerebbe tenere insieme due editor (@secref["D1"]).

@section{Lisp come materiale}

Dove una funzione è piccola la scriviamo noi. L'arpione, il banco, il tema
di Ocra sono poche centinaia di righe di Emacs Lisp che si leggono in una
sera e si cambiano mentre Emacs gira. Dove uno strumento è grande e maturo
(magit, eglot, vertico, racket-mode) lo usiamo così com'è, perché
riscriverlo sarebbe vanità. Il confine è semplice: se si capisce tutto in
una sera, è nostro.

E dove si può, la configurazione è un dato. I colori, le face, le ricette
dei progetti sono tabelle, e piccole funzioni le traducono in ciò che
Emacs vuole. Per cambiare qualcosa si cambia una riga della tabella;
il codice resta com'era.

@section{Codice che insegna}

Chi apre un file di Scalpello deve poterlo capire anche se è il suo primo
giorno in Emacs. Ogni modulo comincia spiegando le forme che usa, e i
commenti dicono il perché delle cose, non il come, che il codice dice già.
Chi ha letto garzoncello ritrova qui le idee del libro (la valutazione,
gli ambienti, @tt{quote}, le macro) nella forma che hanno preso in un
altro Lisp, cresciuto in un altro posto.

@section{tmux gestisce, Emacs scrive}

tmux resta il padrone delle sessioni e delle finestre, ed Emacs non prova a
fargli concorrenza. Dentro una sessione si lavora su un progetto solo, e
per cambiare progetto si cambia sessione. La regola si dice in una riga:
@bold{un progetto, una sessione di tmux, un daemon di Emacs con lo stesso
nome}.

@section{Poco a schermo, e i colori di Ocra}

Il terminale, niente barre, una riga di stato che dice il file, la
posizione, il modo e, se c'è, il posto del file nell'arpione. Numeri di
riga relativi, la colonna 80 segnata, otto righe di margine quando si
scorre: le abitudini del @tt{set.lua} di Primeagen, che erano buone. I
colori sono quelli di Ocra, gli stessi del sito di garzoncello e del
terminale, e seguono la sua regola: il codice si colora per ciò che il
valutatore ne fa, non per il tipo di parola.

@section{La configurazione non si scrive, lo stato sì}

Il repository, o la sua copia nel Nix store, non viene mai scritto.
Tutto ciò che Emacs produce usandolo (la cronologia, l'arpione, i quaderni,
i backup, la cache del codice compilato) va in @tt{$XDG_STATE_HOME/scalpello}.
È questa separazione che permette al flake di consegnare un Emacs già
configurato, e a chiunque di provarlo senza toccare il proprio.

@section{Ogni modulo, una cosa}

Ogni file in @tt{lisp/} fa una cosa sola. Le librerie di casa non cambiano
nulla quando vengono caricate e hanno i loro test; i tasti globali stanno
tutti in un modulo. Le regole precise sono nel capitolo
@secref["architettura"].
