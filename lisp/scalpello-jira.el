;;; scalpello-jira.el --- Le issue, da Emacs  -*- lexical-binding: t; -*-

;;; Commentary:
;; L'applicazione è in cuore/jira.rkt, in bottega: gli stati e i
;; passaggi ammessi, il modello, come si aggiorna e come si mostra, con
;; le sue sessioni dimostrate.  Qui c'è solo ciò che tocca il mondo: i
;; due servizi che l'applicazione chiama, "jira/list" e "jira/move".
;;
;; Per ora risponde un Jira finto, che tiene le issue in una variabile:
;; serve a vedere l'applicazione in azione senza rete e senza segreti.
;; Un Jira vero prenderà il suo posto cambiando queste due funzioni (la
;; rete con `url', il token con `auth-source', che Emacs ha già); il
;; cuore non se ne accorgerà.
;;
;; Per chi comincia: un servizio è una funzione di due argomenti, la
;; lista degli argomenti e una funzione RISPONDI da chiamare con la
;; risposta.  Chiamare RISPONDI invece di restituire un valore permette
;; a un servizio vero di rispondere più tardi, quando la rete ha finito.
;;
;; Libreria: caricarla definisce e basta; il tasto è in scalpello-tasti.el.

;;; Code:

(require 'scalpello-app)
(require 'scalpello-jira-core)

(defvar scalpello-jira-finto
  (list (list "AV-1" "The site does not build" "to do" "The flake.lock is missing.")
        (list "AV-2" "The logo is crooked" "in progress" "The sphere sticks out of the block.")
        (list "AV-3" "Write the README" "done" "Done in December."))
  "Le issue del Jira finto: CHIAVE, TITOLO, STATO, DESCRIZIONE.")

(defun scalpello-jira--elenco (_argomenti rispondi)
  "Il servizio \"jira/elenco\": tutte le issue."
  (funcall rispondi (copy-tree scalpello-jira-finto)))

(defun scalpello-jira--sposta (argomenti rispondi)
  "Il servizio \"jira/sposta\": ARGOMENTI sono la chiave e lo stato nuovo."
  (pcase-let ((`(,chiave ,stato) argomenti))
    (setf (nth 2 (assoc chiave scalpello-jira-finto)) stato)
    (funcall rispondi (list chiave stato))))

;;;###autoload
(defun scalpello-jira ()
  "Apre l'elenco delle issue."
  (interactive)
  (scalpello-app-avvia "*issue*"
                       (scalpello-jira-core-jira)
                       `(("jira/list" . scalpello-jira--elenco)
                         ("jira/move" . scalpello-jira--sposta))))

(provide 'scalpello-jira)
;;; scalpello-jira.el ends here
