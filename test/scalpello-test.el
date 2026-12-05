;;; scalpello-test.el --- Test delle librerie di casa  -*- lexical-binding: t; -*-

;;; Commentary:
;; Si eseguono senza pacchetti esterni e senza tmux:
;;   emacs --batch -L lisp -l test/scalpello-test.el -f ert-run-tests-batch-and-exit

;;; Code:

(require 'ert)
(require 'cl-lib)
(require 'scalpello-arpione)
(require 'scalpello-tmux)
(require 'scalpello-ocra)
(require 'scalpello-banco)
(require 'scalpello-emacs)
(require 'scalpello-emacs-prova)
(require 'scalpello-comandi)
(require 'scalpello-jira)
(require 'scalpello-opere)
(require 'giro)
(require 'scalpello-emacs-sessione)
(require 'scalpello-emacs-tasti)

;;;; Arpione

(defmacro scalpello-test--con-progetto (&rest corpo)
  "Esegue CORPO con un progetto finto in una cartella temporanea.
Dentro CORPO, `radice' è la cartella e i file a.el b.el c.el esistono."
  (declare (indent 0))
  `(let* ((radice (file-name-as-directory (make-temp-file "scalpello-" t)))
          (scalpello-arpione-file (expand-file-name "stato/arpione.eld" radice))
          (scalpello-arpione-radice-funzione (lambda () radice))
          (scalpello-arpione--liste nil)
          (scalpello-arpione--caricato nil))
     (dolist (f '("a.el" "b.el" "c.el"))
       (write-region "" nil (expand-file-name f radice)))
     (unwind-protect
         (progn ,@corpo)
       (dolist (b (buffer-list))
         (when (and (buffer-file-name b)
                    (string-prefix-p radice (buffer-file-name b)))
           (kill-buffer b)))
       (delete-directory radice t))))

(defun scalpello-test--visita (radice file)
  "Visita FILE sotto RADICE e restituisce il buffer."
  (find-file-noselect (expand-file-name file radice)))

(defun scalpello-test--aggiungi (radice file)
  "Aggiunge FILE all'arpione come farebbe l'utente."
  (with-current-buffer (scalpello-test--visita radice file)
    (scalpello-arpione-aggiungi)))

(ert-deftest scalpello-arpione-aggiunge-in-ordine-senza-doppioni ()
  (scalpello-test--con-progetto
    (scalpello-test--aggiungi radice "a.el")
    (scalpello-test--aggiungi radice "b.el")
    (scalpello-test--aggiungi radice "a.el")
    (should (equal (scalpello-arpione-lista radice) '("a.el" "b.el")))))

(ert-deftest scalpello-arpione-salta-al-posto ()
  (scalpello-test--con-progetto
    (scalpello-test--aggiungi radice "a.el")
    (scalpello-test--aggiungi radice "c.el")
    (with-current-buffer (scalpello-test--visita radice "b.el")
      (scalpello-arpione-vai-2)
      (should (equal (file-name-nondirectory buffer-file-name) "c.el")))
    (with-current-buffer (scalpello-test--visita radice "b.el")
      (should-error (scalpello-arpione-vai 3) :type 'user-error))))

(ert-deftest scalpello-arpione-sopravvive-al-riavvio ()
  (scalpello-test--con-progetto
    (scalpello-test--aggiungi radice "b.el")
    (should (file-exists-p scalpello-arpione-file))
    ;; Come se Emacs ripartisse: stato in memoria azzerato.
    (setq scalpello-arpione--liste nil
          scalpello-arpione--caricato nil)
    (should (equal (scalpello-arpione-lista radice) '("b.el")))))

(ert-deftest scalpello-arpione-menu-riordina-e-cancella ()
  (scalpello-test--con-progetto
    (dolist (f '("a.el" "b.el" "c.el"))
      (scalpello-test--aggiungi radice f))
    (with-current-buffer (scalpello-test--visita radice "a.el")
      (scalpello-arpione-menu))
    (with-current-buffer "*arpione*"
      (should (equal (buffer-string) "a.el\nb.el\nc.el\n"))
      (erase-buffer)
      (insert "c.el\n\n  a.el  \nc.el\n")
      (scalpello-arpione-menu-conferma))
    (should (equal (scalpello-arpione-lista radice) '("c.el" "a.el")))))

(ert-deftest scalpello-arpione-indicatore-in-mode-line ()
  (scalpello-test--con-progetto
    (scalpello-test--aggiungi radice "a.el")
    (scalpello-test--aggiungi radice "b.el")
    (with-current-buffer (scalpello-test--visita radice "b.el")
      (should (equal (scalpello-arpione-indicatore) "⚓2")))
    (with-current-buffer (scalpello-test--visita radice "c.el")
      (should-not (scalpello-arpione-indicatore)))))

;;;; Il cuore dell'arpione, compilato da bottega

(ert-deftest scalpello-arpione-cuore ()
  "Le funzioni compilate parlano liste e numeri di Emacs."
  (should (equal (scalpello-arpione-cuore-aggiungi "b.el" '("a.el")) '("a.el" "b.el")))
  (should (equal (scalpello-arpione-cuore-aggiungi "a.el" '("a.el" "b.el")) '("a.el" "b.el")))
  (should (equal (scalpello-arpione-cuore-aggiungi "a.el" nil) '("a.el")))   ; primo-posto
  (should (equal (scalpello-arpione-cuore-posto "b.el" '("a.el" "b.el")) '(2)))
  (should-not (scalpello-arpione-cuore-posto "c.el" '("a.el" "b.el"))))

;;;; tmux

(ert-deftest scalpello-tmux-argomenti ()
  (let ((scalpello-tmux-popup '("-w" "80%"))
        (scalpello-tmux-sessionizer "s"))
    (should (equal (scalpello-tmux--argomenti-sessionizer)
                   '("display-popup" "-E" "-w" "80%" "s"))))
  (should (equal (scalpello-tmux--argomenti-finestra "/p/" "go test ./...")
                 '("new-window" "-c" "/p/" "go test ./...")))
  (should (equal (scalpello-tmux--argomenti-finestra "/p/")
                 '("new-window" "-c" "/p/")))
  (should (equal (scalpello-tmux--bersaglio-completo ":2" "scalpello")
                 "scalpello:2"))
  (should (equal (scalpello-tmux--bersaglio-completo "%7" "scalpello") "%7"))
  (should (equal (scalpello-tmux--argomenti-invia "x:2" "make")
                 '(("send-keys" "-t" "x:2" "-l" "make")
                   ("send-keys" "-t" "x:2" "Enter")))))

(ert-deftest scalpello-tmux-invia-riga-corrente ()
  (let ((chiamate nil)
        (process-environment (cons "TMUX=/tmp/finto,1,0" process-environment)))
    (let ((scalpello-tmux-esegui-funzione
           (lambda (argomenti &optional _)
             (push argomenti chiamate)
             (when (equal (car argomenti) "display-message") "lavoro"))))
      (with-temp-buffer
        (insert "prima\n(+ 1 2)   \nultima")
        (goto-char (point-min))
        (forward-line 1)
        (scalpello-tmux-invia ":2")))
    (should (member '("send-keys" "-t" "lavoro:2" "-l" "(+ 1 2)") chiamate))
    (should (member '("send-keys" "-t" "lavoro:2" "Enter") chiamate))))

(ert-deftest scalpello-tmux-osc52 ()
  (should (equal (scalpello-tmux--osc52 "ciao") "\e]52;c;Y2lhbw==\a"))
  (should (equal (scalpello-tmux--osc52 "è") "\e]52;c;w6g=\a")))

(ert-deftest scalpello-tmux-appunti-mode-reversibile ()
  (let ((interprogram-cut-function #'ignore)
        (scalpello-tmux--taglio-precedente nil))
    (scalpello-tmux-appunti-mode 1)
    (scalpello-tmux-appunti-mode 1)     ; due volte: nessuna ricorsione
    (should (eq interprogram-cut-function #'scalpello-tmux-copia))
    (should (eq scalpello-tmux--taglio-precedente #'ignore))
    (scalpello-tmux-appunti-mode -1)
    (should (eq interprogram-cut-function #'ignore))))

;;;; Ocra

(ert-deftest scalpello-ocra-tavolozza-completa ()
  "Ogni ruolo usato dalla tabella delle face esiste in Ocra."
  (let ((nomi (mapcar #'car (scalpello-ocra-leggi))))
    (dolist (riga scalpello-ocra-facce)
      (dolist (ruolo (list (nth 1 riga) (nth 2 riga)))
        (when ruolo
          (should (memq ruolo nomi)))))))

(ert-deftest scalpello-ocra-attributi ()
  (should (equal (scalpello-ocra--attributi '(x ink surface grassetto corsivo) 'chiara)
                 '(:foreground "#15130f" :background "#efe0b4"
                   :weight bold :slant italic)))
  (should (equal (scalpello-ocra--attributi '(x nil nil (onda cinabro)) 'scura)
                 '(:underline (:style wave :color "#ee8f78"))))
  (should-error (scalpello-ocra--attributi '(x nil nil luccicante) 'scura)))

(ert-deftest scalpello-ocra-temi-si-alternano ()
  (let ((custom-enabled-themes custom-enabled-themes))
    (scalpello-ocra-attiva 'scura)
    (should (equal custom-enabled-themes '(ocra-scura)))
    (should (equal (face-background 'default) "#2a2418"))
    (scalpello-ocra-alterna)
    (should (equal custom-enabled-themes '(ocra)))
    (should (equal (face-foreground 'font-lock-string-face) "#38641f"))
    (disable-theme 'ocra)))

;;;; Banco

(defconst scalpello-test--botteghe
  '((garzoncello :segno "libro/garzoncello.scrbl")
    (bottega     :segno "bottega/core/kernel.rkt")))

(ert-deftest scalpello-banco-riconosce-la-bottega ()
  (let ((radice (file-name-as-directory (make-temp-file "banco-" t))))
    (unwind-protect
        (progn
          (should-not (scalpello-banco--riconosci radice scalpello-test--botteghe))
          (make-directory (expand-file-name "bottega/core" radice) t)
          (write-region "" nil (expand-file-name "bottega/core/kernel.rkt" radice))
          (should (eq (car (scalpello-banco--riconosci radice scalpello-test--botteghe))
                      'bottega)))
      (delete-directory radice t))))

(ert-deftest scalpello-banco-comando ()
  (should (equal (scalpello-banco--comando '("t" "make test") nil "/p/")
                 "make test"))
  (should (equal (scalpello-banco--comando '("c" "raco make -v %f") "/p/book/a b.rkt" "/p/")
                 "raco make -v book/a\\ b.rkt"))
  (should-error (scalpello-banco--comando '("c" "raco make %f") nil "/p/")
                :type 'user-error)
  (should (equal (scalpello-banco--comando '("t" "raco test tests/") nil "/p/"
                                           "nix develop --command sh -c %s")
                 "nix develop --command sh -c raco\\ test\\ tests/")))

(ert-deftest scalpello-banco-serve-nix ()
  (let ((radice (file-name-as-directory (make-temp-file "banco-" t))))
    (unwind-protect
        (progn
          (should-not (scalpello-banco--serve-nix-p radice nil))
          (write-region "" nil (expand-file-name "flake.nix" radice))
          (should (scalpello-banco--serve-nix-p radice '("HOME=/h")))
          (should-not (scalpello-banco--serve-nix-p radice '("IN_NIX_SHELL=impure"))))
      (delete-directory radice t))))

(ert-deftest scalpello-banco-le-botteghe-di-avit-io ()
  "Le ricette predefinite sono ben formate."
  (dolist (voce scalpello-banco-botteghe)
    (should (stringp (plist-get (cdr voce) :segno)))
    (should (stringp (plist-get (cdr voce) :lingua)))
    (dolist (ricetta (plist-get (cdr voce) :ricette))
      (should (stringp (nth 0 ricetta)))
      (should (stringp (nth 1 ricetta)))
      (should (memq (nth 2 ricetta) '(nil compila tmux))))))

;;;; L'SDK (emacs/) e i comandi scritti sopra (cuore/comandi.rkt)

(defun scalpello-test--sul-vero (segnato comando)
  "Esegue COMANDO in un buffer vero preparato da SEGNATO, come il buffer finto.
In SEGNATO un | è il punto; due | sono il segno e il punto.  Restituisce il
testo che resta, o \"rifiutato: …\" se il comando si rifiuta."
  (let ((pezzi (split-string segnato (regexp-quote "|"))))
    (with-temp-buffer
      (insert (apply #'concat pezzi))
      (pcase (length pezzi)
        (2 (goto-char (1+ (length (nth 0 pezzi)))))
        (3 (set-mark (1+ (length (nth 0 pezzi))))
           (goto-char (+ 1 (length (nth 0 pezzi)) (length (nth 1 pezzi)))))
        (_ (goto-char (point-min))))
      (condition-case errore
          (progn (scalpello-emacs-comando comando) (buffer-string))
        (user-error (concat "rifiutato: " (downcase (cadr errore))))))))

(ert-deftest scalpello-emacs-finto-e-vero-sono-d-accordo ()
  "Ciò che bottega dimostra sul buffer finto è ciò che accade in Emacs.
Per ogni caso: `prova', compilata da bottega, e il comando eseguito dal
guscio su un buffer vero devono dare lo stesso testo."
  (let ((casi
         `((,(scalpello-comandi-cuore-avvolgi) "ciao |mondo|" "ciao (mondo)")
           (,(scalpello-comandi-cuore-avvolgi) "|mondo| ciao" "(mondo) ciao")
           (,(scalpello-comandi-cuore-avvolgi) "ciao |mondo"
            "rifiutato: manca il segno: non c'è una regione")
           (,(scalpello-comandi-cuore-intesta "titolo") "uno\nd|ue" "titolo\nuno\ndue")
           (,(scalpello-comandi-cuore-commenta-riga) "(uno)\n(d|ue)\n(tre)" "(uno)\n;; (due)\n(tre)")
           (,(scalpello-comandi-cuore-commenta-riga) "|" ";; ")
           (,(scalpello-comandi-cuore-cancella-regione) "ab|cd|ef" "abef")
           (,(scalpello-comandi-cuore-cancella-indietro) "abc|def" "abdef")
           (,(scalpello-comandi-cuore-cancella-indietro) "|abc" "abc")
           ;; due inserimenti nello stesso posto: nell'ordine in cui sono scritti
           (((inserisci-a (qui) "1") (inserisci-a (qui) "2")) "a|b" "a12b")
           ;; togliere un tratto e scrivere al suo inizio: prima si toglie
           (((cancella-fra (inizio-riga) (fine-riga)) (inserisci-a (inizio-riga) "x")) "uno\nd|ue" "uno\nx")
           ;; un inserimento dentro un tratto che si cancella: rifiutato, e il testo non cambia
           (((cancella-fra (inizio-riga) (fine-riga)) (inserisci-a (qui) "x")) "ab|cd"
            "rifiutato: due modifiche toccano lo stesso tratto"))))
    (dolist (caso casi)
      (pcase-let ((`(,comando ,segnato ,atteso) caso))
        (should (equal (list segnato (scalpello-emacs-prova-prova comando segnato))
                       (list segnato atteso)))
        (should (equal (list segnato (scalpello-test--sul-vero segnato comando))
                       (list segnato atteso)))))))

(ert-deftest scalpello-emacs-il-punto-resta-al-suo-posto ()
  (with-temp-buffer
    (insert "abc def")
    (goto-char 5)
    (scalpello-intesta "titolo")
    (should (equal (buffer-string) "titolo\nabc def"))
    (should (looking-at "def"))))

(ert-deftest scalpello-emacs-un-solo-annulla ()
  "Le modifiche di un comando si annullano tutte insieme."
  (with-temp-buffer
    (buffer-enable-undo)
    (insert "ciao mondo")
    (undo-boundary)
    (set-mark 6) (goto-char 11)
    (scalpello-avvolgi)
    (should (equal (buffer-string) "ciao (mondo)"))
    ;; un passo solo di annullamento le toglie tutte e due
    (primitive-undo 1 buffer-undo-list)
    (should (equal (buffer-string) "ciao mondo"))))

(ert-deftest scalpello-emacs-ristretto ()
  "In un buffer ristretto l'SDK vede solo la parte visibile."
  (with-temp-buffer
    (insert "uno\ndue\ntre")
    (narrow-to-region 5 8)
    (scalpello-intesta ">")
    (widen)
    (should (equal (buffer-string) "uno\n>\ndue\ntre"))))

(ert-deftest scalpello-emacs-buffer-grande ()
  "Le prove non si ricalcolano a run-time: un buffer grande non costa."
  (with-temp-buffer
    (dotimes (_ 20000) (insert "una riga di testo qualunque\n"))
    (goto-char (point-max))
    (scalpello-intesta "titolo")
    (goto-char (point-min))
    (should (looking-at "titolo\n"))))

(ert-deftest scalpello-emacs-la-mappa-dimostrata-e-quella-vera ()
  "La mappa che bottega dimostra coerente è la mappa che Emacs usa."
  (unless (fboundp 'which-key-mode)       ; qui which-key non c'è: i tasti sì
    (defalias 'which-key-mode #'ignore))
  (let ((use-package-always-ensure nil)
        (inhibit-message t))
    (require 'scalpello-tasti))
  (let ((legami (scalpello-emacs-tasti-Mappa.legami (scalpello-emacs-tasti-scalpello))))
    (should (> (length legami) 20))
    (dolist (l legami)
      (let ((tasti (scalpello-emacs-tasti-descrivi-sequenza
                    (scalpello-emacs-tasti-Legame.tasti l)))
            (comando (intern (scalpello-emacs-tasti-Legame.comando l))))
        (should (equal (cons tasti (keymap-lookup nil tasti))
                       (cons tasti comando)))))))

;;;; Le applicazioni (emacs/app.rkt) e la prima, le issue (cuore/jira.rkt)

(defmacro scalpello-test--con-le-issue (&rest corpo)
  "Esegue CORPO nel buffer dell'applicazione, con un Jira finto appena nato."
  (declare (indent 0))
  `(let ((scalpello-jira-finto
          (list (list "AV-1" "Il sito non si costruisce" "da fare" "Manca il flake.lock.")
                (list "AV-2" "Il logo è storto" "in corso" "La sfera esce dal blocco.")
                (list "AV-3" "Scrivere il README" "fatta" "Fatto in dicembre.")))
         (inhibit-message t))
     (save-window-excursion
       (with-current-buffer (scalpello-jira)
         (unwind-protect (progn ,@corpo)
           (kill-buffer))))))

(defun scalpello-test--racconto ()
  "Ciò che si vede, come lo racconta `sessione' in bottega: lo schermo, poi i detti."
  (concat (buffer-substring-no-properties (point-min) (point-max))
          (mapconcat (lambda (s) (concat "\n» " s)) (reverse scalpello-app--detti) "")))

(ert-deftest scalpello-app-finta-e-vera-sono-d-accordo ()
  "La sessione che bottega dimostra nel mondo finto è quella che accade in Emacs.
Ogni caso: i tasti da premere (con la riga, e la risposta se segue una
domanda), e i messaggi corrispondenti per `sessione' nel mondo finto."
  (let ((casi
         '((() ())
           ((("RET" "AV-2")) ((apri "AV-2")))
           ((("s" "AV-1" "in corso")) ((sposta "AV-1")))
           ((("s" "AV-3")) ((sposta "AV-3")))
           ((("RET" "AV-2") ("RET" "AV-2") ("s" "AV-2" "da fare") ("s" "AV-2" "in corso"))
            ((apri "AV-2") (apri "AV-2") (sposta "AV-2") (sposta "AV-2"))))))
    (dolist (caso casi)
      (pcase-let ((`(,tasti ,messaggi) caso))
        (scalpello-test--con-le-issue
          (dolist (tasto tasti)
            (scalpello-app-premi (nth 0 tasto) (nth 1 tasto))
            (when (nth 2 tasto)
              (scalpello-app-rispondi (nth 2 tasto))))
          (should (equal (scalpello-test--racconto)
                         (scalpello-emacs-sessione-sessione
                          (scalpello-jira-cuore-jira) #'scalpello-jira-cuore-jira-finto messaggi))))))))

(ert-deftest scalpello-app-la-domanda-in-sospeso ()
  "Guidata da fuori, una domanda aspetta: la si vede, e vale solo una delle sue scelte."
  (scalpello-test--con-le-issue
    (let ((visto (scalpello-app-premi "s" "AV-1")))
      (should (equal (plist-get visto :domanda) '("Sposta AV-1 in" ("in corso")))))
    ;; finché aspetta non si premono altri tasti, come con il minibuffer aperto
    (should-error (scalpello-app-premi "RET" "AV-2") :type 'user-error)
    ;; «fatta» da «da fare» non è offerta: la risposta non passa
    (should-error (scalpello-app-rispondi "fatta") :type 'user-error)
    (let ((visto (scalpello-app-rispondi "in corso")))
      (should-not (plist-get visto :domanda))
      (should (equal (plist-get visto :detto) "AV-1: ora è «in corso»")))
    (should-error (scalpello-app-rispondi "in corso") :type 'user-error)))

(ert-deftest scalpello-app-guarda-e-premi ()
  "Chi può solo guardare e premere vede lo schermo come dato, e i tasti di ogni riga."
  (scalpello-test--con-le-issue
    (let ((visto (scalpello-app-guarda)))
      (should (equal (plist-get visto :titolo) "Le mie issue"))
      (should (equal (mapcar #'car (plist-get visto :righe)) '("AV-1" "AV-2" "AV-3")))
      (should (equal (nth 2 (car (plist-get visto :righe))) '(("RET" . "apri") ("s" . "sposta"))))
      (should (equal (plist-get visto :ovunque) '(("g" . "ricarica")))))
    ;; i tasti di Emacs restano di Emacs: C-n scende di una riga
    (should (equal (plist-get (scalpello-app-premi "C-n" "AV-1") :punto) "AV-2"))
    ;; una riga che non c'è, e un tasto che lì non vale
    (should-error (scalpello-app-premi "RET" "AV-9") :type 'user-error)
    (scalpello-app-premi "RET" "AV-2")
    (should-error (scalpello-app-premi "s" "AV-2/descrizione") :type 'user-error)))

(ert-deftest scalpello-app-il-punto-resta-sulla-sua-riga ()
  "Dopo che lo schermo è stato ridisegnato il punto è ancora sulla stessa issue."
  (scalpello-test--con-le-issue
    (scalpello-app-premi "RET" "AV-1")           ; si apre AV-1: sotto compare una riga in più
    (scalpello-app--vai-alla-riga "AV-3")
    (scalpello-app-premi "RET" "AV-1")           ; si richiude: le righe sotto risalgono
    (should (equal (plist-get (scalpello-app-guarda) :punto) "AV-1"))
    (scalpello-app--vai-alla-riga "AV-3")
    (scalpello-app-tasto "g")                    ; ricarica: tutto lo schermo è riscritto
    (should (looking-at "AV-3"))))

(ert-deftest scalpello-app-la-domanda-e-di-emacs ()
  "Senza risposte pronte, a chiedere è il minibuffer di Emacs, con le sole scelte ammesse."
  (scalpello-test--con-le-issue
    (let (chiesto)
      (cl-letf (((symbol-function 'completing-read)
                 (lambda (domanda scelte &rest _)
                   (setq chiesto (list domanda scelte))
                   "in revisione")))
        (scalpello-app--vai-alla-riga "AV-2")
        (scalpello-app-tasto "s"))               ; come dalla tastiera
      (should (equal chiesto '("Sposta AV-2 in: " ("da fare" "in revisione"))))
      (should (equal (nth 2 (assoc "AV-2" scalpello-jira-finto)) "in revisione")))))

;;;; Works on clusters (cuore/opere.rkt): the loop, on pretend clusters

(ert-deftest scalpello-opere-the-loop-closes ()
  "Declare in git, sync, observe, change, refuse: every step of giro/giro.el."
  (let ((inhibit-message t))
    (should (zerop (giro-run-fake)))))

(ert-deftest scalpello-opere-an-adapter-is-not-believed ()
  "What was written is read back: an adapter that writes something else is caught."
  (require 'fake-cluster)
  (fake-cluster-reset)
  (let* ((inhibit-message t)
         (scalpello-opere-kubectl-funzione #'fake-cluster-kubectl)
         (repo (giro--make-repo))
         (cluster (car giro-clusters))
         (file (scalpello-opere--file repo cluster "api"))
         (before (with-temp-buffer (insert-file-contents file) (buffer-string)))
         (honest (symbol-function 'scalpello-opere--scrivi)))
    ;; an adapter that always writes one replica less than it was asked
    (cl-letf (((symbol-function 'scalpello-opere--scrivi)
               (lambda (file new) (funcall honest file (list (nth 0 new) (1- (nth 1 new)))))))
      (should-error (scalpello-opere-cambia repo cluster "api" (list giro-image 4)) :type 'error))
    ;; nothing was committed, and the file is as it was
    (should (equal (scalpello-opere--git repo "rev-list" "--count" "HEAD") "1"))
    (should (equal (with-temp-buffer (insert-file-contents file) (buffer-string)) before))))

(ert-deftest scalpello-opere-reads-what-kubectl-says ()
  "A Deployment as a real cluster prints it, mid-rollout and settled."
  (let* ((deployment
          (lambda (ready updated observed)
            (scalpello-opere--json
             (format "{\"metadata\":{\"name\":\"api\",\"generation\":4},
                       \"spec\":{\"replicas\":3,\"template\":{\"spec\":{\"containers\":[{\"image\":\"api:1.4.2\"}]}}},
                       \"status\":{\"observedGeneration\":%d,\"updatedReplicas\":%d%s}}"
                     observed updated (if ready (format ",\"readyReplicas\":%d" ready) ""))))))
    (should (equal (scalpello-opere--chiesto (funcall deployment 3 3 4)) '("api:1.4.2" 3)))
    (should (equal (scalpello-opere--osservato (funcall deployment 3 3 4)) '(3 "api:1.4.2")))
    ;; no readyReplicas at all means none; an old generation or a rollout under way hides the image
    (should (equal (scalpello-opere--osservato (funcall deployment nil 3 4)) '(0 "api:1.4.2")))
    (should (equal (scalpello-opere--osservato (funcall deployment 3 3 3)) '(3 "(in aggiornamento)")))
    (should (equal (scalpello-opere--osservato (funcall deployment 2 1 4)) '(2 "(in aggiornamento)")))))

;;; scalpello-test.el ends here
