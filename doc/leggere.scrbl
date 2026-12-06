#lang scribble/manual
@(require "common.rkt" "elisp.rkt")

@title[#:tag "leggere"]{Leggere Scalpello}

Il garzoncello che per anni ha macinato i colori un giorno riceve in mano
un attrezzo. Non è un altro mestiere: è lo stesso, visto dall'altra parte.
Chi ha letto @garzoncello[] sa che cos'è un valutatore, ha visto
@tt{quote} trasformare il codice in un dato e gli ambienti cercare i nomi;
in Emacs ritrova tutto questo, ma non più su una pagina: sotto le dita.
Questo capitolo è per chi ha passato il primo giorno (@secref["primo-giorno"])
e vuole cominciare a leggere il codice, usando quello di Scalpello come
testo su cui esercitarsi.

@section{Un valutatore con un editor intorno}

In garzoncello la macchina di eval e apply si costruisce un pezzo alla
volta, e alla fine la si guarda girare. In Emacs la macchina è già lì, e
non si ferma mai. Ogni tasto che si preme chiama una funzione di Lisp: la
lettera @tt{a} chiama @tt{self-insert-command}, @key{C-f} chiama
@tt{forward-char}, @key{C-z a} chiama @tt{scalpello-harpoon-add}.
L'editor è il modo in cui il valutatore mostra il suo stato: i buffer sono
dati, il cursore è un numero, le finestre sono oggetti a cui si possono
fare domande.

@elisp|{
(+ 1 2)
(type-of (current-buffer))
(key-description (where-is-internal 'forward-char nil t))
(symbol-function 'scalpello-state)}|

Le prime due risposte non stupiscono. La terza dice che il tasto di
@tt{forward-char} è @key{C-f}: il legame fra tasti e funzioni è una
tabella che si può interrogare. La quarta dice che @tt{scalpello-state}
non esiste, e ha ragione: in questa sessione il nucleo non è stato
caricato. Emacs risponde di ciò che c'è, non di ciò che dovrebbe esserci.

Da qui viene una conseguenza che in Neovim non si dà nella stessa misura.
Una funzione di Scalpello si può cambiare @emph{mentre la si usa}: la si
riscrive, la si valuta di nuovo, e il tasto successivo userà la versione
nuova. Non esiste un «ricaricare la configurazione», perché la
configurazione non è mai stata altro che il programma in esecuzione.

@section{Come si interroga}

Prima di leggere il codice conviene imparare a fargli domande, perché
Emacs documenta sé stesso, e lo fa meglio di qualunque pagina scritta a
parte.

@headed-table['("Tasto" "La domanda" "Per provare")
 (list @key{C-h k} "che cosa fa questo tasto?" @key{C-h k C-z a})
 (list @key{C-h f} "che cosa fa questa funzione?" @tt{intonaco-ocra-activate})
 (list @key{C-h v} "che valore ha questa variabile, e perché?" @tt{scalpello-state-dir})
 (list @key{C-h m} "quali modi sono accesi qui, e con quali tasti?" @elem{in un file @tt{.rkt}})
 (list @key{C-h o} "e questo simbolo, che cos'è?" @tt{font-lock-string-face})
 (list @key{M-.} "dov'è definito?" "sul nome di una funzione")
 (list @key{C-x C-e} "quanto vale l'espressione qui prima?" @tt{(+ 1 2)})
 (list @key{C-M-x} "rivaluta la definizione in cui mi trovo" "dentro una defun")
 (list @key{M-:} "quanto vale questa espressione?" @tt{(buffer-name)})
 (list @tt{M-x ielm} "un prompt di Emacs Lisp, come quello di Racket" @tt{(scalpello-state "x")})
 (list @key{C-h i} @elem{i manuali, fra cui @italic{An Introduction to Programming in Emacs Lisp}} "")]

@section{Da Racket a Emacs Lisp}

Racket ed Emacs Lisp sono parenti. Hanno le stesse parentesi, lo stesso
@tt{quote}, lo stesso @tt{lambda}, e chi sa leggere l'uno legge l'altro al
primo sguardo. Le differenze sono poche, ma sono proprio le manopole sul
pannello di cui parla il capitolo «Altrove» di garzoncello: girate in un
altro modo, perché Emacs Lisp è cresciuto in un altro posto, dentro un
editor, e ha dovuto rispondere ad altre domande.

@subsection{Definire}

Le definizioni si somigliano molto. Al posto di @tt{define} si scrive
@tt{defun}, gli argomenti vanno in una lista a sé, e subito dopo può venire
una stringa: è la documentazione, quella che @key{C-h f} mostrerà.

@elisp|{
(defun quadrato (x)
  "Il quadrato di X."
  (* x x))
(quadrato 21)
(documentation 'quadrato)
(funcall (lambda (x) (+ x 1)) 41)}|

@subsection{Il falso e la lista vuota}

In Racket la lista vuota e il falso sono due valori diversi, @tt{'()} e
@tt{#f}. In Emacs Lisp sono lo stesso valore, @tt{nil}, e il vero si
scrive @tt{t}.

@elisp|{
(eq nil '())
(if '() "pieno" "vuoto")
(null (cdr '(solo)))}|

È una comodità e un'insidia insieme. Si può scrivere
@tt{(when (scalpello-harpoon-list) ...)} e leggerlo come «se l'arpione
non è vuoto»; ma una funzione che risponde «non ho trovato niente» e una
che risponde «ho trovato una lista vuota» non si possono più distinguere.

@subsection{Due caselle per ogni nome}

In Racket un nome ha un valore, e se quel valore è una procedura la si
chiama mettendo il nome in testa a una combinazione. In Emacs Lisp ogni
simbolo ha due caselle: una per il valore, una per la funzione. Quando si
scrive @tt{(f x)}, Emacs guarda nella seconda; quando si scrive @tt{f} da
solo, nella prima. Le due non si disturbano.

@elisp|{
(defun quadrato (x) (* x x))
(setq quadrato 7)
(quadrato quadrato)
(mapcar #'quadrato '(1 2 3))}|

Per passare una funzione come argomento la si nomina con @tt{#'}, e per
chiamare una funzione che sta nella casella del valore si usa
@tt{funcall}. Il modulo @tt{intonaco-tmux} lo fa di continuo: la variabile
@tt{intonaco-tmux-run-function} contiene la funzione che lancia tmux, e
i test ci mettono al suo posto una funzione finta che annota le chiamate.
Le funzioni sono valori anche qui; abitano soltanto in un'altra casella.

@subsection{Assegnare}

@tt{set!} si scrive @tt{setq}. Più interessante è @tt{setf}, che sa
assegnare non solo a un nome ma a un @emph{posto}: un elemento di una
lista, il valore associato a una chiave.

@elisp|{
(setq botteghe '((garzoncello . "libro") (bottega . "linguaggio")))
(setf (alist-get 'scalpello botteghe) "attrezzo")
botteghe}|

L'arpione conserva le sue liste esattamente così, una coppia per
progetto.

@subsection{Il legame dinamico}

È la manopola più interessante, e quella che più distingue Emacs Lisp dal
Lisp del libro. In garzoncello un nome si cerca nell'ambiente in cui la
procedura è stata @emph{scritta}: è il legame lessicale, e con
@tt{lexical-binding: t}, che è la prima riga di ogni file di Scalpello,
Emacs fa lo stesso per i nomi ordinari.

Ma le variabili dichiarate con @tt{defvar} o @tt{defcustom} sono
@emph{speciali}. Un @tt{let} su una di esse vale per tutto ciò che accade
mentre il @tt{let} è in corso, anche dentro funzioni scritte altrove, che
di quel @tt{let} non sanno niente.

@elisp|{
(defvar bottega-corrente "nessuna")
(defun dove-sono () (format "sono in %s" bottega-corrente))
(dove-sono)
(let ((bottega-corrente "garzoncello")) (dove-sono))
(dove-sono)}|

@tt{dove-sono} non riceve la bottega come argomento: la legge dalla
variabile, e la trova legata a «garzoncello» per il tempo del @tt{let}.
Finito il @tt{let}, la variabile torna com'era. Le ricette usano proprio
questo per lanciare le ricette nella radice del progetto:

@verbatim|{
(let ((default-directory root))
  (compile command))
}|

@tt{compile} non ha un argomento per la cartella; la legge da
@tt{default-directory}, e la trova dove la vogliamo, per il solo tempo
della chiamata. È un ambiente che segue il @emph{tempo} dell'esecuzione
invece del @emph{testo} del programma: il valutatore di garzoncello con
una riga cambiata, come nel capitolo «Cambiare la macchina». Ed è il
motivo per cui un editor scritto in Lisp si lascia configurare così
facilmente: ogni comportamento dipende da variabili che chiunque, per un
momento, può legare in un altro modo.

@subsection{Il codice è dato, anche qui}

@tt{quote} e il backquote funzionano come in Racket, e Scalpello li usa
dove serve costruire liste con dei buchi. La funzione che traduce la
tabella di Ocra in ciò che Emacs vuole ne è un esempio:

@elisp|{
(intonaco-ocra--attributes '(font-lock-comment-face syn-comment nil italic) 'dark)
(let ((colore "#d6b866")) `(:foreground ,colore :weight bold))}|

Le macro, invece, sono un poco diverse. Quelle di Racket sono
@emph{igieniche}: i nomi che una macro introduce non si mescolano con
quelli di chi la usa. Quelle di Emacs Lisp, scritte con @tt{defmacro},
non lo sono, e chi le scrive deve fare attenzione da sé. Restano però la
stessa cosa nel fondo: funzioni che ricevono codice e restituiscono
codice. L'arpione ne ha una che scrive nove comandi al posto nostro.

@elisp|{
(macroexpand '(scalpello-harpoon--define-jumps 2))}|

@subsection{Il resto, in breve}

Racket garantisce le chiamate in coda, Emacs Lisp no: una ricorsione
lunga finisce lo stack, e per questo il codice di Emacs preferisce i cicli
(@tt{dolist}) e le funzioni sulle sequenze (@tt{mapcar}, @tt{seq-find}).
Il @tt{match} di Racket si chiama @tt{pcase}. Le eccezioni si prendono con
@tt{condition-case}; ed è così che @tt{look} ripiega su un tema di
Emacs se Ocra non si carica. Al posto delle strutture e delle tabelle hash
si usano volentieri liste di coppie (le @emph{alist}) e liste di chiavi e
valori in fila (le @emph{plist}), che si stampano e si rileggono senza
fatica: le botteghe del banco sono fatte così.

@section{Un ordine per leggere}

I file si possono leggere in qualunque ordine, ma questo sale per gradi.
I primi sono di Intonaco, l'Emacs da cui Scalpello parte
(@hyperlink["https://github.com/avit-io/intonaco"]{github.com/avit-io/intonaco}).
Il suo @tt{early-init.el} mostra @tt{setq}, @tt{defvar} e @tt{quote} in
poche righe. @tt{lisp/intonaco-base.el} introduce le variabili che valgono
per un solo buffer, i modi che si accendono e spengono, gli hook e il
backquote. @tt{lisp/intonaco-keys.el} spiega come un tasto diventa un
comando, e @tt{lisp/scalpello-keys.el} come Scalpello aggiunge i suoi alla
stessa mappa. @tt{lisp/scalpello-harpoon.el} è la
prima libreria vera: liste di coppie, @tt{read} e @tt{pp} per salvarle,
una macro, un piccolo modo maggiore; e @tt{test/scalpello-test.el} mostra
come la si mette alla prova. Poi @tt{lisp/intonaco-ocra.el}, dove la
configurazione diventa dato; @tt{lisp/intonaco-bench.el}, con
@tt{defcustom}, le plist e il legame dinamico; e per ultimo
@tt{lisp/intonaco-tmux.el}, che parla con il mondo fuori da Emacs.

Ogni file comincia con una pagina «Per chi comincia» che riprende queste
idee nel punto in cui servono.

@section{Esercizi}

@itemlist[#:style 'ordered
  @item{In @tt{lisp/intonaco-ocra.el} si trovi, nella tabella
        @tt{intonaco-ocra-faces}, la riga di @tt{font-lock-comment-face},
        e si cambi @tt{syn-comment} in @tt{syn-special}. Con il cursore
        dentro la tabella si prema @key{C-M-x}, poi si valuti
        @tt{(intonaco-ocra-activate 'dark)}. Che cosa è cambiato, e che
        cosa no? Quante righe di codice si sono dovute toccare?}

  @item{Si metta il cursore dopo @tt{(scalpello-harpoon--define-jumps 9)}
        e si chiami @tt{M-x pp-macroexpand-last-sexp}. Si scriva poi a mano
        una macro @tt{definisci-saluti} che, data una lista di nomi, definisca
        per ciascuno un comando @tt{saluta-NOME} che scriva «ciao NOME» nel
        minibuffer.}

  @item{Si scriva una funzione @tt{in-bottega} che riceva un nome di
        bottega e una funzione senza argomenti, e chiami la funzione con
        @tt{bottega-corrente} legata a quel nome. Funzionerebbe ancora se
        @tt{bottega-corrente} non fosse stata dichiarata con @tt{defvar}?
        Perché?}

  @item{Si aggiunga a @tt{intonaco-bench-workshops} una bottega per un
        progetto proprio, con almeno una ricetta che usi @tt{%f}. Si scriva
        poi un test, sul modello di @tt{intonaco-bench-command}, che
        controlli il comando prodotto.}

  @item{L'indicatore dell'arpione nella riga di stato mostra «⚓2» quando il
        file è al secondo posto. Si faccia in modo che mostri anche quanti
        posti sono occupati, «⚓2/4». In quale file va la modifica, e in
        quale il test?}]
