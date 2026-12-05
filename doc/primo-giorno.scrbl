#lang scribble/manual
@(require "comune.rkt" "elisp.rkt")

@title[#:tag "primo-giorno"]{Il primo giorno}

Cennino Cennini, nel suo libro dell'arte, non mette subito in mano al
garzone un pennello. Gli dà una tavoletta di bosso, preparata con osso
macinato, e uno stile d'argento, e gli dice di disegnarci sopra ogni
giorno: quando la tavoletta è piena la si raschia e si ricomincia. Non è
un esercizio di bravura. Serve a far entrare nella mano poche cose
semplici, finché la mano le fa da sola e la testa resta libera per il
resto.

Emacs ha poche cose semplici di questo genere, e questo capitolo le
mette in fila. Sono le astrazioni su cui tutto il resto è costruito: chi
le ha capite può aprire qualunque comando, qualunque pacchetto, qualunque
file di Scalpello, e riconoscere di che cosa è fatto. Gli esempi sono
valutati da Emacs, come sempre in queste pagine; ma il primo giorno
conviene soprattutto premere i tasti.

@section{La tavoletta: il buffer}

Il buffer è il testo su cui si lavora. Non è il file: è una sua copia in
memoria, che si può cambiare quanto si vuole senza che il disco ne sappia
niente. Quando si apre un file, con @tasto{C-x C-f}, Emacs crea un buffer
e ci versa dentro il contenuto del file; si dice che il buffer
@emph{visita} il file. Quando si salva, con @tasto{C-x C-s}, fa il
cammino inverso. Fra le due cose il file resta com'era, e un asterisco
nella riga di stato avverte che il buffer se n'è allontanato.

Molti buffer, però, non visitano nessun file. Appena aperto, Emacs ne ha
già alcuni:

@elisp|{
(buffer-name)
(mapcar #'buffer-name (buffer-list))}|

@tt{*scratch*} è la tavoletta di Cennini: un buffer per provare, che non
si salva da nessuna parte. @tt{*Messages*} raccoglie tutto ciò che Emacs
ha detto nella riga in fondo, per chi se lo fosse perso. I nomi con lo
spazio davanti sono buffer di servizio, che Emacs nasconde. Più avanti si
incontreranno buffer di ogni genere: l'elenco di una cartella (dired),
lo stato di git (magit), l'esito di una compilazione, il prompt di
Racket. Sono tutti buffer, e su tutti valgono gli stessi movimenti, la
stessa ricerca, gli stessi tasti per copiare. È la prima ragione per cui
Emacs si impara una volta sola.

@tasto{C-x b} passa a un altro buffer scrivendone il nome, @tasto{C-x k}
lo chiude. Un buffer chiuso non è un file cancellato: è soltanto la copia
in memoria che se ne va.

@section{Dove si scrive: il punto, il segno, la regione}

Dentro un buffer c'è sempre un posto in cui si sta scrivendo, ed Emacs lo
chiama @emph{punto}. Il punto non sta su un carattere ma @emph{fra} due
caratteri, ed è un numero: il primo posto del buffer vale 1.

@elisp|{
(with-temp-buffer
  (insert "macinare i colori")
  (goto-char (point-min))
  (forward-word)
  (list (point) (buffer-substring (point-min) (point))))}|

Dopo una parola in avanti, il punto è a 9: fra la «e» di «macinare» e lo
spazio. Il cursore che si vede sullo schermo è soltanto il modo in cui il
punto si mostra.

Il @emph{segno} è un secondo posto, che si lascia dove si vuole con
@tasto{C-SPC} e poi si dimentica. Tutto ciò che sta fra il segno e il
punto è la @emph{regione}: ciò che negli altri programmi si chiama
selezione. Molti comandi, se c'è una regione accesa, lavorano su quella;
altrimenti lavorano sulla riga o sulla parola. Il segno ha anche una
seconda vita, più discreta: Emacs lo lascia da sé prima dei salti lunghi,
e @tasto{C-u C-SPC} riporta indietro, di salto in salto.

@section{Dove si guarda: la finestra e il frame}

Il buffer è il testo; la @emph{finestra} è il riquadro in cui lo si
guarda. Le due cose sono separate: lo stesso buffer può stare in due
finestre, magari in due punti lontani dello stesso file, e un buffer può
esistere senza essere mostrato da nessuna finestra.

@elisp|{
(selected-window)
(window-buffer (selected-window))}|

Le finestre si dividono e si richiudono con quattro tasti, che conviene
imparare subito: @tasto{C-x 2} divide in alto e in basso, @tasto{C-x 3} a
sinistra e a destra, @tasto{C-x o} passa all'altra finestra,
@tasto{C-x 1} tiene soltanto quella in cui ci si trova, @tasto{C-x 0}
chiude quella in cui ci si trova. Chiudere una finestra non chiude il
buffer, che resta lì, in attesa.

Ciò che il sistema operativo chiama finestra, Emacs lo chiama
@emph{frame}: nel terminale è tutto lo schermo. Il nome confonde, ma
l'ordine è semplice. Un frame contiene finestre, ogni finestra mostra un
buffer, ogni buffer ha il suo punto. Chi viene da tmux riconoscerà la
forma: il frame è la finestra di tmux, le finestre di Emacs sono i suoi
pannelli. Scalpello lascia a tmux le sessioni e i progetti, e usa le
finestre di Emacs per guardare due cose dello stesso progetto insieme.

@section{Dove si chiede: il minibuffer}

L'ultima riga in basso è a sua volta un buffer, piccolo: il
@emph{minibuffer}. È lì che Emacs fa le domande (quale file? quale
buffer? quale comando?) e lì che si risponde. Con vertico, in Scalpello,
le risposte possibili compaiono in una lista sopra la riga, e si
restringono a ogni lettera scritta.

E qui sta il tasto più importante di tutti: @tasto{C-g}. Interrompe
qualunque cosa, chiude qualunque domanda, annulla un tasto premuto a
metà. Quando non si sa dove si è finiti, si preme @tasto{C-g}, anche più
di una volta, e si torna con i piedi per terra.

@elisp|{
(key-binding (kbd "C-g"))}|

@section{Che cosa si fa: i comandi e i tasti}

Ogni cosa che Emacs fa è una funzione di Lisp. Alcune funzioni sono
anche @emph{comandi}: dichiarano di poter essere chiamate da una persona,
con un tasto o per nome.

@elisp|{
(commandp 'forward-char)
(commandp 'expand-file-name)}|

@tt{forward-char} è un comando; @tt{expand-file-name} serve al codice ma
non a chi scrive, e non lo è. Un comando si chiama per nome con
@tasto{M-x}: è la porta da cui passa tutto ciò che non ha un tasto, e con
il completamento basta ricordarsi un pezzo del nome.

I tasti si scrivono in un modo che all'inizio sembra un codice segreto ed
è invece semplicissimo. @tt{C-x} vuol dire tenere premuto Control e
premere x; @tt{M-x} vuol dire Meta, che sulle tastiere di oggi è Alt, o
Esc premuto e lasciato prima della lettera. @tt{C-x C-f} sono due
pressioni di fila. Alcuni tasti, come @tasto{C-x}, @tasto{C-c},
@tasto{C-h} e in Scalpello @tasto{C-z}, non fanno nulla da soli: aprono
un gruppo di altri tasti, come una porta su una stanza. La tabella che
lega i tasti ai comandi si chiama @emph{keymap}, e si può interrogare:

@elisp|{
(key-binding (kbd "C-x C-f"))
(key-binding (kbd "C-x C-s"))
(key-binding (kbd "C-x C-c"))}|

@section{In quale modo: i modi}

Ogni buffer ha un @emph{modo principale}, uno solo, che dice di che cosa
è fatto il suo testo: Racket, Go, Emacs Lisp, testo semplice, un elenco di
cartelle. Il modo principale decide i colori, i rientri, e aggiunge i
suoi tasti a quelli di sempre. Lo si sceglie da sé, guardando il nome del
file.

@elisp|{
(with-temp-buffer (emacs-lisp-mode) major-mode)}|

I @emph{modi secondari}, invece, sono abilità che si accendono e si
spengono, e un buffer ne può avere quanti ne vuole: i numeri di riga, la
chiusura automatica delle parentesi, il controllo degli errori. Alcuni
valgono per un buffer solo, altri per tutto Emacs. @tasto{C-h m} elenca i
modi accesi nel buffer in cui ci si trova, con i loro tasti.

C'è infine un'idea che dai modi discende: una variabile può avere un
valore diverso in ciascun buffer. È così che lo stesso Emacs va a capo a
ottanta colonne nel codice e a settanta nella posta.

@elisp|{
(with-temp-buffer (setq-local fill-column 40) fill-column)
fill-column}|

Nel buffer temporaneo la variabile vale 40; fuori conserva il suo valore
di sempre, che in un Emacs vuoto è 70 e che Scalpello porta a 80.

@section{Tagliare non è buttare: il kill ring}

In Emacs ciò che si taglia non si perde. @tasto{C-w} taglia la regione,
@tasto{M-w} la copia, @tasto{C-k} taglia fino in fondo alla riga; e tutto
finisce in una lista, il @emph{kill ring}, da cui @tasto{C-y} rimette
l'ultimo pezzo. Se non era quello che si voleva, @tasto{M-y} subito dopo
lo sostituisce con il pezzo precedente, e poi con quello prima ancora.

@elisp|{
(with-temp-buffer
  (insert "uno due tre")
  (kill-region 1 5)
  (list (buffer-string) (current-kill 0)))}|

I nomi sono antichi: tagliare si dice @emph{kill} e incollare
@emph{yank}, perché Emacs è più vecchio delle parole che oggi usano
tutti. Ma l'idea è più generosa di quella degli altri programmi, che
ricordano soltanto l'ultima cosa copiata.

@section{Tornare indietro}

@tasto{C-/} annulla l'ultima modifica, e premuto più volte risale la
storia. Emacs tratta però anche l'annullare come una modifica: se si
annulla, si scrive qualcosa, e poi si annulla ancora, si torna indietro
attraverso l'annullamento stesso, e nulla va mai perduto. All'inizio
sorprende; per orientarsi, Scalpello offre @tasto{C-z u}, che mostra la
storia come un albero da percorrere.

@section{Chiedere}

Emacs è il programma che risponde meglio alle domande su sé stesso.
@tasto{C-h t} apre il suo tutorial, una mezz'ora di esercizi guidati sul
testo stesso del tutorial: è il miglior modo di passare il primo giorno,
e si trova anche in italiano. Poi ci sono le domande di ogni giorno:
@tasto{C-h k} seguito da un tasto dice che cosa fa, @tasto{C-h f} spiega
una funzione, @tasto{C-h v} una variabile, @tasto{C-h m} il modo in cui ci
si trova. Il capitolo @secref["leggere"] le riprende, quando sarà il
momento di leggere il codice.

@section{Uscire}

@tasto{C-x C-c} esce, chiedendo prima di salvare ciò che non è stato
salvato. In Scalpello, dentro una sessione di tmux, esce soltanto il
client: il daemon del progetto resta vivo con tutti i suoi buffer, e
riaprendo la finestra @tt{editor} li si ritrova dove li si era lasciati.

@section{Le venti combinazioni}

Queste sono le combinazioni che conviene avere nelle dita alla fine del
primo giorno. Le altre verranno da sé, quando serviranno.

@tabella['("Tasto" "Che cosa fa")
 (list @tasto{C-g} "interrompe qualunque cosa: il tasto da ricordare per primo")
 (list @tasto{C-x C-f} "apre un file in un buffer")
 (list @tasto{C-x C-s} "salva il buffer nel suo file")
 (list @tasto{C-x b} "passa a un altro buffer")
 (list @tasto{C-x k} "chiude un buffer")
 (list @tasto{C-x 2} "divide la finestra in alto e in basso")
 (list @tasto{C-x 3} "divide la finestra a sinistra e a destra")
 (list @tasto{C-x o} "passa all'altra finestra")
 (list @tasto{C-x 1} "tiene soltanto la finestra in cui si è")
 (list @tasto{C-f C-b C-n C-p} "un carattere avanti e indietro, una riga giù e su")
 (list @tasto{C-a C-e} "inizio e fine della riga")
 (list @tasto{M-f M-b} "una parola avanti e indietro")
 (list @tasto{C-s C-r} "cerca in avanti e indietro, mentre si scrive")
 (list @tasto{C-SPC} "lascia il segno: comincia una regione")
 (list @tasto{C-w M-w} "taglia, copia la regione")
 (list @tasto{C-k} "taglia fino in fondo alla riga")
 (list @tasto{C-y M-y} "rimette l'ultimo pezzo tagliato, poi quelli prima")
 (list @tasto{C-/} "annulla")
 (list @tasto{M-x} "chiama un comando per nome")
 (list @tasto{C-h t} "il tutorial, per il primo giorno")]
