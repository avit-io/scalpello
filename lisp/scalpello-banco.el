;;; scalpello-banco.el --- Il banco di lavoro: ricette e quaderni per progetto  -*- lexical-binding: t; -*-

;;; Commentary:
;; Il banco è dove Scalpello incontra i progetti di avit-io.  Fa due cose:
;;
;; - Riconosce in quale «bottega» sei (garzoncello, bottega, Scalpello
;;   stesso, o altre che aggiungi) e ti offre le sue ricette: i comandi che
;;   in quel progetto si lanciano sempre.  `scalpello-banco-ricetta' le
;;   elenca, tu ne scegli una, parte in un buffer di compilazione dove
;;   M-g n e M-g p saltano da un errore all'altro.
;;
;; - Ti dà un quaderno: un file Racket per progetto, fuori dal repo, dove
;;   battere gli esempi invece di leggerli soltanto, come chiede
;;   garzoncello.  Con racket-mode, C-c C-k lo esegue e apre il prompt.
;;
;; Per chi comincia — che cosa si impara leggendo questo file:
;;
;; - `defcustom' dichiara una variabile che l'utente può cambiare, anche da
;;   M-x customize.  Qui la variabile è una tabella: aggiungere una bottega
;;   vuol dire aggiungere una lista, senza scrivere codice.
;; - Una «plist» è una lista di coppie chiave-valore scritte in fila:
;;   (:segno "x" :lingua racket).  `plist-get' legge una chiave.
;; - `let' con `default-directory' cambia la cartella corrente solo per il
;;   tempo di quel `let': è il «legame dinamico» di Emacs Lisp, quello che
;;   Racket non ha (vedi doc/leggere.scrbl).
;; - Le funzioni con -- nel nome sono private per convenzione, e sono pure:
;;   ricevono tutto ciò che serve come argomento.  Per questo i test le
;;   provano senza aprire progetti veri.
;;
;; Libreria: dipende da Emacs e da `scalpello-tmux'; caricarla non cambia nulla.

;;; Code:

