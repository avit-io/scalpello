;;; scalpello-tmux.el --- Ponte verso tmux  -*- lexical-binding: t; -*-

;;; Commentary:
;; tmux resta il gestore di sessioni e finestre; Emacs non fa da
;; multiplexer.  Questo modulo gli parla in tre modi:
;;
;; - `scalpello-tmux-sessionizer'  apre il sessionizer in un popup
;;                                 (il C-f di Primeagen)
;; - `scalpello-tmux-finestra'     nuova finestra tmux nella radice del progetto
;; - `scalpello-tmux-invia'        manda regione o riga a un pannello
;;                                 (REPL, test, server)
;;
;; e `scalpello-tmux-appunti-mode' copia negli appunti di sistema via OSC 52
;; anche da `emacs -nw' dentro tmux.
;;
;; Convenzione: il daemon Emacs ha lo stesso nome della sessione tmux
;; (lo avvia così `scalpello-sessionizer'), quindi `daemonp' dice a quale
;; sessione appartiene questo Emacs.
;;
;; Libreria: caricarla non cambia nulla.  Gli argomenti per tmux sono
;; costruiti da funzioni pure, testate senza tmux.
;;
;; Per chi comincia — che cosa si impara leggendo questo file:
;;
;; - `call-process' lancia un programma esterno.  Con destinazione t
;;   l'output finisce nel buffer corrente (qui un buffer temporaneo, che
;;   poi leggiamo); con 0 Emacs non aspetta la fine.
;; - `scalpello-tmux-esegui-funzione' è una variabile che contiene una
;;   funzione: chi chiama tmux passa da lì, e i test ci mettono una
;;   funzione finta che registra le chiamate.  Le funzioni sono valori,
;;   come in Racket; `funcall' chiama quella contenuta in una variabile.
;; - `define-minor-mode' scrive in una volta sola la variabile del modo,
;;   la funzione per accenderlo e spegnerlo e la sua documentazione.  Il
;;   corpo gira a ogni cambio di stato.
;; - `interactive' trasforma una funzione in un comando, chiamabile con
;;   M-x o da un tasto; la sua lista dice come chiedere gli argomenti.

;;; Code:

(require 'project)
(require 'subr-x)

(defgroup scalpello-tmux nil
  "Integrazione con tmux."
  :group 'external
  :prefix "scalpello-tmux-")

(defcustom scalpello-tmux-programma "tmux"
  "Eseguibile di tmux."
  :type 'string)

(defcustom scalpello-tmux-sessionizer "scalpello-sessionizer"
  "Comando che sceglie un progetto e apre o raggiunge la sua sessione."
  :type 'string)

(defcustom scalpello-tmux-popup '("-w" "80%" "-h" "60%")
  "Opzioni di dimensione per `display-popup'."
  :type '(repeat string))

