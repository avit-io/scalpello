#lang scribble/manual
@(require racket/runtime-path "comune.rkt" "elisp.rkt")
@(define-runtime-path comandi "../cuore/comandi.rkt")

@title[#:tag "comando"]{Il primo comando}

Un arco di pietra non sta in piedi finché non è chiuso. Per costruirlo i
muratori montavano prima la centina: un'armatura di legno con la forma
dell'arco, su cui posare i conci uno dopo l'altro. La centina non giudica
le pietre e non le rifiuta. Le tiene dove devono stare, e a chi lavora
dice con la sua sola forma dove va la prossima. Quando l'ultimo concio è
al suo posto la si toglie, e l'arco regge da sé.

L'SDK di Scalpello vuole essere una centina. È scritto in @bottega[],
nella cartella @tt{emacs/}, e serve a scrivere comandi di Emacs in una
lingua con i tipi dipendenti senza che chi scrive debba dimostrare
niente: le prove ci sono, ma le ha fatte l'SDK una volta, e il lavoro
noioso (trovare i posti nel testo, metterli in ordine, controllare che
due modifiche non si pestino) lo fa lui. Questo capitolo è un tutorial:
si scrive un comando, lo si prova, lo si porta in Emacs, gli si dà un
tasto.

@section{Dire che cosa, e dove}

Il comando sarà @tt{avvolgi}: mette fra parentesi la regione. In
bottega un comando è un dato, una lista di modifiche, e ogni modifica dice
@emph{dove} con un luogo che ha un nome.

@(brano comandi "avvolgi")

Le prime tre righe sono il comando, per intero. Non c'è un numero, e non
c'è una prova: @tt{inizio-regione} e @tt{fine-regione} sono luoghi che
l'SDK sa trovare da sé. Non importa nemmeno l'ordine in cui le due
modifiche sono scritte, né che la prima sposti il testo su cui lavora la
seconda: tutti i luoghi di un comando parlano del buffer com'era quando è
stato osservato, e l'SDK esegue le modifiche dal fondo verso la testa,
così nessuna sposta le altre.

I luoghi sono pochi, e sono quelli di cui in Emacs si parla ogni giorno.

@tabella['("Luogo" "Dov'è")
 (list @tt{qui} "il punto")
 (list @tt{in-testa}  "l'inizio del buffer")
 (list @tt{in-fondo} "la fine del buffer")
 (list @elem{@tt{inizio-riga}, @tt{fine-riga}} "i due capi della riga del punto")
 (list @elem{@tt{inizio-regione}, @tt{fine-regione}} "i due capi della regione, in ordine, ovunque sia il segno")
 (list @elem{@tt{(prima k luogo)}, @tt{(dopo k luogo)}} "k caratteri prima o dopo un altro luogo; ai bordi del buffer ci si ferma")]

Le modifiche sono tre: @tt{(inserisci-a luogo testo)},
@tt{(cancella-fra luogo luogo)} e @tt{(sostituisci-fra luogo luogo testo)}.
I due luoghi di un tratto si possono dare in qualunque ordine.

@section{Un esempio che il kernel controlla}

Le ultime due righe del brano sono un esempio, e sono anche un teorema.
@tt{prova} esegue un comando su un buffer finto, scritto a mano: nel
testo un @tt{|} segna il punto, e due @tt{|} segnano la regione, con il
segno al primo e il punto al secondo. L'esempio afferma che @tt{avvolgi},
su quel buffer, lascia quel testo; e @tt{auto} lo dimostra facendo girare
il comando. È lo stesso patto del libro di garzoncello: ciò che si legge
è stato calcolato, non ricopiato.

Se il comando facesse un'altra cosa, o se l'esempio fosse sbagliato, il
modulo non passerebbe, e l'errore direbbe che cosa è uscito davvero. Con
le parentesi quadre al posto delle tonde, nell'esempio:

@verbatim|{
avvolge: refl: expected (≡ "ciao (mondo)" "ciao [mondo]"),
               found    (≡ "ciao (mondo)" "ciao (mondo)")
}|

Il primo testo è quello che il comando ha prodotto; il secondo è quello
che ci si aspettava.

@section{Quando il comando non può}

Un comando sulla regione non ha senso se il segno non c'è. Non serve
pensarci: l'SDK se ne accorge mentre cerca i luoghi, e il comando si
rifiuta per intero invece di fare metà del lavoro. Anche questo si può
scrivere come esempio.

@(brano comandi "senza-segno")

Lo stesso accade se due modifiche toccano lo stesso tratto, per esempio
se si cancella una riga e insieme si scrive qualcosa in mezzo a quella
riga. Quale delle due dovrebbe vincere non è chiaro, e l'SDK non
sceglie: risponde @tt{"rifiutato: due modifiche toccano lo stesso tratto"}
e non tocca il testo. In Emacs i due rifiuti diventano un messaggio nella
riga in fondo.

@section{In Emacs}

La ricetta «ricompila i cuori» del banco (@tasto{C-z r}), o
@tt{make cuore}, passa i moduli al kernel e, se tutte le prove tengono,
li compila in Emacs Lisp. Il comando arriva in Emacs come il dato che è, e
gli esempi dimostrati restano scritti, con il loro enunciato, in testa al
file compilato. Resta da dargli il vestito di un comando di Emacs, in
@tt{lisp/scalpello-comandi.el}:

@verbatim|{
(defun scalpello-avvolgi ()
  "Mette la regione fra parentesi."
  (interactive)
  (scalpello-emacs-comando (scalpello-comandi-cuore-avvolgi)))
}|

@tt{scalpello-emacs-comando} è il guscio dell'SDK. Osserva il buffer
vero, passa comando e osservazione al cuore, e ne riceve i ritocchi già
in ordine, dal fondo verso la testa; poi li esegue. Qui sotto la stessa
cosa tre volte: sul buffer finto, in un buffer vero, e i ritocchi che il
cuore consegna al guscio.

@elisp|{
(scalpello-emacs-prova-prova (scalpello-comandi-cuore-avvolgi) "ciao |mondo|")
(with-temp-buffer
  (insert "ciao mondo")
  (set-mark 6)
  (goto-char 11)
  (scalpello-avvolgi)
  (buffer-string))
(with-temp-buffer
  (insert "ciao mondo")
  (set-mark 6)
  (goto-char 11)
  (scalpello-emacs-comando-esegui (scalpello-comandi-cuore-avvolgi)
                                  (scalpello-emacs-osserva)))
}|

Il buffer finto e il guscio usano la stessa funzione del cuore, e i test
di Scalpello controllano, caso per caso, che diano lo stesso testo: ciò
che un esempio dimostra in bottega è ciò che accade in Emacs. Il guscio
aggiunge due cortesie. Il punto resta attaccato al suo carattere, anche
se intorno il testo cambia; e le modifiche di un comando sono una cosa
sola per @tasto{C-/}, che le annulla tutte insieme.

@section{Il tasto}

I tasti di Scalpello sono scritti due volte: in
@tt{lisp/scalpello-tasti.el}, dove Emacs li legge, e in
@tt{emacs/tasti.rkt}, dove sono una lista di legami con la prova che
nessuna sequenza è il principio di un'altra. La prova non la scrive
nessuno: si aggiunge una riga alla lista,

@verbatim|{
(lega (cz "(") "scalpello-avvolgi")
}|

e @tt{auto} calcola gli urti. Se ce ne fossero, l'errore li nominerebbe.
Legando un comando a @tasto{C-z p}, che è già il principio di
@tasto{C-z p f} e dei suoi fratelli, il kernel risponde con la lista di
ciò che ha trovato al posto della lista vuota:

@verbatim|{
scalpello: refl: expected (≡ (:: "C-z p f urta C-z p"
                             (:: "C-z p s urta C-z p" …)) nil)
}|

Un test tiene insieme le due scritture: per ogni legame della mappa
dimostrata, il tasto in Emacs deve portare a quel comando.

@section{Dove l'SDK chiede aiuto}

Quasi sempre i luoghi con un nome bastano. Per quando non bastano c'è una
porta, @tt{scelto}: un luogo che l'SDK non conosce e che gli si deve
indicare. Qui l'SDK non può fare da sé, e lo dice. Scrivendo un buco al
posto della risposta,

@verbatim|{
(inserisci-a (scelto (λ (v) TODO)) "x")
}|

bottega mostra che cosa viene chiesto:

@verbatim|{
strano: TODO
  v : Vista
  ──────────
  (Pos (Vista.taglia v))
}|

Si ha in mano una vista del buffer, e serve una posizione di quel buffer:
uno scarto dall'inizio, insieme alla prova che non va oltre la fine. Ci
sono tre modi di rispondere, dal più comodo al più esigente. Il primo è
partire da una posizione che la vista ha già, come @tt{(Vista.punto v)}.
Il secondo è dare un numero qualunque e lasciare che l'SDK lo porti dentro
il testo: @tt{(entro (Vista.taglia v) 3)} è il terzo carattere, o la fine
se il buffer è più corto, e non c'è niente da dimostrare. Il terzo è
costruire la posizione a mano, @tt{(pos 3 TODO)}, e allora bottega chiede
la prova per esteso:

@verbatim|{
  v : Vista
  ──────────
  (So (≤? 3 (Vista.taglia v)))
}|

Questa, così com'è, non si può dimostrare, ed è giusto: non tutti i
buffer hanno tre caratteri. Il buco ha fatto il suo mestiere, che è far
vedere la domanda prima di rispondere; e la risposta onesta è la seconda,
@tt{entro}. La terza strada resta aperta per chi ha davvero in mano una
ragione, e la scrive come prova.

@section{Gli altri comandi}

Con le stesse poche parole sono scritti gli altri comandi di
@tt{cuore/comandi.rkt}, ciascuno con i suoi esempi.

@(brano comandi "altri")

@section{Che cosa non c'è ancora}

Un comando, per ora, non può guardare il testo: sa dove sono i luoghi, ma
non che cosa c'è scritto, e quindi non si può ancora scrivere «duplica la
riga» o «togli il commento se c'è». È il prossimo strato, e verrà quando
un comando lo chiederà. Il buffer finto restituisce il testo e non dice
dove resta il punto. E i teoremi su ogni testo possibile restano fuori
portata, perché per bottega le stringhe vengono da fuori: gli esempi,
però, si dimostrano tutti.

@section{Esercizi}

@itemlist[#:style 'ordered
  @item{Si scriva @tt{virgoletta}, che mette la regione fra virgolette
        doppie, con un esempio. Quante righe di @tt{avvolgi} cambiano?}

  @item{Si scriva @tt{cancella-riga}, che svuota la riga del punto senza
        togliere l'a capo, e un esempio su un testo di tre righe con il
        punto nella seconda.}

  @item{Si scriva un comando con due modifiche: una cancella dalla
        testa del buffer al punto, l'altra inserisce @tt{"x"} un carattere
        prima del punto. Prima di provarlo, si dica che cosa risponderà
        @tt{prova} su @tt{"abc|def"}; poi si scriva l'esempio e si guardi
        se il kernel è d'accordo.}

  @item{Si leghi @tt{virgoletta} a @tasto{C-z "} nella mappa di
        @tt{emacs/tasti.rkt}, e poi, per vedere l'errore, a
        @tasto{C-z p}.}

  @item{In @tt{emacs/comando.rkt} si cerchi @tt{va-prima?}, che decide
        l'ordine in cui il guscio esegue i ritocchi. Perché, a pari
        inizio, chi toglie un tratto va prima di chi inserisce? Si
        scriva l'esempio che lo mostra.}]
