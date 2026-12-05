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

@section{La natura di Emacs, in tipi}

Un pezzo alla volta non basta: per scrivere comandi in bottega serve un
modello di Emacs su cui lavorare. È l'SDK, nella cartella @tt{emacs/}, e
il suo primo strato descrive le cose del @secref["primo-giorno"] come
tipi.

@tt{posizione.rkt} dice che cos'è una posizione: @tt{(Pos n)} è un posto
in un buffer di @tt{n} caratteri, e porta dentro di sé la prova di non
andare oltre la fine. Una @tt{(Regione n)} è una coppia di posizioni con
la prova che sono in ordine, e il teorema @tt{ricompone} dice che
l'inizio più l'ampiezza ridanno la fine. @tt{buffer.rkt} descrive il
buffer come un record in cui il punto e il segno hanno un tipo che
dipende dalla taglia: un buffer con il punto fuori dal testo non si può
nemmeno scrivere. @tt{tasti.rkt} descrive tasti, sequenze e mappe, e una
mappa porta con sé la prova che nessuna sua sequenza è il principio di
un'altra; la mappa leader di Scalpello è scritta lì, e la sua prova la
trova @tt{auto} calcolando.

Il cuore di tutto è @tt{azione.rkt}. Un'azione porta un buffer da una
taglia a un'altra, e il suo tipo lo dice:

@verbatim|{
(data Azione : (→ Nat Nat Type)
  (vai-a     : (∀ ((n Nat)) (→ (Pos n) (Azione n n))))
  (segna     : (∀ ((n Nat)) (→ (Pos n) (Azione n n))))
  (inserisci : (∀ ((n Nat)) (Π ((s String)) (Azione n (+ n (string-length s))))))
  (cancella  : (∀ ((n Nat)) (Π ((r (Regione n))) (Azione n (∸ n (ampiezza n r)))))))

(data Piano : (→ Nat Nat Type)
  (fatto : (∀ ((n Nat)) (Piano n n)))
  (poi   : (∀ ((a Nat) (b Nat) (c Nat)) (→ (Azione a b) (Piano b c) (Piano a c)))))
}|

Un piano è una fila di azioni in cui ognuna comincia dove finisce la
precedente, e così una posizione usata a metà del piano è una posizione
del buffer com'è in quel momento, non com'era all'inizio. Il tipo di un
piano dice quanto sarà lungo il buffer alla fine. Se si scrive che
inserire @tt{"ciao
"} in testa a dieci caratteri ne lascia quattordici,
il kernel risponde:

@verbatim|{
ciao-in-testa: fatto: expected (Piano 15 14), found (Piano 15 15)
}|

Un comando è una funzione da un @tt{Buffer} a un esito che parte dalla
sua taglia: un piano da eseguire, un file da aprire, una parola da dire.
Verso Emacs il piano diventa una lista di azioni grezze, senza taglie, e
il teorema @tt{conserva} dice che nel passaggio non se ne perde e non se
ne inventa nessuna. Il guscio, @tt{lisp/scalpello-emacs.el}, fa le due
cose che il cuore non può fare: osserva il buffer vero, e i numeri
diventano posizioni solo se lo sono; poi esegue ciò che il cuore ha
deciso.

@elisp|{
(with-temp-buffer
  (insert "abc def")
  (scalpello-emacs-intesta "titolo")
  (buffer-string))
(with-temp-buffer
  (insert "abc def")
  (set-mark 1)
  (goto-char 4)
  (scalpello-emacs-cancella-regione)
  (buffer-string))
}|

I test di Scalpello controllano anche il passo che lega il modello al
mondo: per ogni legame della mappa dimostrata coerente in bottega, il
tasto in Emacs porta davvero a quel comando. Se qualcuno cambiasse
@tt{scalpello-tasti.el} senza cambiare il modello, o viceversa, il test
lo direbbe.

Questo è il primo strato: le cose di Emacs e le loro relazioni, con le
prove. Le astrazioni sopra (comandi che combinano altri comandi, il
progetto, le finestre) verranno dopo, appoggiate a questi tipi.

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
