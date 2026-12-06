#lang scribble/manual
@(require "common.rkt")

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

@section[#:tag "dimostrare"]{Che cosa si dimostra, e che cosa no}

Un teorema non fa apparire un file. Bottega dimostra cose sui dati: su un
piano, su una richiesta, su ciò che un modello fa di una risposta. Non
dimostra che il mondo obbedisca: che un processo parta, che un file venga
scritto, che un cluster si allinei, che Prometheus risponda. Quelle cose
le fa Emacs, e si sanno soltanto guardando com'è andata.

Ogni garanzia di Scalpello ha uno di quattro gradi, e conviene dire sempre
quale.

@headed-table['("Grado" "Che cosa vuol dire")
 (list @bold{dimostrato} "il kernel lo ha controllato, per ogni valore possibile o su un fatto calcolato")
 (list @bold{controllato mentre gira} "una risposta del mondo diventa un valore del modello solo se ne ha la forma; altrimenti si dice perché")
 (list @bold{provato} @elem{un test confronta ciò che è dimostrato con ciò che Emacs fa davvero; vale per i casi provati})
 (list @bold{fidato} "nessuno lo controlla: va tenuto piccolo")]

@subsection{Piano per piano}

@bold{@tt{sdk/}}, ciò che Emacs offre. È dimostrato, per ogni buffer: che
una posizione cade dentro il testo, perché un @tt{Pos n} porta con sé la
prova; che @tt{within}, @tt{backward} e @tt{forward} non ne escono mai; che
una regione ha gli estremi in ordine e non perde né inventa caratteri.
Delle modifiche di un comando è dimostrato che al guscio arriva soltanto un
piano in cui nessuna tocca il tratto di un'altra, in un ordine che non le
fa scivolare. Della mappa dei tasti, che nessuna sequenza è l'inizio di
un'altra. @emph{Non} è dimostrato che la vista osservata sia il buffer
vero: la compone il guscio, che è fidato, e i numeri fuori misura vengono
riportati dentro. Né che Emacs esegua le modifiche come dice: lo fa lui,
dentro un'unica modifica annullabile. Che il buffer finto e quello vero
diano lo stesso testo è provato, sui casi dei test.

Le richieste che si possono fare a Emacs (@tt{sdk/request.bot}) danno
garanzie per assenza, che non c'è bisogno di dimostrare: nessuna cancella un
file, nessuna passa una riga a una shell (un programma riceve i suoi
argomenti come lista), e un file è sempre un luogo dentro una radice data
all'avvio. Che i nomi di un luogo non escano dalla radice lo controlla il
guscio mentre gira, in un punto solo; che ogni richiesta faccia ciò che
dice è fidato, e provato una volta per tipo di richiesta.

@bold{@tt{mestica/}}, ciò che si lavora da Emacs. Il confine è controllato
mentre gira: un dato del mondo diventa un valore solo se ne ha la forma,
e un elenco o è giusto per intero o non è un elenco. Di questo oggi ci sono
fatti su esempi, non leggi per ogni dato. Lo stesso per ciò che vive
altrove: in attesa, non letto, letto, vecchio. Il piano comune
(@secref["piano"]) è la promessa più forte che si possa fare onestamente:
le sue leggi valgono per @emph{ogni} elenco di risposte, rifiuti compresi.
È dimostrato che un controllo che dice no ferma il piano con il suo
perché, e dopo non si chiede più niente; e così un rifiuto di Emacs. Su un
piano scritto sopra, il cambio di un'opera, è dimostrato per ogni risposta
che il commit si chiede solo dopo una rilettura uguale a ciò che si
voleva, e che altrimenti si chiede di disfare. Si dimostra com'è fatto il
piano, qualunque cosa il mondo risponda; non che il mondo risponda, né
che risponda il vero.

@bold{@tt{affresco/}}, la forma di un'applicazione. La geometria della
pagina ha fatti su esempi. Una sessione nel mondo finto è un fatto su
@emph{una} storia, scritta a mano: dice che con quelle risposte si vede
quella pagina, non che si vedrà con ogni risposta.

@bold{Le opere}, in @tt{core/}, portano la prova dentro i dati: una
transizione di una issue è ammessa per costruzione, e solo una transizione
diventa una richiesta nel piano; un cambio di un'opera rispetta le regole ed è
esprimibile dall'adattatore, e solo un cambio così si scrive; un servizio
@emph{soffre} solo con la prova di quale segnale ha passato il limite.
Mettere i peggiori in cima non perde nessuno, per ogni elenco.

@subsection{Quando il mondo non fa la sua parte}

Un fallimento non sfugge al modello: torna come messaggio, e il modello ha
un tipo per tenerlo (non letto, vecchio, ascolto finito, illeggibile con il
perché). Quando si scrive, si rilegge ciò che è stato scritto e lo si
confronta con ciò che si voleva, prima del commit. Che il piano lo faccia è
dimostrato; che la rilettura dica il vero è un controllo, non una prova, e
se non torna non si va avanti: si disfa.

@subsection{Su che cosa ci si fida}

Il kernel di bottega. Il backend che porta un modulo in Emacs Lisp, che
toglie soltanto i tipi e le prove. Il guscio in Emacs Lisp, che è tenuto
sottile apposta. Ed Emacs. Tutto il resto, se è detto dimostrato, lo è
(@secref["D20"]).
