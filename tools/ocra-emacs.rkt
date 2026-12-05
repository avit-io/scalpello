#lang racket/base
;; I colori di Ocra per Emacs, come dati.
;;
;; Ocra (in bottega, ocra/main.rkt) è la fonte unica dei colori di avit-io. Questo programma ne
;; legge la tavolozza e la scrive come una lista Lisp che Emacs sa leggere con `read':
;;
;;   racket tools/ocra-emacs.rkt PERCORSO/DI/bottega/ocra/main.rkt > lisp/scalpello-ocra-colori.eld
;;   nix run .#ocra > lisp/scalpello-ocra-colori.eld        ; con la bottega fissata dal flake
;;
;; Il risultato sta nel repo, così Scalpello funziona anche senza Racket; `nix flake check'
;; controlla che non si sia allontanato da Ocra.
;; ponytail: quando Ocra avrà un'uscita `emacs' sua, questo file sparisce e il flake chiama quella.

(require racket/list racket/string)

(define (tavolozza percorso)
  (dynamic-require (string->path percorso) 'colors))

;; Ogni colore diventa (nome "#chiaro" "#scuro"); la descrizione resta in commento, in inglese
;; come in Ocra.
(define (in-elisp colori)
  (string-append
   ";; -*- mode: lisp-data; coding: utf-8 -*-\n"
   ";; Generato da tools/ocra-emacs.rkt a partire da bottega/ocra: non modificare a mano.\n"
   ";; (NOME CHIARO SCURO)\n"
   "(\n"
   (string-append*
    (for/list ([c colori])
      (format " (~a ~s ~s) ; ~a\n" (first c) (second c) (third c) (fourth c))))
   ")\n"))

(module+ main
  (define argomenti (current-command-line-arguments))
  (unless (= (vector-length argomenti) 1)
    (raise-user-error "uso: racket tools/ocra-emacs.rkt PERCORSO/ocra/main.rkt"))
  (display (in-elisp (tavolozza (vector-ref argomenti 0)))))
