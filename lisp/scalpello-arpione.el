;;; scalpello-arpione.el --- Pochi file, salti immediati  -*- lexical-binding: t; -*-

;;; Commentary:
;; L'idea di harpoon, scritta da zero in Emacs Lisp.  Per ogni progetto
;; si tiene una lista breve e ordinata di file; ciascuno ha un tasto.
;;
;; - `scalpello-arpione-aggiungi'  aggiunge il file corrente in coda
;; - `scalpello-arpione-menu'      apre la lista come testo modificabile:
;;                                 riordini o cancelli righe, poi C-c C-c
;; - `scalpello-arpione-vai-1'…4   saltano al file in quella posizione
;;
;; Libreria: caricarla non cambia nulla; dipende solo da Emacs e dal suo
;; cuore.  Le liste vivono in un file `lisp-data' leggibile a mano.
;;
;; Il cuore — che cosa vuol dire aggiungere un file, dove sta un file —
;; non è scritto qui: è in cuore/arpione.rkt, in bottega, insieme ai
;; teoremi che lo riguardano (per esempio che l'arpione non cresce mai di
;; più di un posto).  bottega lo controlla e lo compila in
;; scalpello-arpione-cuore.el; questo file fa il resto: aprire i file,
;; salvare le liste, il menu.
;;
;; Per chi comincia — che cosa si impara leggendo questo file:
;;
;; - Lo stato è una «alist», una lista di coppie (CHIAVE . VALORE):
;;   (("/progetti/scalpello/" "init.el" "lisp/scalpello-arpione.el") ...).
;;   `alist-get' legge una chiave; con `setf' la si scrive.
;; - Salvare vuol dire stampare la lista con `pp' (pretty print); caricare
;;   vuol dire rileggerla con `read'.  Nessun formato da inventare: il
;;   formato dei dati è quello del codice.
;; - `defvar-local' dichiara una variabile con un valore per ogni buffer:
;;   la radice del progetto si calcola una volta per buffer e si ricorda.
;; - La macro `scalpello-arpione--definisci-salti' scrive nove funzioni
;;   al posto nostro.  Una macro è una funzione che riceve codice e
;;   restituisce codice: M-x pp-macroexpand-last-sexp dopo la sua
;;   chiamata mostra le nove `defun' che produce.
;; - `user-error' segnala un errore dell'utente («posto vuoto») senza
;;   aprire il debugger: è un messaggio, non un guasto.

;;; Code:

