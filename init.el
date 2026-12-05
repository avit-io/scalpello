;;; init.el --- Scalpello: punto d'ingresso  -*- lexical-binding: t; -*-

;;; Commentary:
;; L'init non contiene configurazione: elenca i moduli nell'ordine in cui
;; vanno caricati e accende i modi delle librerie di casa.
;;
;;   configurazione (cambiano Emacs quando si caricano)
;;     nucleo   impostazioni di base e gestione dei pacchetti
;;     aspetto  tema Ocra, mode line, numeri di riga
;;     ricerca  completamento e ricerca nel progetto
;;     codice   LSP, tree-sitter, git, linguaggi
;;     tasti    l'unico posto con tasti globali; va per ultimo
;;
;;   librerie di casa (definiscono e basta; hanno test in test/)
;;     ocra     i colori di Ocra come tema
;;     arpione  pochi file, salti immediati
;;     tmux     ponte verso tmux
;;     banco    ricette e quaderni per progetto
;;     emacs    il guscio dell'SDK: osserva il buffer, esegue ciò che il
;;              cuore decide (emacs/*.rkt, compilati in scalpello-emacs-*.el)
;;     comandi  i comandi scritti sull'SDK (cuore/comandi.rkt)
;;     app      il guscio delle applicazioni: un buffer, i tasti, le richieste
;;     jira     le issue: la prima applicazione (cuore/jira.rkt)
;;
;; Le regole tra i moduli sono in doc/architettura.scrbl.
;;
;; Per chi comincia: `require' carica un modulo se non è già caricato.
;; Emacs lo cerca nelle cartelle del `load-path', in un file con lo stesso
;; nome; il modulo, alla fine, dice `(provide 'nome)' per farsi trovare.
;; Per esplorare: C-h f (funzione), C-h v (variabile), C-h k (tasto).
;; Con il cursore dopo una parentesi chiusa, C-x C-e valuta
;; quell'espressione: prova qui sotto con (+ 1 2).

;;; Code:

(defconst scalpello-dir
  (file-name-directory (file-truename (or load-file-name buffer-file-name)))
  "Cartella della configurazione (il repo, o il suo posto nel Nix store).")

;; `add-to-list' aggiunge in testa a una lista, se non c'è già.
(add-to-list 'load-path (expand-file-name "lisp" scalpello-dir))

(require 'scalpello-nucleo)
(require 'scalpello-aspetto)
(require 'scalpello-ricerca)
(require 'scalpello-codice)
(require 'scalpello-arpione)
(require 'scalpello-tmux)
(require 'scalpello-banco)
(require 'scalpello-comandi)    ; i comandi scritti sull'SDK, in bottega
(require 'scalpello-jira)       ; un'applicazione scritta sull'SDK
(require 'scalpello-tasti)

;; Le librerie non fanno nulla quando vengono caricate: si accendono qui.
;; Un argomento 1 accende un modo, -1 lo spegne.
(scalpello-tmux-appunti-mode 1)

;;; init.el ends here
