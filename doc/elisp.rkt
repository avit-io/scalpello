#lang racket/base
;; Gli esempi di Emacs Lisp della documentazione, valutati mentre il sito si costruisce, come quelli
;; di Racket in garzoncello: ciò che si legge sotto una riga è ciò che Emacs ha risposto. Un
;; esempio che solleva un errore ferma il build.
;;
;;   @elisp|{(+ 1 2)
;;           (scalpello-stato "arpione.eld")}|
;;
;; Ogni blocco è una sessione di `emacs --batch -Q' con lisp/ nel load-path e le librerie di casa
;; caricate; le espressioni di un blocco si valutano in ordine, e le definizioni restano per quelle
;; che seguono nello stesso blocco.
;; ponytail: un processo Emacs per blocco; uno per tutto il sito se i blocchi diventano tanti.

(require racket/file
         racket/runtime-path
         racket/port
         racket/string
         racket/system
         scribble/manual)

(provide elisp)

(define-runtime-path cartella-lisp "../lisp")

;; Il programma che Emacs esegue: legge le espressioni una dopo l'altra dal testo, e per ognuna
;; stampa il sorgente e il valore, separati da caratteri che nel testo non compaiono.
(define valutatore #<<ELISP
(let* ((testo (with-temp-buffer (insert-file-contents (car command-line-args-left)) (buffer-string)))
       (pos 0))
  (setq command-line-args-left nil)
  (dolist (m '(scalpello-harpoon-core scalpello-arpione scalpello-tmux scalpello-ocra scalpello-banco scalpello-emacs scalpello-sdk-fake-buffer scalpello-comandi scalpello-jira)) (require m))
  (while (string-match "[^ \t\n]" testo pos)
    (let* ((letto (read-from-string testo pos))
           (sorgente (string-trim (substring testo pos (cdr letto))))
           (valore (eval (car letto) t)))
      (princ (concat sorgente "\x1f" (let ((print-escape-newlines t)) (prin1-to-string valore)) "\x1e"))
      (setq pos (cdr letto)))))
ELISP
  )

(define (valuta testo)
  (define file (make-temporary-file "scalpello-esempio-~a.el"))
  (call-with-output-file file #:exists 'truncate
    (λ (o) (write-string testo o)))
  (define errori (open-output-string))
  (define uscita
    (with-output-to-string
      (λ ()
        (parameterize ([current-error-port errori])
          (unless (system* (find-executable-path "emacs")
                           "--batch" "-Q" "-L" (path->string cartella-lisp)
                           "--eval" valutatore (path->string file))
            (error 'elisp "l'esempio non si valuta:\n~a\n~a" testo (get-output-string errori)))))))
  (delete-file file)
  (for/list ([coppia (string-split uscita "\x1e")]
             #:unless (string=? (string-trim coppia) ""))
    (string-split coppia "\x1f" #:trim? #f)))

;; Come al prompt: la riga scritta, poi la risposta.
(define (elisp . pezzi)
  (define righe
    (for/list ([r (valuta (apply string-append pezzi))])
      ;; le righe che seguono la prima si spostano quanto «› », così la forma resta allineata
      (string-append "› " (string-replace (car r) "\n" "\n  ") "\n  ⇒ " (cadr r))))
  (apply verbatim (add-between righe "\n")))

(define (add-between l sep)
  (if (or (null? l) (null? (cdr l)))
      l
      (list* (car l) sep (add-between (cdr l) sep))))
