#lang scribble/manual
@(require racket/runtime-path "common.rkt" "elisp.rkt")
@(define-runtime-path limes "../core/limes.bot")
@(define-runtime-path layout "../affresco/layout.bot")

@title[#:tag "limes"]{Il limes}

Roma non sorvegliava l'impero campo per campo. Lungo il confine, che
chiamava @emph{limes}, teneva una fila di torri, ognuna a vista della
successiva. Chi stava sulla torre non sapeva che cosa accadesse nelle
città alle sue spalle, e non gli serviva: guardava la strada che passava
il confine, quanti carri arrivavano, quanti venivano respinti, quanto
restavano fermi alla barriera. Di notte bastava un fuoco, passato di
torre in torre, e a chi comandava arrivava per prima la notizia che
contava: tutto tranquillo, oppure dove.

La seconda applicazione di Scalpello si chiama Limes, ed è quella fila
di torri. È la pagina che chi è di turno apre per prima, e risponde a
due domande in quest'ordine: va tutto bene? e se no, dove fa male? I
servizi si guardano dal confine, cioè dal punto in cui li incontra chi
li usa, e i numeri vengono tutti da Prometheus. Si apre con @key{C-z SPC w}.

@section{I tre segnali}

Di un servizio visto dalla torre si misurano tre cose, quelle che chi fa
questo mestiere chiama RED: quante richieste arrivano (@emph{rate}),
quante falliscono (@emph{errors}), quanto ci mettono (@emph{duration}).

@(excerpt limes "signals")

I numeri sono interi, perché con gli interi @bottega[] sa ragionare:
richieste al minuto, errori su mille, millisecondi. E ogni misura può
mancare. Una sonda che non sa misurare un segnale non dice zero: non dice
niente, e la pagina lo riferisce così com'è.

@section{Soffrire, con la prova}

Un servizio soffre quando un segnale passa il suo limite. Nel modello
questo non è un aggettivo ma un dato con dentro una prova:

@(excerpt limes "findings")

Un @tt{Finding} non si può costruire senza la prova che il valore supera
il limite, e la condizione @tt{suffering} ne vuole almeno uno. È la
stessa forma delle transizioni del capitolo precedente: la pagina non può
dire che un servizio soffre senza dire di che cosa, e di quanto.

@(excerpt limes "conditions")

Le condizioni sono cinque, in ordine d'urgenza. Due meritano una parola.
@tt{silent} è il servizio a cui non arriva più nessuno: non ha errori
perché non ha richieste, e proprio per questo va detto prima di chi è
soltanto affaticato. @tt{blind} è il servizio di cui nessuna sonda misura
errori o durata: non si sa come sta, e dire «bene» sarebbe inventare.

@section{I peggiori in cima}

La pagina mette i servizi in ordine d'urgenza. Di questo ordinamento c'è
un teorema, ed è quello che a chi è di turno importa di più: mettere in
ordine non perde nessuno. Ciò che è stato letto è sulla pagina.

@(excerpt limes "worst-first")

@section{La pagina}

Il titolo è la risposta alla prima domanda. Se tutto va bene lo dice, e
la pagina finisce lì; altrimenti conta ciò che non va, dal più urgente.

@(excerpt limes "headline")

Come per le issue, le sessioni sono esempi che il kernel controlla, in
mondi scritti a mano: una sera tranquilla, una brutta notte, e un
Prometheus che non risponde.

@(excerpt limes "worlds")

@(excerpt limes "examples")

L'ultimo esempio conta quanto gli altri. Se Prometheus non risponde la
pagina non fa finta che vada tutto bene; e se una lettura c'era già la
tiene, dicendo nel titolo che è vecchia e perché.

@section{Il posto di ogni cosa}

Una pagina ha due domande che non c'entrano l'una con l'altra: che cosa
c'è scritto, e dove sta. Chi scrive un'applicazione dovrebbe rispondere
solo alla prima. Limes è la prima applicazione che lo fa, con i
componenti di @tt{affresco/layout.bot}:

@(excerpt layout "components")

Una cella è un testo con un @emph{tono}: neutro, buono, attenzione,
cattivo, spento. Il tono dice che cosa il testo significa, non di che
colore è. Una voce di tabella ha la sua riga di celle e, sotto, le righe
di dettaglio che compaiono quando è aperta. In Limes un servizio si
scrive così, e non c'è una larghezza in tutta la pagina:

@(excerpt limes "tones")

Il resto si fa su altri due piani, una volta per tutte le applicazioni.
La @emph{geometria} è dell'affresco, in bottega: dai componenti alle righe
della pagina, con ogni colonna larga quanto la sua cella più larga. Per
questo il testo che si legge in Emacs è, carattere per carattere, quello
delle sessioni dimostrate; e per questo un nome lungo come quelli veri di
Traefik allarga la colonna per tutti invece di finire addosso alla
parola che lo segue.

@(excerpt layout "facts")

La @emph{pittura} è di Emacs: a ogni tono la sua faccia, secondo una
tabella che vale per tutte le applicazioni, @tt{scalpello-app-tone-faces}.
È il foglio di stile. Cambiarlo cambia i colori di ogni pagina e non
sposta una lettera, e un test lo controlla. Le facce sono quelle che Ocra
colora come esiti, e resta vera la regola di Ocra: un esito è sempre una
parola, mai soltanto un colore.

Questo non tocca il modo in cui il modello cambia. Un componente è una
funzione da dati a un pezzo di pagina: non ha uno stato suo, né un giro
suo. Con gli stessi componenti sono scritte ora le issue e la pagina
delle opere su più cluster (@key{C-z k}), che ha chiesto al vocabolario
una cosa sola in più: una riga con i nomi delle colonne.

@section{Le promesse, dal confine}

Sapere quale servizio soffre non basta: chi è di turno vuole sapere che
cosa è in gioco. Le opere, nel loro repository, dichiarano che cosa
promettono e di quali componenti hanno bisogno: «vendere» vuole le api e
la cassa. È scritto una volta sola, nella carta delle opere, e si guarda
da due parti: dai cluster, per sapere se ogni componente è dichiarato e
risponde, e da qui, dal confine, per sapere se qualcuno di quelli soffre
dove lo incontrano gli utenti.

@(excerpt limes "pledges")

Una promessa è @emph{a rischio} se un servizio che le serve soffre o non
riceve più nessuno; @emph{senza garante} se uno non si vede, perché al
confine non c'è o nessuna sonda lo misura; altrimenti @emph{tiene}. Come
per i servizi, non si può dire che una promessa è a rischio senza dire
per colpa di chi. Sulla pagina stanno sotto il titolo, le più urgenti
per prime, e il titolo le conta prima dei servizi.

Perché i nomi tornino, una sonda può dire come dal nome che Prometheus
conosce si ricava quello che conoscono le opere: è la sua
@tt{:component}. Le promesse sono un'impostazione della tavola
(@tt{tavole/limes}), scritte come le scrive la carta delle opere.

@section{Le sonde}

I numeri vengono dalle @emph{sonde}: ognuna è un dato, con un nome,
l'etichetta che distingue un servizio dall'altro, e fino a tre domande
per Prometheus. Come si chiede e come si legge la risposta è scritto in
bottega, come piano sulle richieste dell'SDK: un URL, l'orologio, il JSON.
Tutte le domande partono insieme, e tutte portano lo stesso istante.

@headed-table['("Domanda" "Che cosa risponde" "Che cosa ne fa bottega")
 (list @tt{:rate} "richieste al secondo" "richieste al minuto, arrotondate in su")
 (list @tt{:errors} "richieste fallite al secondo" "errori su mille richieste")
 (list @tt{:duration} "il 95º percentile, in secondi" "millisecondi")]

La prima sonda è Traefik, che in un cluster sta al confine: ciò che vede
lui è ciò che vedono gli utenti. Un'altra torre sul limes (un altro
ingress, una mesh, un sondaggio da fuori) è un'altra voce
dell'impostazione @tt{probes} della tavola; una sonda che lascia fuori una domanda
semplicemente non misura quel segnale. Prometheus scrive i valori con la
virgola, e bottega ha soltanto i naturali: un valore si legge come decimale
esatto (@tt{mestica/decimal.bot}), e se ne ricava il numero intero, con un
arrotondamento che è lo stesso su ogni macchina. «NaN» e «+Inf» non sono
misure. Nel mondo finto Prometheus risponde JSON, e la sessione di bottega
passa per tutto: la risposta, i decimali, le letture, la pagina. Nei test
di Emacs Prometheus è una funzione al posto della richiesta di un URL, e
la pagina che Emacs disegna dalla brutta notte deve essere, carattere per
carattere, quella che bottega ha dimostrato.

