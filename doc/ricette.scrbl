#lang scribble/manual
@(require "common.rkt" "elisp.rkt")

@title[#:tag "ricette"]{Le ricette}

Un attrezzo si giudica sul pezzo che lavora. Scalpello serve a molte cose,
ma è stato fatto per un posto preciso, la bottega di avit-io, e questo
capitolo racconta che cosa c'è in quella bottega e come ci si lavora.

@section{La bottega}

In @garzoncello[] si impara: è un apprendistato sul percorso di SICP, in
Racket, scritto in Scribble, e ogni suo esempio viene valutato mentre il
libro si costruisce. In @bottega[] si fa: è un linguaggio totale con tipi
dipendenti, anch'esso scritto in Racket, dove un modulo si controlla
compilandolo. Dentro bottega vive Ocra, il sistema visivo di tutta la
casa, che tiene i colori come dati e ne ricava il foglio di stile del
sito, i temi dei terminali, i colori di tmux.

Scalpello sta sul banco in mezzo a questi tre. Riconosce in quale progetto
ci si trova e ne conosce i comandi; apre un quaderno in cui scrivere gli
esempi del libro; controlla i moduli di bottega mentre si scrivono; e si
veste dei colori di Ocra senza copiarli.

@section{Le ricette}

Ogni progetto ha i suoi comandi ricorrenti: quello che costruisce, quello
che controlla, quello che prova tutto da capo. Scalpello li tiene in una
tabella di Lisp, @tt{scalpello-bench-workshops}. Riconosce una bottega da
un file che ha solo lei, il suo @emph{segno}; @key{C-z r} ne mostra le
ricette e lancia quella scelta in un buffer di compilazione, dove
@key{M-g n} e @key{M-g p} vanno avanti e indietro tra gli errori.
@key{C-z R} rifà l'ultima.

@headed-table['("Bottega" "Segno" "Ricette")
 (list "garzoncello" @tt{libro/garzoncello.scrbl} "costruire il libro, verificare da zero, il prompt di Racket")
 (list "bottega" @tt{lisp/bottega-check.el} "controllare il modulo aperto, i test del linguaggio, il sito, verificare da zero")
 (list "scalpello" @tt{lisp/scalpello-base.el} "i test, il sito, ridisegnare il logo, controllare i nuclei, verificare da zero")]

Le ricette sono stringhe, e dove compare @tt{%f} Scalpello mette il file su
cui si sta lavorando, scritto a partire dalla radice. Se il progetto ha un
@tt{flake.nix} e l'ambiente di Nix non è già caricato, la ricetta viene
eseguita dentro @tt{nix develop}, con gli strumenti che il progetto
dichiara.

@elisp|{
(scalpello-bench--command '("controlla" "make check M=%f")
                          "/progetti/bottega/book/03-functions.bot"
                          "/progetti/bottega/")
(scalpello-bench--command '("test" "make test") nil "/progetti/bottega/"
                          scalpello-bench-wrap)}|

Le ricette che vogliono un dialogo, come il prompt di Racket, si aprono in
una finestra di tmux invece che in un buffer. Aggiungere una bottega vuol
dire aggiungere una lista, e nient'altro:

@verbatim|{
(add-to-list 'scalpello-bench-workshops
             '(go-service :marker "go.mod"
                          :lang "racket/base"
                          :recipes (("build" "go build ./...")
                                    ("test"  "go test ./...")
                                    ("run"   "go run ./cmd/server" tmux))))
}|

@section{Il quaderno}

Garzoncello chiede una cosa sola a chi lo legge: di scrivere gli esempi
invece di guardarli. @key{C-z q} apre il quaderno della bottega in cui
ci si trova, un file che sta fuori dal repository, sotto
@tt{$XDG_STATE_HOME/scalpello/notebooks/}. Per garzoncello è un file di
Racket con @tt{#lang racket/base}: con racket-mode, @key{C-c C-k} esegue
tutto il file e apre il prompt, mentre @key{C-x C-e} valuta soltanto
l'espressione che precede il cursore. Per bottega è un modulo @tt{.bot}:
@tt{bottega-mode} lo controlla a ogni pausa, e un @tt{TODO} mostra che
cosa si ha e che cosa manca. Il quaderno resta da un giorno all'altro,
come un quaderno vero.

@section{Racket e bottega dentro Emacs}

racket-mode porta con sé un prompt e @tt{racket-xp-mode}, che studia il
file mentre lo si scrive: tira frecce fra le definizioni e i loro usi,
segnala i nomi che non sono legati a niente, mostra gli errori di
compilazione al loro posto.

bottega vive in Emacs: il kernel, il controllo e il backend sono Emacs
Lisp, e Scalpello lo porta con sé. Un file @tt{.bot} si apre in
@tt{bottega-mode}, che controlla il modulo a ogni pausa, salvato o no: gli
errori e i @tt{TODO}, con le ipotesi e l'obiettivo, compaiono in flymake
alla riga e alla colonna in cui sono, e il tipo della dichiarazione sotto
il cursore compare in basso.

Gli strumenti di un progetto, come le collezioni di Racket o i server
LSP, vengono dal devShell del progetto: envrc lo carica per ogni buffer.
Serve soltanto un file @tt{.envrc} con la riga @tt{use flake} nella radice
e, una volta, un @tt{direnv allow}.

@section{I colori, da Ocra a Emacs}

Ocra è la fonte unica, e Scalpello non ne ricopia i colori a mano: li
legge. La tavolozza sta in bottega come dato, una lista Lisp in
@tt{bottega-ocra.eld}, accanto al codice che ne fa i temi per tmux, il
sito, Neovim e i terminali. Il modulo @tt{scalpello-ocra} la legge con
@tt{read}, lo stesso lettore che Emacs usa per il codice, e una tabella
dice quale ruolo di Ocra colora ogni face di Emacs.

@elisp|{
(scalpello-ocra-color 'syn-value 'dark)
(scalpello-ocra-color 'syn-value 'light)
(assq 'font-lock-string-face scalpello-ocra-faces)
(car (scalpello-ocra-specs 'dark))}|

Lo stesso file di bottega produce i colori di tmux, che il flake mette in
@tt{share/scalpello/tmux/ocra.conf}, e il foglio di stile di queste pagine.

@verbatim|{
bottega/lisp/bottega-ocra.eld  i colori: (surface "#efe0b4" "#2a2418" "The page…") …
   │
   │  scalpello-ocra-faces     quale ruolo colora quale face
   ▼
i temi ocra e ocra-scura       C-z o passa dall'uno all'altro

bottega-ocra-batch tmux  →  share/scalpello/tmux/ocra.conf
bottega-ocra-batch css   →  il foglio di stile di questo sito
}|

Non c'è una copia da tenere allineata: se Ocra cambia un colore in
bottega, Scalpello lo vede al prossimo avvio con quella bottega.

La tabella segue le regole di Ocra. Un valore, cioè una stringa, un numero
o un dato citato, è color terra verde; ciò che viene applicato, il primo
elemento di una chiamata, è blu di Prussia; le forme speciali e le macro
sono d'inchiostro, in grassetto; i commenti stanno in corsivo e le
parentesi un passo indietro, attenuate come piace a Lisp. Un errore o un
successo non si affidano mai al solo colore: c'è sempre anche una parola.
