#lang scribble/manual
@(require "comune.rkt" "elisp.rkt")

@title[#:tag "banco"]{Il banco}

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
che controlla, quello che prova tutto da capo. Il banco li tiene in una
tabella di Lisp, @tt{scalpello-banco-botteghe}. Riconosce una bottega da
un file che ha solo lei, il suo @emph{segno}; @tasto{C-z r} ne mostra le
ricette e lancia quella scelta in un buffer di compilazione, dove
@tasto{M-g n} e @tasto{M-g p} vanno avanti e indietro tra gli errori.
@tasto{C-z R} rifà l'ultima.

@tabella['("Bottega" "Segno" "Ricette")
 (list "garzoncello" @tt{libro/garzoncello.scrbl} "costruire il libro, verificare da zero, il prompt di Racket")
 (list "bottega" @tt{bottega/core/kernel.rkt} "controllare il modulo aperto, i test del linguaggio, verificare da zero, il prompt")
 (list "scalpello" @tt{lisp/scalpello-nucleo.el} "i test, il sito, rigenerare i colori di Ocra, ridisegnare il logo, verificare da zero")]

Le ricette sono stringhe, e dove compare @tt{%f} il banco mette il file su
cui si sta lavorando, scritto a partire dalla radice. Se il progetto ha un
@tt{flake.nix} e l'ambiente di Nix non è già caricato, la ricetta viene
eseguita dentro @tt{nix develop}: in bottega è necessario, perché è il suo
devShell a dire a Racket dove trovare la collezione @tt{bottega}.

@elisp|{
(scalpello-banco--comando '("controlla" "raco make -v %f")
                          "/progetti/bottega/book/03-functions.rkt"
                          "/progetti/bottega/")
(scalpello-banco--comando '("test" "raco test tests/") nil "/progetti/bottega/"
                          scalpello-banco-avvolgi)}|

Le ricette che vogliono un dialogo, come il prompt di Racket, si aprono in
una finestra di tmux invece che in un buffer. Aggiungere una bottega vuol
dire aggiungere una lista, e nient'altro:

@verbatim|{
(add-to-list 'scalpello-banco-botteghe
             '(servizio-go :segno "go.mod"
                           :lingua "racket/base"
                           :ricette (("compila" "go build ./...")
                                     ("test"    "go test ./...")
                                     ("avvia"   "go run ./cmd/server" tmux))))
}|

@section{Il quaderno}

Garzoncello chiede una cosa sola a chi lo legge: di scrivere gli esempi
invece di guardarli. @tasto{C-z q} apre il quaderno della bottega in cui
ci si trova, un file di Racket che sta fuori dal repository, sotto
@tt{$XDG_STATE_HOME/scalpello/quaderni/}, e comincia con il @tt{#lang}
giusto: @tt{racket/base} per garzoncello, @tt{bottega} per bottega. Con
racket-mode, @tasto{C-c C-k} esegue tutto il file e apre il prompt, mentre
@tasto{C-x C-e} valuta soltanto l'espressione che precede il cursore. Il
quaderno resta da un giorno all'altro, come un quaderno vero.

@section{Racket e bottega dentro Emacs}

racket-mode porta con sé un prompt e @tt{racket-xp-mode}, che studia il
file mentre lo si scrive: tira frecce fra le definizioni e i loro usi,
segnala i nomi che non sono legati a niente, mostra gli errori di
compilazione al loro posto. Per un modulo @tt{#lang bottega} compilare
vuol dire controllare i tipi, e così gli errori di bottega compaiono nel
buffer, alla riga in cui sono.

Perché Racket trovi la collezione @tt{bottega}, envrc carica per ogni
buffer l'ambiente del devShell del progetto, che imposta @tt{PLTCOLLECTS}.
Serve soltanto un file @tt{.envrc} con la riga @tt{use flake} nella radice
e, una volta, un @tt{direnv allow}.

@section{I colori, da Ocra a Emacs}

Ocra è la fonte unica, e Scalpello non ne ricopia i colori a mano: li
legge. Un piccolo programma Racket, @tt{tools/ocra-emacs.rkt}, chiede a
@tt{ocra/main.rkt} la sua tavolozza e la scrive come lista Lisp in
@tt{lisp/scalpello-ocra-colori.eld}. Il modulo @tt{scalpello-ocra} la
rilegge con @tt{read}, lo stesso lettore che Emacs usa per il codice, e
una tabella dice quale ruolo di Ocra colora ogni face di Emacs.

@elisp|{
(scalpello-ocra-colore 'syn-value 'scura)
(scalpello-ocra-colore 'syn-value 'chiara)
(assq 'font-lock-string-face scalpello-ocra-facce)
(car (scalpello-ocra-specifiche 'scura))}|

Lo stesso file di bottega produce i colori di tmux, che il flake mette in
@tt{share/scalpello/tmux/ocra.conf}, e il foglio di stile di queste pagine.

@verbatim|{
bottega/ocra/main.rkt          i colori: (nome chiaro scuro descrizione)
   │
   │  tools/ocra-emacs.rkt     li scrive come lista Lisp
   ▼
lisp/scalpello-ocra-colori.eld (surface "#efe0b4" "#2a2418") …
   │
   │  scalpello-ocra-facce     quale ruolo colora quale face
   ▼
i temi ocra e ocra-scura       C-z o passa dall'uno all'altro

bottega/ocra/main.rkt tmux  →  share/scalpello/tmux/ocra.conf
bottega/ocra/main.rkt css   →  il foglio di stile di questo sito
}|

Il file dei colori sta nel repository, perché Scalpello deve avere i suoi
colori anche dove Racket non c'è. Il flake lo rigenera dalla bottega
fissata nel suo @tt{flake.lock} e lo confronta con quello scritto: se Ocra
cambia, il controllo fallisce finché qualcuno non lancia la ricetta che
rigenera i colori. Così i due non possono allontanarsi senza che nessuno
se ne accorga.

La tabella segue le regole di Ocra. Un valore, cioè una stringa, un numero
o un dato citato, è color terra verde; ciò che viene applicato, il primo
elemento di una chiamata, è blu di Prussia; le forme speciali e le macro
sono d'inchiostro, in grassetto; i commenti stanno in corsivo e le
parentesi un passo indietro, attenuate come piace a Lisp. Un errore o un
successo non si affidano mai al solo colore: c'è sempre anche una parola.
