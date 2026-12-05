;;; scalpello-app.el --- Il guscio delle applicazioni  -*- lexical-binding: t; -*-

;;; Commentary:
;; Un'applicazione scritta in bottega (emacs/app.rkt) è fatta di dati e
;; di funzioni pure: un modello, come un messaggio lo cambia, come lo si
;; mostra.  Questo file è il suo guscio, uno per tutte le applicazioni:
;; le dà un buffer, disegna lo schermo che lei descrive, fa dei suoi
;; tasti dei messaggi, esegue le richieste e le riporta le risposte.
;;
;; Che cosa il guscio NON fa, perché Emacs lo fa già: muoversi e cercare
;; nel buffer (C-n, C-s, M-<…), chiudere la finestra (q, da
;; `special-mode'), far scegliere fra più risposte (`completing-read',
;; quindi vertico), dire una parola (`message').  L'SDK è un tramite
;; verso queste cose, non un loro rifacimento.
;;
;; Tutto ciò che passa fra il cuore e il guscio è un dato.  Per questo
;; un'applicazione si può guidare anche senza tastiera, con due sole
;; funzioni: `scalpello-app-guarda' restituisce ciò che si vede (lo
;; schermo com'è descritto, con i tasti che valgono riga per riga, e la
;; domanda in sospeso se c'è), `scalpello-app-premi' preme un tasto
;; passando dalla mappa vera, `scalpello-app-rispondi' risponde a una
;; domanda con una delle sue scelte.  Chi usa solo queste tre non può
;; fare niente che una persona non potrebbe.
;;
;; Per chi comincia — che cosa si impara leggendo questo file:
;;
;; - `define-derived-mode' crea un modo maggiore a partire da un altro:
;;   qui da `special-mode', il modo dei buffer che si guardano e non si
;;   scrivono (sola lettura, q per uscire).
;; - Una «text property» è un'etichetta attaccata a un tratto di testo:
;;   ogni riga porta la sua chiave, e così si sa su quale issue è il
;;   punto senza leggere il testo.
;; - Una chiusura (`lambda' che ricorda le variabili intorno) è il modo
;;   in cui una risposta, anche se arriva più tardi, ritrova il suo buffer.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'scalpello-emacs-app)

(defvar-local scalpello-app--app nil "L'applicazione di questo buffer.")
(defvar-local scalpello-app--modello nil "Il suo modello, adesso.")
(defvar-local scalpello-app--schermo nil "Lo schermo disegnato per ultimo.")
(defvar-local scalpello-app--servizi nil "Alist NOME → funzione (ARGOMENTI RISPONDI).")
(defvar-local scalpello-app--detti nil "Ciò che l'applicazione ha detto, dall'ultimo al primo.")

(defvar-local scalpello-app--domanda nil
  "La domanda in sospeso, se c'è: (ETICHETTA CHE-COSA SCELTE).")

(defvar scalpello-app--da-fuori nil
  "Non-nil mentre l'applicazione è guidata con `scalpello-app-premi'.
Allora una domanda non apre il minibuffer: resta in sospeso, la si vede
con `scalpello-app-guarda' e le si risponde con `scalpello-app-rispondi'.")

(define-derived-mode scalpello-app-mode special-mode "App"
  "Il modo dei buffer di un'applicazione scritta sull'SDK."
  (setq truncate-lines t)
  (setq header-line-format '(:eval (scalpello-app--suggerimenti))))

;;;; Dal mondo al cuore

(defun scalpello-app--dato (x)
  "X, un valore di Emacs Lisp, come Dato di bottega."
  (cond ((null x) '(nulla))
        ((stringp x) (list 'stringa x))
        ((natnump x) (list 'numero x))
        ((consp x) (list 'coppia (scalpello-app--dato (car x)) (scalpello-app--dato (cdr x))))
        (t (list 'stringa (format "%s" x)))))

;;;; Disegnare

(defun scalpello-app--riga-qui ()
  "La riga dello schermo su cui è il punto, o nil."
  (let ((chiave (get-text-property (line-beginning-position) 'scalpello-chiave)))
    (and chiave
         (cl-find chiave (nth 2 scalpello-app--schermo) :key #'cadr :test #'equal))))

(defun scalpello-app--azioni-qui ()
  "Le azioni che valgono adesso: quelle della riga, poi quelle di ovunque."
  (append (nth 3 (scalpello-app--riga-qui)) (nth 3 scalpello-app--schermo)))

(defun scalpello-app--suggerimenti ()
  "I tasti che valgono dov'è il punto, per la riga in cima alla finestra."
  (mapconcat (lambda (a) (format " %s %s " (propertize (nth 1 a) 'face 'bold) (nth 2 a)))
             (scalpello-app--azioni-qui) ""))

(defun scalpello-app--vai-alla-riga (chiave)
  "Porta il punto all'inizio della riga CHIAVE; nil se non c'è."
  ;; riga per riga, con `equal': due stringhe uguali non sono lo stesso oggetto
  (let ((dove (save-excursion
                (goto-char (point-min))
                (cl-loop until (eobp)
                         when (equal (get-text-property (point) 'scalpello-chiave) chiave)
                         return (point)
                         do (forward-line 1)))))
    (and dove (goto-char dove))))

(defun scalpello-app--ridisegna ()
  "Riscrive il buffer secondo il modello, e rimette il punto sulla sua riga."
  (let* ((schermo (scalpello-emacs-app-app-schermo scalpello-app--app scalpello-app--modello))
         (chiave (get-text-property (line-beginning-position) 'scalpello-chiave))
         (inhibit-read-only t))
    (setq scalpello-app--schermo schermo)
    (erase-buffer)
    (insert (propertize (nth 1 schermo) 'face 'bold))
    (dolist (riga (nth 2 schermo))
      (insert "\n" (propertize (nth 2 riga) 'scalpello-chiave (nth 1 riga))))
    ;; ogni tasto che lo schermo nomina porta allo stesso comando, che guarda dov'è il punto
    (let ((mappa (make-sparse-keymap)))
      (set-keymap-parent mappa scalpello-app-mode-map)
      (dolist (a (append (cl-mapcan (lambda (r) (copy-sequence (nth 3 r))) (nth 2 schermo))
                         (nth 3 schermo)))
        (keymap-set mappa (nth 1 a) #'scalpello-app-tasto))
      (use-local-map mappa))
    (or (and chiave (scalpello-app--vai-alla-riga chiave))
        (progn (goto-char (point-min)) (forward-line 1)))))

;;;; Il ciclo: un passo, le sue richieste, le risposte

(defun scalpello-app--passo (passo)
  "Prende PASSO dal cuore: il modello nuovo e le richieste da eseguire."
  (pcase-let ((`(passo ,modello ,richieste) passo))
    (setq scalpello-app--modello modello)
    (scalpello-app--ridisegna)
    (dolist (r richieste)
      (scalpello-app--richiesta r))))

(defun scalpello-app--risposta (buffer etichetta dati)
  "Riporta al cuore di BUFFER la risposta DATI, con la sua ETICHETTA."
  (when (buffer-live-p buffer)
    (with-current-buffer buffer
      (scalpello-app--passo
       (scalpello-emacs-app-app-risposta scalpello-app--app scalpello-app--modello
                                         etichetta (scalpello-app--dato dati))))))

(defun scalpello-app--richiesta (r)
  "Esegue la richiesta R con ciò che Emacs ha già."
  (let ((buffer (current-buffer)))
    (pcase r
      (`(di ,s)
       (push s scalpello-app--detti)
       (message "%s" s))
      (`(domanda ,etichetta ,che-cosa ,scelte)
       (if scalpello-app--da-fuori
           (setq scalpello-app--domanda (list etichetta che-cosa scelte))
         ;; a chiedere è Emacs: il minibuffer, con il completamento e le sole scelte ammesse
         (scalpello-app--risposta
          buffer etichetta (completing-read (concat che-cosa ": ") scelte nil t))))
      (`(chiama ,etichetta ,servizio ,argomenti)
       (let ((funzione (alist-get servizio scalpello-app--servizi nil nil #'equal)))
         (unless funzione
           (user-error "Nessuno risponde al servizio «%s»" servizio))
         (funcall funzione argomenti
                  (lambda (dati) (scalpello-app--risposta buffer etichetta dati)))))
      (_ (error "Il guscio non conosce questa richiesta: %S" r)))))

;;;; Comandi

(defun scalpello-app-tasto (tasto)
  "Manda al cuore il messaggio che lo schermo lega a TASTO, dov'è il punto."
  (interactive (list (key-description (this-command-keys-vector))))
  (let ((azione (cl-find tasto (scalpello-app--azioni-qui) :key #'cadr :test #'equal)))
    (unless azione
      (user-error "Qui %s non fa niente" tasto))
    (scalpello-app--passo
     (scalpello-emacs-app-app-premuto scalpello-app--app scalpello-app--modello (nth 3 azione)))))

(defun scalpello-app-avvia (nome app servizi)
  "Apre l'applicazione APP in un buffer chiamato NOME.
SERVIZI è un'alist da nome di servizio a funzione di due argomenti:
la lista degli argomenti, e la funzione da chiamare con la risposta."
  (let ((buffer (get-buffer-create nome)))
    (with-current-buffer buffer
      (scalpello-app-mode)
      (setq scalpello-app--app app
            scalpello-app--servizi servizi
            scalpello-app--detti nil
            scalpello-app--domanda nil)
      (scalpello-app--passo (scalpello-emacs-app-app-avvio app)))
    (pop-to-buffer-same-window buffer)
    buffer))

;;;; Guardare e premere: l'applicazione senza tastiera

(defun scalpello-app-guarda (&optional buffer)
  "Ciò che si vede nell'applicazione di BUFFER (o del buffer corrente).
Una plist: :titolo, :righe (ognuna CHIAVE, SCRITTA e i suoi tasti come
coppie (TASTO . NOME)), :ovunque (i tasti che valgono su ogni riga),
:punto (la chiave della riga su cui è il punto), :detto (l'ultima
parola detta) e :domanda (CHE-COSA e le SCELTE, se una domanda aspetta
risposta).  È lo schermo che il cuore ha descritto, non il testo
riletto dal buffer."
  (with-current-buffer (or buffer (current-buffer))
    (let ((tasti (lambda (azioni) (mapcar (lambda (a) (cons (nth 1 a) (nth 2 a))) azioni))))
      (list :titolo (nth 1 scalpello-app--schermo)
            :righe (mapcar (lambda (r) (list (nth 1 r) (nth 2 r) (funcall tasti (nth 3 r))))
                           (nth 2 scalpello-app--schermo))
            :ovunque (funcall tasti (nth 3 scalpello-app--schermo))
            :punto (get-text-property (line-beginning-position) 'scalpello-chiave)
            :detto (car scalpello-app--detti)
            :domanda (and scalpello-app--domanda (cdr scalpello-app--domanda))))))

(defun scalpello-app-premi (tasto &optional chiave buffer)
  "Preme TASTO nell'applicazione di BUFFER, dopo essere andati sulla riga CHIAVE.
Il tasto passa dalla mappa del buffer, come se venisse dalla tastiera:
vale ciò che varrebbe per una persona, compresi i tasti di Emacs.
Restituisce ciò che si vede dopo."
  (with-current-buffer (or buffer (current-buffer))
    (when scalpello-app--domanda
      (user-error "C'è una domanda in sospeso: %s" (nth 1 scalpello-app--domanda)))
    (when chiave
      (or (scalpello-app--vai-alla-riga chiave)
          (user-error "Non c'è una riga «%s»" chiave)))
    (let ((comando (key-binding (kbd tasto)))
          (scalpello-app--da-fuori t))
      (cond ((eq comando #'scalpello-app-tasto) (scalpello-app-tasto tasto))
            ((commandp comando) (call-interactively comando))
            (t (user-error "Qui %s non fa niente" tasto))))
    (scalpello-app-guarda)))

(defun scalpello-app-rispondi (risposta &optional buffer)
  "Risponde RISPOSTA alla domanda in sospeso nell'applicazione di BUFFER.
Vale solo una delle scelte offerte, come nel minibuffer.  Restituisce
ciò che si vede dopo."
  (with-current-buffer (or buffer (current-buffer))
    (pcase-let ((`(,etichetta ,che-cosa ,scelte)
                 (or scalpello-app--domanda (user-error "Nessuna domanda in sospeso"))))
      (unless (member risposta scelte)
        (user-error "«%s» non è fra le scelte di «%s»: %s"
                    risposta che-cosa (string-join scelte ", ")))
      (setq scalpello-app--domanda nil)
      (let ((scalpello-app--da-fuori t))
        (scalpello-app--risposta (current-buffer) etichetta risposta)))
    (scalpello-app-guarda)))

(provide 'scalpello-app)
;;; scalpello-app.el ends here
