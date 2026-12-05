#lang scribble/manual
@(require racket/file racket/string racket/runtime-path "comune.rkt" "elisp.rkt")
@(define-runtime-path sorgente "../cuore/arpione.rkt")
@(define-runtime-path compilato "../lisp/scalpello-arpione-cuore.el")

@title[#:tag "cuore"]{Il cartone e lo spolvero}

Un affresco non si inventava sul muro. Prima si faceva il cartone: il
disegno a grandezza naturale, su fogli incollati insieme, dove si poteva
sbagliare, cancellare, discutere con il committente, rifare una mano tre
volte. Quando il cartone era giusto, se ne bucherellavano le linee con un
ago, lo si appoggiava all'intonaco fresco e ci si batteva sopra un
sacchetto di polvere di carbone. Sul muro restavano soltanto dei puntini,
lungo le linee del disegno: lo @emph{spolvero}. Il cartone tornava in
bottega, con tutte le sue correzioni; sul muro andava quello che serviva
a dipingere.

Alcuni pezzi di Scalpello si fanno così. Il cartone è un modulo di
@bottega[], scritto in una lingua simile al Pie di @italic{The Little
Typer}, dove le proposizioni sono tipi e le prove sono programmi: lì si
scrive ciò che il pezzo calcola e si dimostra ciò che se ne vuole sapere.
Il kernel di bottega controlla tutto, e se una prova è sbagliata, o manca,
il modulo non passa. Poi bottega compila il modulo in Emacs Lisp, e in
Emacs arriva lo spolvero: le funzioni che calcolano. Le prove restano in
bottega, perché non calcolano niente; ma restano vere del codice che è
arrivato, perché sono state controllate su quello.

@section{Il cartone}

Il primo pezzo è il cuore dell'arpione: che cosa vuol dire aggiungere un
file alla lista, e a quale posto si trova un file. È poco, ma è il punto
in cui un errore si vedrebbe subito, e il punto in cui una proprietà si
può dire in una riga. Questo è il modulo intero, @tt{cuore/arpione.rkt}:

@(verbatim (string-trim (file->string sorgente) #:left? #f))

Le prime tre definizioni calcolano: @tt{contiene?}, @tt{aggiungi},
@tt{posto}. Le altre sono teoremi. @tt{primo-posto} dice che in un
arpione vuoto il primo file va al primo posto, e la prova è @tt{refl},
perché bottega se ne convince calcolando. @tt{al-più-uno} dice una cosa
più seria: qualunque sia il file e qualunque la lista, l'arpione non
cresce mai di più di un posto. Questa non si può verificare calcolando,
perché parla di tutte le liste; la prova va costruita, e si regge su tre
lemmi: che @tt{≤?} è riflessivo, che ogni numero sta sotto il suo
successivo, e che accodare un elemento allunga la lista di uno, dimostrato
per induzione sulla lista.

Mentre la si scrive, una prova si cerca come in Pie: si mette @tt{TODO}
dove non si sa che cosa scrivere, e bottega risponde con le ipotesi che si
hanno e l'obiettivo da raggiungere.

@verbatim|{
al-più-uno-se: arpione.rkt:66:22: TODO
  fs : (List String)
  f : String
  c = false : Bool
  ──────────
  (So (≤? (length fs) (length fs)))
}|

Qui bottega dice che, nel caso in cui il file non c'era, resta da
mostrare che la lunghezza della lista non supera sé stessa: è il lemma
della riflessività, e il buco si chiude.

@section{Lo spolvero}

@verbatim|{
racket -l bottega/elisp -- cuore/arpione.rkt scalpello-arpione-cuore
}|

Il compilatore passa il modulo al kernel, lo stesso che controlla
@tt{raco make}; se c'è un errore, o un @tt{TODO}, si ferma lì. Poi
traduce ogni @tt{define} in una @tt{defun} e cancella due sole cose: gli
argomenti di tipo, che a Emacs non servono, e i teoremi, che non
calcolano. Non li butta: li scrive in testa al file, con il loro
enunciato, perché chi apre il codice sappia che cosa è stato dimostrato
di lui.

@(verbatim
  (string-join
   (for/list ([r (string-split (file->string compilato) "\n")]
              #:when (regexp-match? #rx"^;;   " r))
     (substring r 5))
   "\n"))

Le funzioni compilate parlano la lingua di Emacs: un numero è un intero,
il vero e il falso sono @tt{t} e @tt{nil}, una lista di bottega è una
lista di Emacs Lisp, e un @tt{Maybe} è @tt{nil} oppure una lista di un
solo elemento. Così il resto dell'arpione, scritto a mano, le chiama
senza traduzioni.

@elisp|{
(scalpello-arpione-cuore-aggiungi "b.el" '("a.el"))
(scalpello-arpione-cuore-aggiungi "a.el" '("a.el" "b.el"))
(scalpello-arpione-cuore-posto "b.el" '("a.el" "b.el"))
(scalpello-arpione-cuore-posto "z.el" '("a.el" "b.el"))
}|

Il file compilato, @tt{lisp/scalpello-arpione-cuore.el}, sta nel
repository, perché Scalpello deve funzionare anche dove bottega non c'è.
Il flake lo rigenera dalla bottega fissata nel suo @tt{flake.lock}, e
quindi ne ricontrolla tutte le prove, poi lo confronta con quello scritto:
se qualcuno cambiasse a mano il codice compilato, o il cartone senza
ricompilarlo, il controllo fallirebbe.

@section{Che cosa si lascia}

Portare un pezzo in bottega costa qualcosa, e conviene saperlo prima.

Il cartone non tocca il muro. Un modulo di bottega non apre file, non
cambia buffer, non scrive messaggi: le funzioni esterne di bottega sono
pure per costruzione, ed è giusto così, perché è questo che permette di
dimostrare qualcosa su di loro. Quando un pezzo deve agire, il cuore
decide e restituisce un dato, e il guscio di Emacs Lisp esegue. È la
stessa divisione che Scalpello usava già, con le funzioni pure del banco
e il piano del sessionizer.

Si perde la modifica dal vivo. Una funzione scritta in Emacs Lisp si
cambia e si rivaluta con @tasto{C-M-x}; una scritta in bottega si cambia
nel cartone, si ricompila con la ricetta «ricompila il cuore» del banco,
e si ricarica.

Le stringhe sono opache alla logica. @tt{same?} viene da fuori, e bottega
non sa dimostrare che un nome di file è uguale a sé stesso: le proprietà
che parlano dell'uguaglianza dei nomi chiedono un altro modo di
rappresentarli. Le proprietà che non ne hanno bisogno, come
@tt{al-più-uno}, si dimostrano senza fatica.

Emacs Lisp, infine, non garantisce le chiamate in coda, e una ricorsione
su una lista molto lunga può esaurire lo stack. Per le liste dell'arpione,
che hanno quattro elementi, il problema non si pone.

Non si lascia, invece, la cosa per cui tutto questo vale la pena: che ciò
che si dimostra è un programma, controllato da un kernel, sullo stesso
codice che poi gira.