Poi c'è il confine vero. A ogni modifica, su GitHub, un cluster kind
riceve un Traefik con due strade, una verso un servizio che risponde e
una verso una porta dove non c'è nessuno, e un Prometheus che lo
interroga ogni due secondi; Emacs fa alla sonda le sue domande vere e
controlla la pagina. La prima volta il confine vero ha insegnato una
cosa che il mondo finto non poteva: il servizio rotto falliva il 100,4%
delle richieste. Errori e richieste erano stati chiesti a un istante di
distanza, e non tornavano. Da allora una lettura è un istante solo: tutte
le domande di una lettura portano la stessa ora.

@section{Che cosa emerge}

Con questa le cose scritte sopra l'SDK sono tre: le issue, le opere sui
cluster, Limes. Si somigliano poco, e proprio per questo ciò che
ritorna in tutte vale la pena di guardarlo.

@itemlist[
  @item{@bold{Il confine.} Dal mondo arriva un dato qualunque, e diventa
        un valore del modello solo se ne ha la forma; altrimenti si dice
        che cosa non va. Le issue e le letture lo facevano con le
        stesse righe, copiate: ora quelle righe stanno fra le mestiche
        (@tt{mestica/boundary.bot}), e un'applicazione scrive solo come si
        riconosce un elemento.}
  @item{@bold{Il valore con la prova.} Una transizione ammessa, un cambio
        che le regole permettono, un segnale oltre il limite: un
        controllo che risponde sì consegna la prova, e solo ciò che ha
        la prova arriva al mondo o alla pagina.}
  @item{@bold{Chi sta fuori dichiara che cosa copre.} L'adattatore del
        repository dice quali aspetti sa scrivere, la sonda quali segnali
        sa misurare. Ciò che non è dichiarato non si presume: è
        «inesprimibile» in un caso, «cieco» nell'altro.}
  @item{@bold{L'elenco che si apre.} Righe con una chiave, @key{RET} che
        ne apre una, @key{g} che rilegge: le issue, Limes e le opere
        hanno la stessa pagina, e ora è dell'affresco, insieme al posto di
        ogni cosa (@tt{affresco/layout.bot}).}
  @item{@bold{Il mondo finto.} Sessioni dimostrate, e un test che
        confronta ciò che è dimostrato con ciò che Emacs fa davvero: tre
        volte lo stesso test.}]

@section{Che cosa non c'è ancora}

Dell'allineamento ci sono esempi, non un teorema: per bottega le
stringhe vengono da fuori, e ciò che si può dimostrare per ogni tabella
è la parte fatta di numeri, che non è ancora scritta. Il vocabolario dei
componenti è piccolo (intestazione, nota, tabella con dettagli) e cresce
solo quando una pagina vera lo chiede. L'obiettivo è uno per tutti i
servizi. La pagina si rilegge quando lo si
chiede, con @key{g}: Prometheus non avvisa nessuno, risponde e basta. Da una riga non si arriva
ancora alla domanda che l'ha prodotta, né a un intervallo di tempo
diverso. La pagina delle opere per ora guarda soltanto: cambiare ciò che
è dichiarato si fa ancora chiamando una funzione.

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
