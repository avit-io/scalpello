;;; early-init.el --- Prima del primo frame  -*- lexical-binding: t; -*-

;;; Commentary:
;; Emacs legge questo file prima di disegnare qualsiasi cosa, e prima di
;; init.el.  Qui va solo ciò che deve accadere così presto:
;;
;; - dare memoria abbondante durante l'avvio, perché sia veloce;
;; - togliere barre e menu prima che compaiano, invece di toglierli dopo;
;; - separare la configurazione (questo repo, che può essere in sola
;;   lettura nel Nix store) dallo stato (i file che Emacs scrive mentre lo
;;   usi: cronologia, backup, cache).
;;
;; Per chi comincia: la prima riga di ogni file dice `lexical-binding: t'.
;; Vuol dire che i nomi introdotti da `let' e dai parametri valgono solo
;; dentro il testo che li racchiude, come in Racket.  Senza quella riga
;; Emacs userebbe la regola vecchia, il legame dinamico.  Lo stesso
;; argomento torna in doc/leggere.scrbl.

;;; Code:

;; `setq' assegna un valore a una variabile: (setq nome valore nome valore ...).
;; Durante l'avvio il raccoglitore della memoria (gc) non deve interrompere:
;; lo rimette a regime `scalpello-nucleo' quando l'avvio è finito.
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

;; `defconst' dichiara un nome che non si intende cambiare.  La stringa
;; dopo il valore è la documentazione: C-h v scalpello-stato-dir la mostra.
(defconst scalpello-stato-dir
  (file-name-as-directory
   (expand-file-name "scalpello"
                     ;; `or' restituisce il primo valore non nil:
                     ;; la variabile d'ambiente se c'è, altrimenti il predefinito.
                     (or (getenv "XDG_STATE_HOME") "~/.local/state")))
  "Dove Scalpello scrive lo stato: cronologia, arpione, quaderni, cache.
La configurazione può essere in sola lettura; questa cartella no.")
(make-directory scalpello-stato-dir t)

;; Il codice compilato in nativo va nello stato, non accanto alla configurazione.
;; `fboundp' chiede se una funzione esiste: le versioni di Emacs senza
;; compilazione nativa non hanno né questa funzione né la funzionalità.
(when (and (fboundp 'startup-redirect-eln-cache)
           (featurep 'native-compile))
  (startup-redirect-eln-cache
   (expand-file-name "eln-cache/" scalpello-stato-dir)))

;; I pacchetti li prepara `scalpello-nucleo' (Nix oppure package.el).
(setq package-enable-at-startup nil)

;; Interfaccia essenziale fin dal primo frame.  `push' mette un elemento in
;; testa a una lista; l'apostrofo davanti a (menu-bar-lines . 0) dice
;; «questa è un dato, non una chiamata»: è `quote'.
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(setq inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name
      initial-scratch-message nil
      frame-inhibit-implied-resize t)

;;; early-init.el ends here