(require 'project)
(require 'seq)
(require 'subr-x)
(require 'scalpello-arpione-cuore)     ; compilato da cuore/arpione.rkt

(defgroup scalpello-arpione nil
  "Salti rapidi tra pochi file per progetto."
  :group 'convenience
  :prefix "scalpello-arpione-")

(defcustom scalpello-arpione-file
  (expand-file-name "arpione.eld"
                    (if (boundp 'scalpello-stato-dir)
                        scalpello-stato-dir
                      user-emacs-directory))
  "File in cui si conservano le liste, una per progetto."
  :type 'file)

(defcustom scalpello-arpione-radice-funzione
  #'scalpello-arpione--radice-progetto
  "Funzione senza argomenti che restituisce la radice del progetto."
  :type 'function)

;;;; Stato

(defvar scalpello-arpione--liste nil
  "Alist (RADICE . FILE...).  I FILE sono relativi a RADICE.")

(defvar scalpello-arpione--caricato nil
  "Non-nil quando `scalpello-arpione-file' è già stato letto.")

(defvar-local scalpello-arpione--radice-buffer nil
  "Radice del progetto calcolata una volta per buffer.")

(defun scalpello-arpione--radice-progetto ()
  "Radice del progetto corrente, o la cartella del buffer."
  (if-let ((progetto (project-current nil)))
      (project-root progetto)
    default-directory))

(defun scalpello-arpione--radice ()
  "Radice normalizzata del progetto del buffer corrente."
  (or scalpello-arpione--radice-buffer
      (setq scalpello-arpione--radice-buffer
            (file-name-as-directory
             (expand-file-name (funcall scalpello-arpione-radice-funzione))))))

(defun scalpello-arpione--carica ()
  "Legge le liste dal disco, una sola volta."
  (unless scalpello-arpione--caricato
    (setq scalpello-arpione--liste
          (when (file-readable-p scalpello-arpione-file)
            (with-temp-buffer
              (insert-file-contents scalpello-arpione-file)
              (ignore-errors (read (current-buffer))))))
    (setq scalpello-arpione--caricato t)))

(defun scalpello-arpione--salva ()
  "Scrive le liste sul disco."
  (make-directory (file-name-directory scalpello-arpione-file) t)
  (let ((print-length nil)
        (print-level nil))
    (with-temp-file scalpello-arpione-file
      (insert ";; -*- mode: lisp-data -*-\n;; Scritto da scalpello-arpione.\n")
      (pp scalpello-arpione--liste (current-buffer)))))

(defun scalpello-arpione-lista (&optional radice)
  "File dell'arpione per RADICE (predefinita: il progetto corrente)."
  (scalpello-arpione--carica)
  (cdr (assoc (or radice (scalpello-arpione--radice)) scalpello-arpione--liste)))

(defun scalpello-arpione--imposta (radice file)
  "Sostituisce la lista di RADICE con FILE e salva."
  (scalpello-arpione--carica)
  (setf (alist-get radice scalpello-arpione--liste nil 'remove #'equal) file)
  (scalpello-arpione--salva))

(defun scalpello-arpione--file-corrente (radice)
  "File del buffer corrente, relativo a RADICE, o nil."
  (when-let ((file (buffer-file-name (buffer-base-buffer))))
    (file-relative-name file radice)))

;;;; Comandi

;;;###autoload
(defun scalpello-arpione-aggiungi ()
  "Aggiunge il file corrente in coda all'arpione del progetto."
  (interactive)
  (let* ((radice (scalpello-arpione--radice))
         (file (or (scalpello-arpione--file-corrente radice)
                   (user-error "Arpione: il buffer non visita un file")))
         (lista (scalpello-arpione-lista radice))
         ;; La decisione è del cuore, scritto e dimostrato in bottega.
         (nuova (scalpello-arpione-cuore-aggiungi file lista)))
    (if (equal nuova lista)
        (message "Arpione: %s è già al posto %d"
                 file (car (scalpello-arpione-cuore-posto file lista)))
      (scalpello-arpione--imposta radice nuova)
      (message "Arpione: %s → %d" file (length nuova)))))

;;;###autoload
(defun scalpello-arpione-vai (n)
  "Visita il file al posto N (da 1) dell'arpione del progetto."
  (interactive "p")
  (let* ((radice (scalpello-arpione--radice))
         (file (nth (1- n) (scalpello-arpione-lista radice))))
    (unless file
      (user-error "Arpione: posto %d vuoto" n))
    (find-file (expand-file-name file radice))))

(defmacro scalpello-arpione--definisci-salti (quanti)
  "Definisce `scalpello-arpione-vai-1' … `scalpello-arpione-vai-QUANTI'."
  `(progn
     ,@(mapcar
        (lambda (i)
          `(defun ,(intern (format "scalpello-arpione-vai-%d" i)) ()
             ,(format "Visita il file al posto %d dell'arpione." i)
             (interactive)
             (scalpello-arpione-vai ,i)))
        (number-sequence 1 quanti))))

(scalpello-arpione--definisci-salti 9)

(defun scalpello-arpione-indicatore ()
  "Testo breve per la mode line: il posto del buffer nell'arpione."
  (when buffer-file-name
    (when-let* ((radice (ignore-errors (scalpello-arpione--radice)))
                (file (scalpello-arpione--file-corrente radice))
                ;; Il cuore risponde (N) o nil: (just n) o nothing.
                (posto (car (scalpello-arpione-cuore-posto file (scalpello-arpione-lista radice)))))
      (format "⚓%d" posto))))

;;;; Menu: la lista come testo

(defvar-local scalpello-arpione--menu-radice nil
  "Radice del progetto mostrato nel menu.")

(defvar-keymap scalpello-arpione-menu-mode-map
  "C-c C-c" #'scalpello-arpione-menu-conferma
  "C-c C-k" #'scalpello-arpione-menu-annulla
  "RET"     #'scalpello-arpione-menu-visita)

(define-derived-mode scalpello-arpione-menu-mode text-mode "Arpione"
  "Una riga per file: riordina o cancella, poi conferma.
\\{scalpello-arpione-menu-mode-map}"
  (setq-local header-line-format
              (substitute-command-keys
               " Arpione  \\[scalpello-arpione-menu-conferma] salva  \
\\[scalpello-arpione-menu-annulla] annulla  \\[scalpello-arpione-menu-visita] visita")))

;;;###autoload
(defun scalpello-arpione-menu ()
  "Mostra l'arpione del progetto in un buffer modificabile."
  (interactive)
  (let ((radice (scalpello-arpione--radice))
        (buffer (get-buffer-create "*arpione*")))
    (with-current-buffer buffer
      (scalpello-arpione-menu-mode)
      (setq scalpello-arpione--menu-radice radice)
      (erase-buffer)
      (dolist (file (scalpello-arpione-lista radice))
        (insert file "\n"))
      (goto-char (point-min))
      (set-buffer-modified-p nil))
    (pop-to-buffer buffer '((display-buffer-at-bottom)
                            (window-height . fit-window-to-buffer)))))

(defun scalpello-arpione--menu-righe ()
  "Righe non vuote del menu, senza spazi ai bordi e senza doppioni."
  (delete-dups
   (seq-remove #'string-empty-p
               (mapcar #'string-trim
                       (split-string (buffer-string) "\n")))))

(defun scalpello-arpione-menu-conferma ()
  "Salva la lista come appare nel menu e chiudi."
  (interactive)
  (scalpello-arpione--imposta scalpello-arpione--menu-radice
                              (scalpello-arpione--menu-righe))
  (set-buffer-modified-p nil)
  (quit-window t))

(defun scalpello-arpione-menu-annulla ()
  "Chiudi il menu senza salvare."
  (interactive)
  (quit-window t))

(defun scalpello-arpione-menu-visita ()
  "Salva il menu e visita il file della riga corrente."
  (interactive)
  (let ((file (string-trim (buffer-substring-no-properties
                            (line-beginning-position) (line-end-position))))
        (radice scalpello-arpione--menu-radice))
    (when (string-empty-p file)
      (user-error "Arpione: riga vuota"))
    (scalpello-arpione-menu-conferma)
    (find-file (expand-file-name file radice))))

(provide 'scalpello-arpione)
;;; scalpello-arpione.el ends here
