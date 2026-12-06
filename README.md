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

Scalpello parte da [Intonaco](https://github.com/avit-io/intonaco), l'Emacs come lo si vuole: i colori
di Ocra, la ricerca, i linguaggi, tmux e il sessionizer, le ricette, i tasti su `C-z`. Chi vuole solo
quello prende l'intonaco; Scalpello ci aggiunge il suo motore, scritto in bottega: l'arpione, i
comandi, le applicazioni, il banco, disegno.

## Provarlo

Serve [Nix](https://nixos.org) con i flake.

```
nix run github:avit-io/scalpello              # Emacs, già pronto, nel terminale
nix run github:avit-io/scalpello#sessionizer  # scegli un progetto e aprine la sessione
```

Per tenerlo, si installa il pacchetto (`packages.default`, o `overlays.default` per NixOS e
home-manager, che porta anche quelli di Intonaco) e si include in tmux il frammento di Intonaco, che il
pacchetto porta con sé:

```
source-file ~/.nix-profile/share/scalpello/tmux/intonaco.conf
source-file ~/.nix-profile/share/scalpello/tmux/ocra.conf
```

Tutto quello da cui dipende è fissato in `flake.lock`: nixpkgs (Emacs e i suoi pacchetti, Go, kind,
Racket per il sito e per racket-mode), Intonaco, e bottega, che controlla e compila i moduli e dà i
colori di Ocra; Intonaco segue gli stessi nixpkgs e bottega. Si aggiorna di proposito, con
`nix flake update`, e `nix flake check` dice se regge ancora; le azioni di GitHub sono fissate al commit.

Senza Nix si clonano tre repository uno accanto all'altro, `intonaco`, `bottega` e `scalpello`, e si
punta Emacs su questo (`emacs --init-directory ~/src/scalpello`, o il clone in `~/.config/emacs`):
l'`early-init.el` trova Intonaco in `../intonaco` e lo carica per primo. I pacchetti arrivano da ELPA
e MELPA al primo avvio, nell'ultima versione e non fissati. bottega, che controlla i moduli di `sdk/`,
`mestica/`, `affresco/`, `core/` e `tavole/`, è il clone accanto (`../bottega`), o arriva da git al
primo avvio; ogni modulo si controlla la prima volta che si carica, e poi non più finché non cambia.

## I tasti

I tasti di Emacs restano tutti. Intonaco aggiunge una mappa su `C-z`, che dopo mezzo secondo di
esitazione mostra da sé che cosa contiene, e Scalpello ci aggiunge i suoi.

| | |
|---|---|
| `prefix f`, `C-z f` | il sessionizer: un progetto, una sessione, un daemon di Emacs (Intonaco) |
| `C-z p f`, `C-z p s` | trovare un file, cercare nel progetto (Intonaco) |
| `C-z r`, `C-z q` | le ricette del progetto, il quaderno (Intonaco) |
| `C-z o` | Ocra chiara o scura (Intonaco) |
| `C-z a`, `C-z e`, `M-1`…`M-4` | l'arpione: fissare un file, vedere l'elenco, saltarci |
| `C-z (`, `C-z ;` | i comandi scritti nell'SDK: tra parentesi, commentare la riga |
| `C-z SPC i`, `C-z SPC w`, `C-z SPC m`, `C-z SPC k`, `C-z SPC n` | le tavole: le issue; Limes, va tutto bene e se no dove fa male (da Prometheus); la posta; le opere su tutti i cluster, che cosa è dichiarato in git e che cosa si osserva; le note |
| `C-z SPC b`, `bin/banco SCRIPT` | il banco: una shell dove la riga è un termine di bottega, controllata dal kernel prima che parta qualcosa; senza schermo, uno script |
| `C-z g`, `C-z u` | magit, l'albero degli annullamenti (Intonaco) |

## Il repository

| | |
|---|---|
| `early-init.el`, `init.el` | l'avvio: Intonaco prima, poi il motore |
| `lisp/` | i moduli: ciò che serve sotto il motore (`base`) e i suoi tasti (`keys`), l'arpione (`harpoon`), il guscio unico dei piani e delle applicazioni (`sdk`, `commands`, `asking`, `plan`, `app`, `line`), le tavole (`tavole`, `mcp`), il banco senza schermo (`banco`) |
| `test/` | i test del guscio, dell'arpione e dei tasti, con ERT |
| `cmd/scalpello-mcp/` | il ponte fra un agente e un Emacs, in Go |
| `doc/` | il sito, in [Scribble](https://docs.racket-lang.org/scribble/) |
| `sdk/` | ciò che Emacs offre, detto con i tipi di bottega: dati, posizioni, comandi, tasti |
| `mestica/` | ciò che Emacs non ha, lavorato da quello: il confine, ciò che vive altrove |
| `affresco/` | la forma di un'applicazione e della sua pagina, alla maniera di Elm |
| `core/` | le applicazioni e ciò che Scalpello ci scrive sopra, con le loro prove: l'arpione, i comandi, le issue, le opere sui cluster, Limes, la posta, il banco, disegno |
| `tavole/` | le applicazioni appese: per ciascuna un nome, un tasto, le necessità |
| `bin/banco` | il banco da bash: `banco SCRIPT` |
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

Un agente entra dalla stessa gabbia, con il Model Context Protocol (più sotto, «Un agente»). Sulla
pagina delle opere `c` su un componente cambia ciò che è dichiarato in git, con la conferma e lo
stesso piano dimostrato (D22).

Nessuna applicazione aspetta: un piano finisce dopo, con un messaggio, e ciò che si vuole sapere
del mondo si ascolta invece di richiederlo. Si ascolta solo ciò che Emacs offre (il `revert-buffer` del
tasto `g`, un processo che parla, un file che cambia): la pagina delle opere, una volta letta, segue i
cluster con un `kubectl` che resta in ascolto, e sente quando cambiano i file di ciò che è dichiarato. Scalpello non parla mai con il sistema operativo: passa
sempre da Emacs.

Il backend è in bottega, `lisp/bottega-elisp.el`: il sito di bottega racconta come un modulo
controllato diventa Emacs Lisp, https://avit-io.github.io/bottega/emacs.html.

Il codice è in inglese: nomi, commenti, messaggi. Il sito e questa pagina restano, per ora, in italiano.

## Un mondo solo

C'è un mondo solo, l'affresco. Emacs è il sistema operativo: offre le sue funzioni (il minibuffer, i
file, i processi, la posta, il kernel di bottega), e l'SDK le dice in bottega come richieste
(`sdk/request.bot`), le chiamate di sistema di questo mondo. Si chiede con un piano solo, `Cmd`
(`mestica/plan.bot`), e un solo esecutore lo segue (`lisp/scalpello-plan.el`). Le issue, Limes, la
posta, le opere, le note, il banco e disegno sono applicazioni di quel mondo: ognuna ha il suo
modello, i suoi messaggi, la sua pagina e le sue necessità, ma non un piano o un esecutore suo. È
quello che i vecchi principi chiamavano un vocabolario, non un mondo.

Un'applicazione dice con che cosa finisce, `App M Msg R`, e aprirla è un passo del piano:
`(open a) : Cmd R`. Chi la apre va avanti con il suo risultato, tipato; lei chiede a nome di chi l'ha
aperta. Le applicazioni si chiamano così, come valori, e non per nome (D30).

## Le tavole

Un'applicazione si appende come *tavola*: una cartella con un modulo di bottega, `tavola.bot`, che le
dà un nome, un tasto dopo `C-z SPC` e le necessità. Quelle di Scalpello stanno in `tavole/`, quelle di
ciascuno in `~/.config/scalpello/tavole/`.

```racket
(define tavola
  (tavola-of "notes" "The notes in a directory: read them, open them, write a new one" "n"
             (list (root "notes" "the directory of the notes") agent)
             notes))
```

Una tavola non ha Emacs Lisp: tutto ciò che fa al mondo è chiedere, e può chiedere solo ciò che
dichiara. Lo decide `permitted?` in `affresco/tavola.bot`, con le sue prove (senza necessità non si
tocca niente); il guscio esegue e rifiuta il resto. Il kernel la controlla quando si appende, e i suoi
tasti non devono scontrarsi con nessun altro (`affresco/parete.bot`). `M-x scalpello-tavola-new` ne
comincia una intera; nel suo buffer `C-c C-c` la riappende e la apre (D27).

## Il banco

Una shell dove la riga è un termine di bottega (`core/banco.bot`, `C-z SPC b`). Il kernel la controlla
dopo ciò che la sessione ha dichiarato, prima che parta qualcosa; poi, secondo il tipo: le
dichiarazioni restano, un piano `Cmd A` si segue e la risposta si scrive come termine di `A`, dei
processi (`Proc`) girano e si vede ciò che scrivono.

```racket
❯ (into (cat "a.txt") (grep "u"))
  uno
  due
❯ (claim twice (→ Nat Nat)) (define (twice n) (* 2 n))
  declared twice
❯ (bind (glob "*.txt") (λ (fs) (ret (length fs))))
  1 : Nat
❯ (require "k8s.bot")
  declared k8s.bot
```

Le parole sono quelle di `mestica/shell.bot` (`git`, `ls`, `into`, `write-to`, `cd`, `glob`, `output`,
`lines`, `json-of`…) e di disegno. `require` porta un modulo dalla directory in cui si è: lo si tiene
col suo percorso intero, e quando il file cambia la riga dopo lo vede. La sessione è uno script, e
uno script si esegue da bash:

```
banco ci.banco            # bin/banco: 0 se ogni riga è andata bene; la prima che fallisce ferma
```

Uno script è lo stesso banco, `(script LINES)`, aperto come si apre ogni applicazione; da una riga si
può aprirne un altro e lavorare sul suo `Transcript` (D29).

## Disegno

Ciò che si costruisce, scritto come valori (`core/disegno.bot`): un `Container` e una `Dir` si fanno con
funzioni pure, e niente gira finché un piano non lo chiede.

```racket
(claim go-build (→ Dir String Dir))
(define (go-build src target)
  (pipe container
        (with-tool (package "go"))
        (with-env "CGO_ENABLED" "0")
        (with-dir "src" src)
        (with-workdir "src")
        (with-exec (list "go" "build" "-o" "../out/app" target))
        (dir-of "out")))

(bind (realize (go-build (host ".") "./cmd/api")) (λ (m) (export m "bin")))   ; in uno script
(open (disegno (go-build (host ".") "./cmd/api")))                            ; con la pagina
```

Una directory viene dal repository, da un pacchetto fissato dal suo `flake.lock`, o da un altro
container: il disegno è un grafo, e ciò che due container condividono si costruisce una volta. Un
disegno sbagliato (un percorso fuori dalla radice, il nome di una variabile) si rifiuta prima. Il
motore è un'espressione di Nix sempre uguale, che fa una derivazione per container: Nix non compare
nelle parole di disegno (D31).

## Un agente

Un agente, come Claude, entra dalla stessa gabbia con il Model Context Protocol: `M-x scalpello-mcp-start`
in un Emacs, e nel client MCP il comando `scalpello-mcp [NOME-DEL-DAEMON]`. Vede la pagina, tutto il
suo testo, preme i tasti che valgono, risponde alle domande; niente `eval`, niente file. Nel banco
entra solo se la persona l'ha detto (`M-x scalpello-tavola-set`, banco, `agents`, `yes`): lì scrive righe
come una persona, ognuna controllata dal kernel, fa `require` dei moduli che trova in un repository e
lavora dentro l'ambiente che gli danno.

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