(defcustom scalpello-tmux-bersaglio ":shell"
  "Pannello predefinito per `scalpello-tmux-invia'.
Se comincia con \":\" è una finestra della sessione di questo Emacs:
\":shell\" è quella che il sessionizer apre accanto all'editor."
  :type 'string)

(defvar scalpello-tmux-esegui-funzione #'scalpello-tmux--esegui
  "Funzione (ARGOMENTI &optional ASINCRONO) che lancia tmux.
Si sostituisce nei test.")

;;;; Contesto

(defun scalpello-tmux-attivo-p ()
  "Non-nil se questo Emacs gira dentro tmux."
  (and (getenv "TMUX") t))

(defun scalpello-tmux-sessione ()
  "Nome della sessione tmux di questo Emacs, se si sa."
  (cond ((stringp (daemonp)) (daemonp))
        ((scalpello-tmux-attivo-p)
         (funcall scalpello-tmux-esegui-funzione
                  '("display-message" "-p" "#S")))))

(defun scalpello-tmux--radice ()
  "Radice del progetto corrente, o la cartella del buffer."
  (expand-file-name
   (if-let ((progetto (project-current nil)))
       (project-root progetto)
     default-directory)))

;;;; Argomenti (funzioni pure)

(defun scalpello-tmux--argomenti-sessionizer ()
  "Argomenti per aprire il sessionizer in un popup."
  `("display-popup" "-E" ,@scalpello-tmux-popup ,scalpello-tmux-sessionizer))

(defun scalpello-tmux--argomenti-finestra (cartella &optional comando)
  "Argomenti per una nuova finestra in CARTELLA che esegue COMANDO."
  `("new-window" "-c" ,cartella ,@(and comando (list comando))))

(defun scalpello-tmux--bersaglio-completo (bersaglio sessione)
  "BERSAGLIO con la SESSIONE davanti, se è relativo (\":N\")."
  (if (and sessione (string-prefix-p ":" bersaglio))
      (concat sessione bersaglio)
    bersaglio))

(defun scalpello-tmux--argomenti-invia (bersaglio testo)
  "Lista di invocazioni per scrivere TESTO in BERSAGLIO e premere Invio."
  (list `("send-keys" "-t" ,bersaglio "-l" ,testo)
        `("send-keys" "-t" ,bersaglio "Enter")))

(defun scalpello-tmux--osc52 (testo)
  "Sequenza OSC 52 che mette TESTO negli appunti del terminale."
  (format "\e]52;c;%s\a"
          (base64-encode-string (encode-coding-string testo 'utf-8) t)))

;;;; Esecuzione

(defun scalpello-tmux--esegui (argomenti &optional asincrono)
  "Esegue tmux con ARGOMENTI.
Se ASINCRONO, non aspetta (serve per i popup).  Altrimenti restituisce
l'output, o segnala un errore leggibile."
  (unless (executable-find scalpello-tmux-programma)
    (user-error "tmux non trovato"))
  (if asincrono
      (progn (apply #'call-process scalpello-tmux-programma nil 0 nil argomenti)
             nil)
    (with-temp-buffer
      (let ((codice (apply #'call-process scalpello-tmux-programma
                           nil t nil argomenti)))
        (unless (eq codice 0)
          (user-error "tmux: %s" (string-trim (buffer-string))))
        (string-trim (buffer-string))))))

(defun scalpello-tmux--richiedi ()
  "Errore leggibile se non siamo dentro tmux."
  (unless (scalpello-tmux-attivo-p)
    (user-error "Questo Emacs non gira dentro tmux")))

;;;; Comandi

;;;###autoload
(defun scalpello-tmux-sessionizer ()
  "Apre il sessionizer in un popup tmux."
  (interactive)
  (scalpello-tmux--richiedi)
  (funcall scalpello-tmux-esegui-funzione
           (scalpello-tmux--argomenti-sessionizer) t))

;;;###autoload
(defun scalpello-tmux-finestra (&optional comando)
  "Nuova finestra tmux nella radice del progetto.
Con argomento prefisso chiede un COMANDO da eseguirvi."
  (interactive (list (when current-prefix-arg
                       (read-shell-command "Comando nella nuova finestra: "))))
  (scalpello-tmux--richiedi)
  (funcall scalpello-tmux-esegui-funzione
           (scalpello-tmux--argomenti-finestra (scalpello-tmux--radice) comando)))

;;;###autoload
(defun scalpello-tmux-invia (bersaglio)
  "Manda la regione, o la riga corrente, al pannello BERSAGLIO.
Con argomento prefisso chiede il bersaglio."
  (interactive (list (if current-prefix-arg
                         (read-string "Pannello tmux: " scalpello-tmux-bersaglio)
                       scalpello-tmux-bersaglio)))
  (scalpello-tmux--richiedi)
  (let ((testo (string-trim-right
                (if (use-region-p)
                    (buffer-substring-no-properties (region-beginning) (region-end))
                  (buffer-substring-no-properties (line-beginning-position)
                                                  (line-end-position)))))
        (bersaglio (scalpello-tmux--bersaglio-completo
                    bersaglio (scalpello-tmux-sessione))))
    (dolist (argomenti (scalpello-tmux--argomenti-invia bersaglio testo))
      (funcall scalpello-tmux-esegui-funzione argomenti))
    (deactivate-mark)))

;;;; Appunti via OSC 52

(defvar scalpello-tmux--taglio-precedente nil
  "`interprogram-cut-function' prima di `scalpello-tmux-appunti-mode'.")

(defun scalpello-tmux-copia (testo)
  "Mette TESTO negli appunti: OSC 52 nei terminali, il solito nei frame grafici."
  (cond ((display-graphic-p)
         (when scalpello-tmux--taglio-precedente
           (funcall scalpello-tmux--taglio-precedente testo)))
        ((not noninteractive)
         (send-string-to-terminal (scalpello-tmux--osc52 testo)))))

;;;###autoload
(define-minor-mode scalpello-tmux-appunti-mode
  "Copia negli appunti di sistema via OSC 52 dai frame da terminale.
Richiede `set -g set-clipboard on' in tmux (vedi tmux/scalpello.conf)."
  :global t
  :group 'scalpello-tmux
  (if scalpello-tmux-appunti-mode
      (unless (eq interprogram-cut-function #'scalpello-tmux-copia)
        (setq scalpello-tmux--taglio-precedente interprogram-cut-function
              interprogram-cut-function #'scalpello-tmux-copia))
    (when (eq interprogram-cut-function #'scalpello-tmux-copia)
      (setq interprogram-cut-function scalpello-tmux--taglio-precedente))))

(provide 'scalpello-tmux)
;;; scalpello-tmux.el ends here
