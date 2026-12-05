#lang scribble/manual
@(require racket/runtime-path "comune.rkt" "elisp.rkt")
@(define-runtime-path jira "../core/jira.rkt")

@title[#:tag "applicazione"]{La prima applicazione}

I colori non si facevano tutti in bottega. L'azzurro oltremare, la lacca,
il cinabro si compravano dallo speziale, lo stesso che vendeva le spezie
e le medicine. Il maestro non lasciava il cavalletto per andarci:
scriveva su un foglio che cosa serviva e mandava il garzone. Il garzone
tornava con un cartoccio, oppure con la notizia che l'azzurro era finito,
e il maestro, saputo questo, decideva che cosa fare. Il lavoro al
cavalletto e le strade della città non si mescolavano mai: in mezzo
c'erano un foglio all'andata e una risposta al ritorno.

Un'applicazione di Scalpello è fatta così. È un programma che ha un
buffer suo, come l'elenco delle issue di questo capitolo, ed è scritta in
@bottega[] sul piano più alto dell'SDK, @tt{emacs/app.rkt}. Non esce mai
dalla bottega: quando le serve qualcosa dal mondo scrive una richiesta,
che è un dato, e il guscio in Emacs fa da garzone. La forma è quella che
chi conosce Elm chiama la sua architettura, e che qui torna utile per la
stessa ragione: in una lingua totale un programma non può aspettare né
girare in tondo, e allora il giro lo fa qualcun altro.

@section{La forma}

Un'applicazione è un modello, dei messaggi, e tre funzioni. Il
@emph{modello} è ciò che l'applicazione sa in un certo momento. I
@emph{messaggi} sono le cose che possono accadere: un tasto premuto, una
risposta arrivata.

@(brano jira "modello")

@tt{aggiorna} dice come un messaggio cambia il modello, e che cosa
chiedere al mondo dopo. Restituisce un @emph{passo}: il modello nuovo e
una lista di richieste. Il kernel controlla che ogni messaggio abbia il
suo caso: aggiungerne uno e dimenticare di trattarlo non si può.

@(brano jira "aggiorna")

@tt{mostra} dice come il modello appare: uno @emph{schermo}, cioè un
titolo, delle righe, e per ogni riga i tasti che lì valgono, ciascuno con
il messaggio che manda. Il messaggio è un dato scritto nello schermo
stesso, e quindi un tasto mostrato ha sempre chi lo ascolta. Ogni riga ha
anche una chiave, con cui il guscio la riconosce da uno schermo al
successivo e rimette il punto dov'era.

@(brano jira "mostra")

@section{Che cosa resta a Emacs}

L'SDK non rifà Emacs: gli passa le cose. Le richieste sono tre, e ognuna
è un modo di chiedere a Emacs qualcosa che sa già fare.

@tabella['("Richiesta" "Chi la esegue")
 (list @tt{(di parola)} @elem{la riga dei messaggi, con @tt{message}})
 (list @tt{(domanda etichetta che-cosa scelte)} @elem{il minibuffer, con @tt{completing-read}: il completamento, e solo le scelte offerte})
 (list @tt{(chiama etichetta servizio argomenti)} @elem{una funzione di Emacs Lisp registrata con quel nome: la rete, un processo, un file})]

Una richiesta che aspetta risposta porta un'etichetta, e la risposta
torna con quella; @tt{dal-mondo} la trasforma in un messaggio. E ci sono
le cose che l'applicazione non chiede nemmeno, perché nel suo buffer
valgono da sé: muoversi con @tasto{C-n} e @tasto{C-p}, cercare con
@tasto{C-s}, chiudere la finestra con @tasto{q}, dividere lo schermo,
tornare al buffer di prima. I segreti, come un token, restano nel guscio
e nel cuore non entrano.

@section{Il flusso di lavoro, nei tipi}

Una issue passa da uno stato all'altro secondo delle regole, e qui i
tipi dipendenti fanno un lavoro che altrove tocca alla disciplina.

@(brano jira "stati")

Una @tt{Transizione} porta con sé la prova di essere ammessa, e la
funzione che scrive la richiesta per il mondo ne vuole una:

@(brano jira "sposta")

Così un passaggio vietato non arriva a essere una richiesta. Chi scrive
l'applicazione non dimostra niente nemmeno qui: @tt{transizione?} fa il
controllo e, quando riesce, consegna la prova insieme alla risposta.
Quando si preme @tasto{s} su una issue, poi, la domanda offre soltanto
gli stati a cui si può andare; il controllo sulla risposta resta, perché
il mondo può sempre rispondere altro.

@section{Sessioni come esempi}

Un'applicazione si prova senza Emacs e senza rete. @tt{sessione} la
avvia, le manda dei messaggi uno dopo l'altro, e a ogni richiesta fa
rispondere un mondo scritto a mano.

@(brano jira "mondo")

Ciò che @tt{sessione} restituisce è quello che alla fine si vedrebbe: lo
schermo e, dopo un », le parole dette nella riga dei messaggi. Una
sessione intera diventa così un fatto che il kernel controlla.

@(brano jira "esempi")

Anche i rifiuti si dimostrano.

@(brano jira "rifiuti")

@section{In Emacs, dalla gabbia}

Il guscio, @tt{lisp/scalpello-app.el}, è uno per tutte le applicazioni:
dà loro un buffer, disegna lo schermo, fa dei tasti dei messaggi, esegue
le richieste. Per le issue, @tt{lisp/scalpello-jira.el} aggiunge soltanto
i due servizi che l'applicazione chiama; per ora risponde un Jira finto,
che tiene tre issue in una variabile. @tasto{C-z i} apre l'elenco.

Poiché tutto ciò che passa fra il cuore e il guscio è un dato,
un'applicazione si può guidare anche senza tastiera, con tre funzioni:
@tt{scalpello-app-guarda} restituisce ciò che si vede, @tt{scalpello-app-premi}
preme un tasto su una riga, @tt{scalpello-app-rispondi} risponde a una
domanda. Chi ha solo queste tre è come un criceto in gabbia: vede lo
schermo così come il cuore l'ha descritto, sa quali tasti valgono su
ogni riga, e non può fare niente che una persona non potrebbe. Se prova
a rispondere uno stato che non è fra le scelte, viene respinto come nel
minibuffer.

@elisp|{
(progn (scalpello-jira)
       (mapcar #'cadr (plist-get (scalpello-app-guarda "*issue*") :righe)))
(nth 2 (car (plist-get (scalpello-app-guarda "*issue*") :righe)))
(plist-get (scalpello-app-premi "s" "AV-1" "*issue*") :domanda)
(condition-case e (scalpello-app-rispondi "done" "*issue*") (user-error (cadr e)))
(plist-get (scalpello-app-rispondi "in progress" "*issue*") :detto)
(mapcar #'cadr (plist-get (scalpello-app-premi "RET" "AV-2" "*issue*") :righe))
}|

I tasti passano dalla mappa vera del buffer, e quindi anche quelli di
Emacs restano al loro posto: dalla gabbia @tasto{C-n} scende di una riga
come per chiunque. I test di Scalpello usano queste stesse funzioni per
controllare che una sessione, tasto per tasto, dia in Emacs lo stesso
racconto che @tt{sessione} dà nel mondo finto.

@section{Che cosa non c'è ancora}

Il Jira è finto: quello vero prenderà il suo posto cambiando le due
funzioni dei servizi, con la rete e i segreti che Emacs ha già, e il
cuore non se ne accorgerà. Un servizio risponde chiamando una funzione, e
quindi può già rispondere più tardi, quando la rete ha finito. Mancano
ancora il modo di leggere ciò che un servizio vero restituisce (JSON), le
cose che accadono da sole col tempo, e i testi lunghi: per scrivere la
descrizione di una issue l'applicazione dovrà aprire un buffer normale e
riceverne il testo come messaggio, perché un buffer in cui si scrive è
di Emacs.

@section{Esercizi}

@itemlist[#:style 'ordered
  @item{Si aggiunga al flusso uno stato @tt{bloccata}, a cui si arriva da
        @tt{in-corso} e da cui si torna a @tt{in-corso}. Quali funzioni
        il kernel chiede di completare? Si scriva la sessione che lo
        mostra.}

  @item{Si aggiunga un tasto @tasto{c} che mostra, nella riga dei
        messaggi, quante issue ci sono in ogni stato. Serve un messaggio
        nuovo: dove va aggiunto, e che cosa succede se lo si dimentica in
        @tt{aggiorna}?}

  @item{Si scriva un terzo mondo finto, che a @tt{"jira/elenco"} risponde
        con un dato che non ha la forma di un elenco, e la sessione
        corrispondente. Che cosa si vede? Dove è stato deciso?}

  @item{Dalla gabbia: usando solo @tt{scalpello-app-guarda},
        @tt{scalpello-app-premi} e @tt{scalpello-app-rispondi}, si porti
        @tt{AV-1} fino a @tt{fatta}. Quanti tasti servono, e perché non
        meno?}]
