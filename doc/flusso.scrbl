#lang scribble/manual
@(require "comune.rkt")

@title[#:tag "flusso"]{Il modo di lavorare}

Chi ha letto il capitolo «Altrove» di garzoncello ricorda Dürer a Venezia:
non ci andò per diventare un pittore veneziano, ma per capire quali delle
sue abitudini fossero necessità del mestiere e quali soltanto usanze di
Norimberga. Passare da Neovim a Emacs è un viaggio dello stesso genere. Del
modo di lavorare di Primeagen vale la pena portare con sé le necessità:
poco da cercare, niente da aspettare, un progetto alla volta. Le usanze,
come i tasti di Vim, possono restare a casa.

@section{Una giornata}

Si apre il terminale e si entra in tmux. @tasto{prefix f} apre il
sessionizer in una finestrella sopra tutto il resto; si scrivono tre
lettere del nome del progetto e si preme Invio. Si è nella finestra
@tt{editor} della sessione, con dired aperto sulla radice. Se il daemon di
quel progetto era già vivo, ci sono i buffer lasciati la sera prima.

Per aprire un file si usa @tasto{C-z p f}, per cercare un testo in tutto
il progetto @tasto{C-z p s}, che interroga ripgrep mentre si scrive. Dopo
un po' ci si accorge che i file su cui si torna sono sempre gli stessi tre
o quattro, e allora li si fissa all'arpione con @tasto{C-z a}. Da quel
momento non li si cerca più: @tasto{M-1}, @tasto{M-2}, @tasto{M-3} e
@tasto{M-4} ci portano dritti. @tasto{C-z e} mostra l'elenco come un
piccolo testo, in cui si riordinano le righe o se ne cancellano, per poi
confermare con @tasto{C-c C-c}.

Quando c'è da costruire o da provare, @tasto{C-z r} offre le ricette del
progetto; il risultato arriva in un buffer da cui @tasto{M-g n} salta al
primo errore, e poi al successivo. Per un comando qualunque,
@tasto{C-u C-z t} apre una finestra di tmux nella radice; oppure si scrive
il comando in un buffer e @tasto{C-z s} lo manda alla finestra @tt{shell}.
Se si sta studiando garzoncello, @tasto{C-z q} apre il quaderno, e
@tasto{C-c C-k} esegue ciò che vi si è scritto.

Per passare a un altro progetto si torna al sessionizer, con
@tasto{prefix f} oppure con @tasto{C-z f} senza lasciare Emacs; per tornare
indietro basta @tasto{prefix L}, che in tmux vuol dire «la sessione di
prima».

@section{Le corrispondenze}

La tabella che segue serve a chi ha le mani abituate a Neovim e cerca il
gesto corrispondente.

@tabella['("In Neovim, da Primeagen" "In Scalpello" "Tasto")
 (list "tmux-sessionizer (C-f)" @tt{scalpello-sessionizer} @elem{@tasto{prefix f}, @tasto{C-z f}})
 (list "harpoon: aggiungi" @tt{scalpello-arpione-aggiungi} @tasto{C-z a})
 (list "harpoon: menu (C-e)" @tt{scalpello-arpione-menu} @tasto{C-z e})
 (list "harpoon: 1–4 (C-h C-t C-n C-s)" @tt{scalpello-arpione-vai-N} @tasto{M-1…M-4})
 (list "Telescope find_files" @tt{project-find-file} @tasto{C-z p f})
 (list "Telescope grep_string" @tt{consult-ripgrep} @tasto{C-z p s})
 (list "netrw (:Ex)" @tt{dired-jump} @tasto{C-z p v})
 (list "undotree" @tt{vundo} @tasto{C-z u})
 (list "vim-fugitive" @tt{magit-status} @tasto{C-z g})
 (list "lsp-zero" @tt{eglot} @tasto{C-z l a/r/f/d})
 (list "treesitter" @elem{@tt{treesit} e @tt{treesit-auto}} "—")
 (list "scrolloff=8, relativenumber, colorcolumn=80" @elem{@tt{scalpello-nucleo} e @tt{scalpello-aspetto}} "—")
 (list "copiare negli appunti via OSC 52" @tt{scalpello-tmux-appunti-mode} "—")
 (list "il colorscheme" @elem{Ocra, chiara e scura} @tasto{C-z o})]

E per il lavoro nella bottega, che in Neovim non aveva un nome:

@tabella['("Che cosa" "Comando" "Tasto")
 (list "una ricetta del progetto" @tt{scalpello-banco-ricetta} @tasto{C-z r})
 (list "rifare l'ultima" @tt{recompile} @tasto{C-z R})
 (list "il quaderno" @tt{scalpello-banco-quaderno} @tasto{C-z q})
 (list "eseguire il file Racket e aprire il prompt" @tt{racket-run} @tasto{C-c C-k})]

@section{Che cosa resta di Emacs}

Tutti i tasti di Emacs restano dove sono: @tasto{C-x C-f} apre un file,
@tasto{C-s} cerca, @tasto{M-x} chiama un comando per nome. La mappa su
@tasto{C-z} si aggiunge e non toglie niente; se dopo @tasto{C-z} si esita
per mezzo secondo, @tt{which-key} mostra che cosa si può premere. C'è una
sola eccezione: @tasto{M-1}…@tasto{M-4}, che in Emacs servono a dare un
numero al comando successivo, ora portano all'arpione. Il numero si dà
ancora con @tasto{C-1}…@tasto{C-9}, o con @tasto{C-u}.

@section{I linguaggi}

Racket ha racket-mode, con un prompt vero e un'analisi del file che lavora
mentre si scrive; vale anche per i moduli @tt{#lang bottega}, i cui errori
di tipo compaiono alla loro riga. I file Scribble si colorano con il
lettore del loro @tt{#lang}. Per Go, Haskell, Nix e Gleam c'è eglot, che
parla con i rispettivi server: @tt{gopls}, @tt{haskell-language-server},
@tt{nil} o @tt{nixd}, @tt{gleam lsp}. Agda porta la sua modalità insieme al
compilatore, e Scalpello la carica la prima volta che si apre un file
@tt{.agda} o @tt{.lagda.md}.