(require 'project)
(require 'subr-x)
(require 'scalpello-tmux)

(defgroup scalpello-banco nil
  "Ricette e quaderni per progetto."
  :group 'tools
  :prefix "scalpello-banco-")

(defcustom scalpello-banco-botteghe
  '((garzoncello
     :segno "libro/garzoncello.scrbl"
     :lingua "racket/base"
     :ricette (("costruisci il libro"   "nix build .#site")
               ("verifica da zero"      "nix flake check")
               ("prompt Racket"         "racket" tmux)))
    (bottega
     :segno "bottega/core/kernel.rkt"
     :lingua "bottega"
     :ricette (("controlla questo modulo" "raco make -v %f")
               ("test del linguaggio"     "raco test tests/ ocra/main.rkt")
               ("verifica da zero"        "nix flake check")
               ("prompt Racket"           "racket" tmux)))
    (scalpello
     :segno "lisp/scalpello-nucleo.el"
     :lingua "racket/base"
     :ricette (("test"                    "make test")
               ("il sito"                 "nix build .#site")
               ("rigenera i colori Ocra"  "nix run .#ocra > lisp/scalpello-ocra-colori.eld")
               ("ridisegna il logo"       "make logo")
               ("ricompila il cuore"      "nix run .#cuore > lisp/scalpello-arpione-cuore.el")
               ("verifica da zero"        "nix flake check"))))
  "Le botteghe che il banco sa riconoscere.
Ogni voce è (NOME :segno FILE :lingua LANG :ricette RICETTE).

:segno   un file che c'è solo in quel progetto, relativo alla radice.
:lingua  il #lang del quaderno.
:ricette liste (NOME COMANDO [DOVE]).  Nel COMANDO, %f diventa il file
         del buffer, relativo alla radice.  DOVE è `compila' (predefinito:
         un buffer di compilazione) o `tmux' (una finestra tmux, per i
         comandi interattivi come un prompt)."
  :type '(alist :key-type symbol :value-type plist))

(defcustom scalpello-banco-avvolgi "nix develop --command sh -c %s"
  "Come eseguire un comando nell'ambiente Nix del progetto.
Si usa quando il progetto ha un flake.nix ma l'ambiente non è già
caricato (per esempio da direnv con envrc).  nil per non avvolgere mai."
  :type '(choice string (const nil)))

(defcustom scalpello-banco-quaderni
  (expand-file-name "quaderni/"
                    (if (boundp 'scalpello-stato-dir)
                        scalpello-stato-dir
                      user-emacs-directory))
  "Cartella dei quaderni, uno per bottega."
  :type 'directory)

;;;; Funzioni pure

(defun scalpello-banco--riconosci (radice botteghe)
  "La voce di BOTTEGHE il cui segno esiste sotto RADICE, o nil."
  ;; `seq-find' restituisce il primo elemento per cui la funzione dice sì.
  (seq-find (lambda (voce)
              (file-exists-p
               (expand-file-name (plist-get (cdr voce) :segno) radice)))
            botteghe))

(defun scalpello-banco--comando (ricetta file radice &optional avvolgi)
  "Il comando shell della RICETTA, pronto da eseguire in RADICE.
FILE è il file del buffer (o nil); AVVOLGI, se non nil, è un modello
come `scalpello-banco-avvolgi'."
  (let* ((modello (nth 1 ricetta))
         (relativo (and file (file-relative-name file radice)))
         (comando
          (if (string-search "%f" modello)
              (if relativo
                  (string-replace "%f" (shell-quote-argument relativo) modello)
                (user-error "La ricetta «%s» vuole un file" (car ricetta)))
            modello)))
    (if avvolgi
        (format avvolgi (shell-quote-argument comando))
      comando)))

(defun scalpello-banco--serve-nix-p (radice ambiente)
  "Non-nil se in RADICE c'è un flake e AMBIENTE non è già quello di Nix.
AMBIENTE è una lista di \"VAR=valore\", come `process-environment'."
  (and (file-exists-p (expand-file-name "flake.nix" radice))
       (not (seq-some (lambda (v) (string-prefix-p "IN_NIX_SHELL=" v))
                      ambiente))))

;;;; Contesto

(defun scalpello-banco--radice ()
  "Radice del progetto corrente."
  (if-let ((progetto (project-current nil)))
      (expand-file-name (project-root progetto))
    (user-error "Non sei in un progetto")))

(defun scalpello-banco-bottega ()
  "La bottega del progetto corrente: (NOME . PLIST), o nil."
  (scalpello-banco--riconosci (scalpello-banco--radice) scalpello-banco-botteghe))

;;;; Comandi

;;;###autoload
(defun scalpello-banco-ricetta ()
  "Sceglie una ricetta della bottega corrente e la esegue."
  (interactive)
  (let* ((radice (scalpello-banco--radice))
         (voce (or (scalpello-banco--riconosci radice scalpello-banco-botteghe)
                   (user-error "Il banco non conosce questo progetto: vedi `scalpello-banco-botteghe'")))
         (ricette (plist-get (cdr voce) :ricette))
         (nome (completing-read (format "Ricetta (%s): " (car voce))
                                (mapcar #'car ricette) nil t))
         (ricetta (assoc nome ricette))
         (avvolgi (and scalpello-banco-avvolgi
                       (scalpello-banco--serve-nix-p radice process-environment)
                       scalpello-banco-avvolgi))
         (comando (scalpello-banco--comando ricetta buffer-file-name radice avvolgi)))
    (if (eq (nth 2 ricetta) 'tmux)
        (let ((default-directory radice))
          (scalpello-tmux-finestra comando))
      ;; `compile' lavora in `default-directory': lo leghiamo alla radice
      ;; solo per questa chiamata.
      (let ((default-directory radice))
        (compile comando)))))

;;;###autoload
(defun scalpello-banco-quaderno ()
  "Apre il quaderno della bottega corrente: un file Racket fuori dal repo."
  (interactive)
  (let* ((voce (scalpello-banco-bottega))
         (nome (if voce (symbol-name (car voce)) "generale"))
         (lingua (or (plist-get (cdr voce) :lingua) "racket/base"))
         (file (expand-file-name (concat nome ".rkt") scalpello-banco-quaderni)))
    (make-directory scalpello-banco-quaderni t)
    (unless (file-exists-p file)
      (with-temp-file file
        (insert "#lang " lingua "\n"
                ";; Quaderno di " nome ": qui si battono gli esempi.\n"
                ";; C-c C-k esegue il file e apre il prompt; C-x C-e valuta\n"
                ";; l'espressione prima del cursore.\n\n")))
    (find-file file)
    (goto-char (point-max))))

(provide 'scalpello-banco)
;;; scalpello-banco.el ends here
