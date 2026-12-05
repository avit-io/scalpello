#lang scribble/manual
@(require racket/runtime-path "common.rkt" "elisp.rkt")
@(define-runtime-path perimeter "../core/perimeter.rkt")

@title[#:tag "perimetro"]{La ronda sulle mura}

Di notte la città non si sorvegliava casa per casa. La guardia faceva il
giro delle mura e si fermava alle porte: da lì passava tutto ciò che
entrava e usciva, e bastava guardare lì per sapere se la città stava
bene. Una porta dove i carri si accalcavano, una dove non passava più
nessuno, una dove qualcuno veniva respinto: erano le tre cose da
riferire al capitano, e il capitano, prima di ogni altra, voleva
sentirne una sola, «tutto tranquillo».

La seconda applicazione di Scalpello è quella ronda. È la pagina che chi
è di turno apre per prima, e risponde a due domande in quest'ordine: va
tutto bene? e se no, dove fa male? I servizi si guardano dal
@emph{perimetro}, cioè dal punto in cui li incontra chi li usa, e i
numeri vengono tutti da Prometheus. Si apre con @key{C-z w}.

@section{I tre segnali}

Di un servizio visto dalla porta si misurano tre cose, quelle che chi fa
questo mestiere chiama RED: quante richieste arrivano (@emph{rate}),
quante falliscono (@emph{errors}), quanto ci mettono (@emph{duration}).

@(excerpt perimeter "signals")

I numeri sono interi, perché con gli interi @bottega[] sa ragionare:
richieste al minuto, errori su mille, millisecondi. E ogni misura può
mancare. Una sonda che non sa misurare un segnale non dice zero: non dice
niente, e la pagina lo riferisce così com'è.

@section{Soffrire, con la prova}

Un servizio soffre quando un segnale passa il suo limite. Nel modello
questo non è un aggettivo ma un dato con dentro una prova:

@(excerpt perimeter "findings")

Un @tt{Finding} non si può costruire senza la prova che il valore supera
il limite, e la condizione @tt{suffering} ne vuole almeno uno. È la
stessa forma delle transizioni del capitolo precedente: la pagina non può
dire che un servizio soffre senza dire di che cosa, e di quanto.

@(excerpt perimeter "conditions")

Le condizioni sono cinque, in ordine d'urgenza. Due meritano una parola.
@tt{silent} è il servizio a cui non arriva più nessuno: non ha errori
perché non ha richieste, e proprio per questo va detto prima di chi è
soltanto affaticato. @tt{blind} è il servizio di cui nessuna sonda misura
errori o durata: non si sa come sta, e dire «bene» sarebbe inventare.

@section{I peggiori in cima}

La pagina mette i servizi in ordine d'urgenza. Di questo ordinamento c'è
un teorema, ed è quello che a chi è di turno importa di più: mettere in
ordine non perde nessuno. Ciò che è stato letto è sulla pagina.

@(excerpt perimeter "worst-first")

@section{La pagina}

Il titolo è la risposta alla prima domanda. Se tutto va bene lo dice, e
la pagina finisce lì; altrimenti conta ciò che non va, dal più urgente.

@(excerpt perimeter "headline")

Come per le issue, le sessioni sono esempi che il kernel controlla, in
mondi scritti a mano: una sera tranquilla, una brutta notte, e un
Prometheus che non risponde.

@(excerpt perimeter "worlds")

@(excerpt perimeter "examples")

L'ultimo esempio conta quanto gli altri. Se Prometheus non risponde la
pagina non fa finta che vada tutto bene; e se una lettura c'era già la
tiene, dicendo nel titolo che è vecchia e perché.

@section{Le sonde}

Dal modello non si vede da dove vengono i numeri. Li porta un servizio
solo del guscio, @tt{"perimeter/read"}, e dietro ci sono le
@emph{sonde}: ognuna è un dato, con un nome, l'etichetta che distingue un
servizio dall'altro, e fino a tre domande per Prometheus.

@headed-table['("Domanda" "Che cosa risponde" "Che cosa ne fa il guscio")
 (list @tt{:rate} "richieste al secondo" "richieste al minuto, arrotondate in su")
 (list @tt{:errors} "richieste fallite al secondo" "errori su mille richieste")
 (list @tt{:duration} "il 95º percentile, in secondi" "millisecondi")]

La prima sonda è Traefik, che in un cluster sta alla porta: ciò che vede
lui è ciò che vedono gli utenti. Un'altra guardia sul perimetro (un altro
ingress, una mesh, un sondaggio da fuori) è un'altra voce in
@tt{scalpello-perimeter-probes}; una sonda che lascia fuori una domanda
semplicemente non misura quel segnale. Nei test Prometheus è una
funzione, e la pagina che Emacs disegna dalla brutta notte deve essere,
carattere per carattere, quella che bottega ha dimostrato.

@section{Che cosa emerge}

Con questa le cose scritte sopra l'SDK sono tre: le issue, le opere sui
cluster, la ronda. Si somigliano poco, e proprio per questo ciò che
ritorna in tutte vale la pena di guardarlo.

@itemlist[
  @item{@bold{Il confine.} Dal mondo arriva un dato qualunque, e diventa
        un valore del modello solo se ne ha la forma; altrimenti si dice
        che cosa non va. Le issue e le letture lo fanno con le stesse
        righe, copiate: è il primo pezzo che l'SDK deve prendersi.}
  @item{@bold{Il valore con la prova.} Una transizione ammessa, un cambio
        che le regole permettono, un segnale oltre il limite: un
        controllo che risponde sì consegna la prova, e solo ciò che ha
        la prova arriva al mondo o alla pagina.}
  @item{@bold{Chi sta fuori dichiara che cosa copre.} L'adattatore del
        repository dice quali aspetti sa scrivere, la sonda quali segnali
        sa misurare. Ciò che non è dichiarato non si presume: è
        «inesprimibile» in un caso, «cieco» nell'altro.}
  @item{@bold{L'elenco che si apre.} Righe con una chiave, @key{RET} che
        ne apre una, @key{g} che rilegge: le issue e la ronda hanno la
        stessa pagina, ed è il secondo pezzo da portare nell'SDK.}
  @item{@bold{Il mondo finto.} Sessioni dimostrate, e un test che
        confronta ciò che è dimostrato con ciò che Emacs fa davvero: tre
        volte lo stesso test.}]

@section{Che cosa non c'è ancora}

L'obiettivo è uno per tutti i servizi. La pagina si rilegge quando lo si
chiede, e aspetta Prometheus mentre lo fa. Da una riga non si arriva
ancora alla domanda che l'ha prodotta, né a un intervallo di tempo
diverso. Le sonde non sono ancora state provate contro un Traefik vero:
il giro su kind, che per le opere c'è già, qui manca. E la ronda non sa
niente delle opere: quando saprà che «vendere» ha bisogno della cassa,
potrà dire non solo quale porta soffre, ma quale promessa è in pericolo.

@section{Esercizi}

@itemlist[#:style 'ordered
  @item{Si aggiunga un mondo finto in cui tutti i servizi sono
        @tt{blind}, e la sessione che ne viene. Che cosa dice il titolo?
        È la risposta giusta alla prima domanda?}

  @item{Si cambi @tt{near?} perché «vicino» voglia dire nove decimi del
        limite. Quali esempi il kernel non accetta più, e che cosa
        mostra al loro posto?}

  @item{Si scriva una sonda per un servizio di cui Prometheus conosce
        solo le richieste. Che condizione avrà, e perché non @tt{fine}?}]
