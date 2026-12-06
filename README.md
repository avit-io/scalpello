<p align="center"><img src="logo.svg" width="200" alt="Scalpello: un blocco di marmo da cui affiora una sfera, e uno scalpello posato sul pavimento, a puntini"></p>

# Scalpello

Un Emacs già configurato, che sta sul banco di [garzoncello](https://github.com/avit-io/garzoncello)
e di [bottega](https://github.com/avit-io/bottega). È fatto per chi arriva da Neovim e dal modo di
lavorare di Primeagen: un progetto per sessione di tmux, pochi file a portata di un tasto, una ricerca
che non fa aspettare, uno schermo senza ornamenti. Non rifà Neovim dentro Emacs: ne prende le idee e
le realizza in Lisp, che in Emacs è il materiale di cui è fatto tutto.

Il codice è scritto per chi comincia. Il sito si apre con «Il primo giorno», che mette in fila le
poche astrazioni su cui Emacs è costruito: il buffer, il punto e la regione, la finestra e il frame,
il minibuffer, i comandi e i tasti, i modi, il kill ring. Ogni file si apre con una pagina che spiega
le forme di Emacs Lisp che vi compaiono, e il sito accompagna chi viene da garzoncello dal Racket del
libro all'Emacs Lisp di tutti i giorni.

Nelle botteghe lo scalpellino si batteva da sé i ferri alla forgia. Questo è un ferro di quel genere.

## Provarlo

Serve [Nix](https://nixos.org) con i flake.

```
nix run github:avit-io/scalpello              # Emacs, già pronto, nel terminale
nix run github:avit-io/scalpello#sessionizer  # scegli un progetto e aprine la sessione
```

Per tenerlo, si installa il pacchetto (`packages.default`, o `overlays.default` per NixOS e
home-manager) e si include in tmux il frammento che porta con sé:

```
source-file ~/.nix-profile/share/scalpello/tmux/scalpello.conf
source-file ~/.nix-profile/share/scalpello/tmux/ocra.conf
```

Tutto quello da cui dipende è fissato in `flake.lock`: nixpkgs (Emacs e i suoi pacchetti, Go, kind,
Racket per il sito e per racket-mode) e bottega, che controlla e compila i moduli e dà i colori di
Ocra. Si aggiorna di proposito, con `nix flake update`,
e `nix flake check` dice se regge ancora; le azioni di GitHub sono fissate al commit.

Senza Nix si clona il repository in `~/.config/emacs`: i pacchetti arrivano da ELPA e MELPA al primo
avvio, nell'ultima versione e non fissati, e il sessionizer si compila con
`go install ./cmd/scalpello-sessionizer`. bottega, che controlla i moduli di `sdk/`, `mestica/`,
`affresco/` e `core/`, è un suo clone accanto a questo (`../bottega`, ramo `toelisp`), o arriva da git
al primo avvio; ogni modulo si controlla la prima volta che si carica, e poi non più finché non cambia.

## I tasti

I tasti di Emacs restano tutti. Si aggiunge una mappa su `C-z`, che dopo mezzo secondo di esitazione
mostra da sé che cosa contiene.

| | |
|---|---|
| `prefix f`, `C-z f` | il sessionizer: un progetto, una sessione, un daemon di Emacs |
| `C-z p f`, `C-z p s` | trovare un file, cercare nel progetto |
| `C-z a`, `C-z e`, `M-1`…`M-4` | l'arpione: fissare un file, vedere l'elenco, saltarci |
| `C-z r`, `C-z q` | il banco: le ricette del progetto, il quaderno (Racket per garzoncello, un modulo `.bot` per bottega) |
| `C-z o` | Ocra chiara o scura |
| `C-z SPC i`, `C-z SPC w`, `C-z SPC m`, `C-z SPC k` | le tavole: le issue; Limes, va tutto bene e se no dove fa male (da Prometheus); la posta; le opere su tutti i cluster, che cosa è dichiarato in git e che cosa si osserva |
| `C-z SPC b`, `bin/banco SCRIPT` | banco: una shell dove la riga è un termine di bottega, controllata dal kernel prima che parta qualcosa; senza schermo, uno script di righe |
| `C-z g`, `C-z u` | magit, l'albero degli annullamenti |

## Il repository

| | |
|---|---|
| `early-init.el`, `init.el` | l'avvio: che cosa si carica e in che ordine |
| `lisp/` | i moduli: configurazione (`base`, `look`, `search`, `code`, `keys`) e librerie di casa (`ocra`, `harpoon`, `tmux`, `bench`), i gusci dell'SDK (`sdk`, `commands`, `asking`, `plan`, `app`), le tavole (`tavole`, `mcp`) |
| `test/` | i test delle librerie di casa, con ERT |
| `cmd/scalpello-sessionizer/` | il sessionizer, in Go |
| `cmd/scalpello-mcp/` | il ponte fra un agente e un Emacs, in Go |
| `tmux/` | il frammento di configurazione per tmux |
| `doc/` | il sito, in [Scribble](https://docs.racket-lang.org/scribble/) |
| `sdk/` | ciò che Emacs offre, detto con i tipi di bottega: dati, posizioni, comandi, tasti |
| `mestica/` | ciò che Emacs non ha, lavorato da quello: il confine, ciò che vive altrove |
| `affresco/` | la forma di un'applicazione e della sua pagina, alla maniera di Elm |
| `core/` | ciò che Scalpello ci scrive sopra, con le sue prove: l'arpione, i comandi, le issue, le opere sui cluster |
| `roundtrip/` | il giro intero su due cluster kind: dichiarare in git, sincronizzare, osservare, cambiare |
| `tools/` | il logo, disegnato a puntini (`make logo`) |
| `nix/`, `flake.nix` | il pacchetto, il sito, i controlli |

## Il cuore, in bottega

Alcuni pezzi si scrivono in [bottega](https://github.com/avit-io/bottega), con i tipi dipendenti:
le proposizioni sono tipi e le prove sono programmi, controllati dal kernel. Il primo è il cuore
dell'arpione, `core/harpoon.bot`, dove si dimostra fra l'altro che l'arpione non cresce mai di più
di un posto. bottega, che è scritto in Emacs Lisp, lo controlla e lo compila quando si compila
`lisp/scalpello-harpoon-core.el`, che è una riga:

```elisp
(bottega-require "../core/harpoon.bot" scalpello-harpoon-core)
```

Si cancellano solo gli argomenti di tipo e i teoremi, che restano, con il loro enunciato, nella
proprietà `bottega-theorems` di `scalpello-harpoon-core`. Il resto dell'arpione, in Emacs Lisp,
chiama le funzioni compilate. Non c'è codice generato nel repository: un file compilato si carica
senza bottega, uno non compilato controlla il suo modulo la prima volta e tiene ciò che ne esce
(D26). In un buffer `.bot`, `bottega-mode` mostra gli errori e i `TODO` mentre si scrive.

```
make core BOTTEGA=../bottega # ricontrolla tutte le prove, compilando
```

Sopra c'è l'inizio di un SDK, in `sdk/`, per scrivere comandi di Emacs in bottega senza dimostrare
niente: un comando è una lista di modifiche, e ogni modifica dice dove con un luogo che ha un nome.

```racket
(claim wrap Command)
(define wrap
  (list (insert-at region-start "(")
        (insert-at region-end ")")))

(claim wraps (≡ (run-on wrap "hello |world|") "hello (world)"))
(define wraps auto)
```

Le prime righe sono il comando; le ultime due un esempio che il kernel controlla facendo girare il
comando su un buffer finto. Trovare i posti, ordinare le modifiche, controllare che non si pestino è
lavoro dell'SDK, che le prove le ha fatte una volta. Il tutorial è nel sito, al capitolo «Il primo
comando».

Un piano più su ci sono le applicazioni, programmi con un buffer loro, nella forma di Elm: un
modello, dei messaggi, `update` e `render` (`affresco/app.bot`). La prima è l'elenco delle issue
(`core/jira.bot`, `C-z SPC i`), per ora su un file `issues.eld`: gli stati e i passaggi ammessi stanno nei
tipi, e le sessioni intere sono esempi dimostrati. Richieste, schermo e risposte sono dati, e un
guscio solo li esegue passando a Emacs ciò che Emacs sa già fare (il minibuffer, i messaggi, il
movimento). Per questo un'applicazione si guida anche da fuori, con tre funzioni:

```
emacsclient -e '(scalpello-app-look "*issues*")'              ; lo schermo, come dato
emacsclient -e '(scalpello-app-press "s" "AV-1" "*issues*")'  ; un tasto, su una riga
emacsclient -e '(scalpello-app-answer "in progress" "*issues*")'
```

La seconda applicazione è Limes (`core/limes.bot`, `C-z SPC w`): la pagina di chi è di turno. Ogni
servizio è guardato dal confine con i tre segnali di RED (richieste, errori, durata), presi da
Prometheus attraverso delle sonde; la prima è Traefik. Il titolo dice subito se va tutto bene, i
peggiori stanno in cima, e un servizio non può «soffrire» senza la prova di quale segnale ha passato
il limite.

Le pagine sono scritte con il layout dell'affresco (`affresco/layout.bot`): l'applicazione scrive componenti
fatti di celle con un tono, la geometria la calcola bottega una volta per tutte, e a Emacs resta la
pittura, cioè una tabella da tono a faccia. Così sono fatte le issue, Limes e la pagina delle opere
(`core/stacks-view.bot`, `C-z SPC k`): una riga per componente, una colonna per cluster. Ciò che le opere
promettono è scritto una volta, nella carta del repository, e Limes lo guarda dal confine: dice quale
promessa è a rischio, non solo quale servizio soffre.

Che cosa si dimostra, di preciso: bottega dimostra com'è fatto un piano, una richiesta, ciò che un modello fa
di una risposta; non che il mondo esegua. Che un file venga scritto o un cluster si allinei lo fa Emacs, e si
sa guardando: la risposta torna come messaggio, e il fallimento ha un tipo. Il sito lo dice piano per piano
(https://avit-io.github.io/scalpello/principi.html), e la decisione D20 lo fissa.

Si chiede al mondo con un piano (`mestica/plan.bot`): che cosa chiedere, in che ordine, che cosa fare
di ogni risposta e di ogni rifiuto, con il seguito scritto come funzione di bottega. Il guscio lo segue
chiedendo a Emacs soltanto ciò che chiede. Del cambio di un'opera è dimostrato, per ogni risposta, che
il commit si chiede solo dopo una rilettura uguale a ciò che si voleva (D21).

Un agente, come Claude, entra dalla stessa gabbia con il Model Context Protocol: `M-x scalpello-mcp-start`
in un Emacs, e nel client MCP il comando `scalpello-mcp [NOME-DEL-DAEMON]`. Vede la pagina, preme i tasti
che valgono, risponde alle domande; niente `eval`, niente file. Sulla pagina delle opere `c` su un
componente cambia ciò che è dichiarato in git, con la conferma e lo stesso piano dimostrato (D22).

Nessuna applicazione aspetta: un piano finisce dopo, con un messaggio, e ciò che si vuole sapere
del mondo si ascolta invece di richiederlo. Si ascolta solo ciò che Emacs offre (il `revert-buffer` del
tasto `g`, un processo che parla, un file che cambia): la pagina delle opere, una volta letta, segue i
cluster con un `kubectl` che resta in ascolto, e sente quando cambiano i file di ciò che è dichiarato. Scalpello non parla mai con il sistema operativo: passa
sempre da Emacs.

Il backend è in bottega, `lisp/bottega-elisp.el` del ramo `toelisp`: il sito di bottega racconta come un
modulo controllato diventa Emacs Lisp, https://avit-io.github.io/bottega/emacs.html.

Il codice è in inglese: nomi, commenti, messaggi. Il sito e questa pagina restano, per ora, in italiano.

## Le tavole

Un'applicazione si può scrivere anche senza toccare Scalpello: una *tavola* è una cartella con un
modulo di bottega, `tavola.bot`, e nient'altro. Quelle di Scalpello stanno in `tavole/` (la prima è
`tavole/notes`), quelle di ciascuno in `~/.config/scalpello/tavole/`; all'avvio si appendono tutte,
ognuna sotto un tasto dopo `C-z SPC`.

```racket
(define tavola
  (tavola-of "notes" "The notes in a directory: read them, open them, write a new one" "n"
             (list (root "notes" "the directory of the notes") agent)
             notes))
```

Una tavola non ha Emacs Lisp: tutto ciò che fa al mondo è chiedere, e può chiedere solo ciò che
dichiara di aver bisogno. Lo decide `permitted?` in `affresco/tavola.bot`, con le sue prove (senza
necessità non si tocca niente; un servizio in Emacs Lisp mai); il guscio esegue e rifiuta il resto.
Il kernel la controlla quando si appende, e i suoi tasti non devono scontrarsi con nessun altro
(`affresco/parete.bot`). `M-x scalpello-tavola-new` ne comincia una intera; nel suo buffer `C-c C-c`
la riappende e la apre (D27).

## Il sito

```
nix build .#site        # in result/index.html
make site               # senza Nix, con Racket ed Emacs
```

Come nel libro di garzoncello, ogni esempio di Emacs Lisp del sito viene valutato da un Emacs vero
mentre il sito si costruisce (`doc/elisp.rkt`): un esempio che solleva un errore ferma il build, e il
testo non può allontanarsi dal codice. Si pubblica su https://avit-io.github.io/scalpello/ con il
workflow `site`.

## Controllare

```
nix flake check         # test di Lisp e di Go, i colori allineati a Ocra, il sito
make test               # senza Nix: i soli test
```

## Il nome

Michelangelo distingueva la scultura che si fa «per via di porre», aggiungendo creta, da quella che si
fa «per forza di levare», togliendo marmo finché resta la figura. Una configurazione di Emacs si fa
quasi sempre aggiungendo; questa prova a farsi togliendo.
