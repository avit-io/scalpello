#lang bottega
(require bottega/lib/text)
; I tasti, le sequenze, le mappe.
;
; Un tasto è una lettera con i suoi modificatori: C-x è x con Control, M-x è x con Meta. Una sequenza
; è una lista di tasti: C-x C-f sono due pressioni. Una mappa lega sequenze a comandi, e perché
; funzioni nessuna sua sequenza può essere il principio di un'altra: se C-z p fosse un comando,
; C-z p f non si potrebbe mai premere.
;
; Chi scrive una mappa non dimostra niente: scrive la lista e mette auto, e il kernel calcola gli
; urti. Se ce ne sono, l'errore li nomina: «C-z p f urta C-z p».

(record Key
  (ctrl Bool)
  (meta Bool)
  (letter String))

(claim plain (→ String Key))
(define (plain x) (key false false x))
(claim ctrl (→ String Key))
(define (ctrl x) (key true false x))
(claim meta (→ String Key))
(define (meta x) (key false true x))

; Come lo scrive Emacs: "C-x", "M-1", "C-M-x".
(claim describe (→ Key String))
(define (describe t)
  (concat (if (Key.ctrl t) "C-" "")
          (concat (if (Key.meta t) "M-" "") (Key.letter t))))

(claim describe-sequence (→ (List Key) String))
(define (describe-sequence ts)
  (match ts
    (nil "")
    ((:: t nil) (describe t))
    ((:: t rest) (concat (describe t) (concat " " (describe-sequence rest))))))

; --- uguali, prefissi, conflitti ---

(claim same-bool? (→ Bool Bool Bool))
(define (same-bool? a b)
  (match* (a b)
    ((true true) true)
    ((false false) true)
    ((_ _) false)))

(claim same-key? (→ Key Key Bool))
(define (same-key? a b)
  (and (same-bool? (Key.ctrl a) (Key.ctrl b))
       (and (same-bool? (Key.meta a) (Key.meta b))
            (same? (Key.letter a) (Key.letter b)))))

; a è il principio di b (anche tutto b)
(claim prefix? (→ (List Key) (List Key) Bool))
(define (prefix? a b)
  (match* (a b)
    ((nil _) true)
    (((:: _ _) nil) false)
    (((:: x xs) (:: y ys)) (and (same-key? x y) (prefix? xs ys)))))

(claim conflict? (→ (List Key) (List Key) Bool))
(define (conflict? a b) (or (prefix? a b) (prefix? b a)))

(claim or-commutes (Π ((x Bool) (y Bool)) (≡ (or x y) (or y x))))
(define (or-commutes x y)
  (match* (x y)
    ((true true) refl)
    ((true false) refl)
    ((false true) refl)
    ((false false) refl)))

; Il conflitto non ha un verso: se a urta b, b urta a.
(claim conflict-symmetric (Π ((a (List Key)) (b (List Key)))
                               (≡ (conflict? a b) (conflict? b a))))
(define (conflict-symmetric a b) (or-commutes (prefix? a b) (prefix? b a)))

; --- legami e mappe ---

(record Binding
  (keys (List Key))
  (command String))             ; il comando, per nome: "project-find-file"

; Gli urti di un legame con quelli che lo seguono, detti a parole.
; La chiamata a sé stessa è una sola, fuori dalla scelta: in bottega if è una funzione e il kernel
; ne calcola tutti e due i rami, quindi una ricorsione in entrambi raddoppierebbe a ogni legame.
(claim if-clash (→ Bool String (List String) (List String)))
(define (if-clash c x xs)
  (match c
    (true (:: x xs))
    (false xs)))

(claim clashes-of (→ Binding (List Binding) (List String)))
(define (clashes-of l ls)
  (match ls
    (nil nil)
    ((:: m rest)
     (if-clash (conflict? (Binding.keys l) (Binding.keys m))
              (concat (describe-sequence (Binding.keys l))
                      (concat " clashes with " (describe-sequence (Binding.keys m))))
              (clashes-of l rest)))))

(claim clashes (→ (List Binding) (List String)))
(define (clashes ls)
  (match ls
    (nil nil)
    ((:: l rest) (++ (clashes-of l rest) (clashes rest)))))

; Una mappa: i suoi legami, e la prova che non si urtano. La prova è un'uguaglianza con la lista
; vuota perché, quando fallisce, il kernel mostra la lista che ha trovato al suo posto.
(record Keymap
  (bindings (List Binding))
  (coherent (≡ (clashes bindings) nil)))

(claim bind (→ (List Key) String Binding))
(define (bind ts c) (binding ts c))

; --- la mappa di Scalpello (lisp/scalpello-tasti.el), con la sua prova ---

(claim cz (→ String (List Key)))           ; C-z seguito da un tasto
(define (cz x) (:: (ctrl "z") (:: (plain x) nil)))
(claim czp (→ String (List Key)))          ; C-z p seguito da un tasto
(define (czp x) (:: (ctrl "z") (:: (plain "p") (:: (plain x) nil))))

(claim scalpello Keymap)
(define scalpello
  (keymap
   (list (bind (czp "f") "project-find-file")
         (bind (czp "s") "consult-ripgrep")
         (bind (czp "v") "dired-jump")
         (bind (czp "b") "consult-project-buffer")
         (bind (czp "c") "project-compile")
         (bind (cz "a") "scalpello-arpione-aggiungi")
         (bind (cz "e") "scalpello-arpione-menu")
         (bind (cz "f") "scalpello-tmux-sessionizer")
         (bind (cz "t") "scalpello-tmux-finestra")
         (bind (cz "s") "scalpello-tmux-invia")
         (bind (cz "r") "scalpello-banco-ricetta")
         (bind (cz "R") "recompile")
         (bind (cz "q") "scalpello-banco-quaderno")
         (bind (cz "o") "scalpello-ocra-alterna")
         (bind (cz "u") "vundo")
         (bind (cz "g") "magit-status")
         (bind (cz "b") "consult-buffer")
         (bind (cz "(") "scalpello-avvolgi")            ; scritti sull'SDK: cuore/comandi.rkt
         (bind (cz ";") "scalpello-commenta-riga")
         (bind (cz "i") "scalpello-jira")               ; un'applicazione: cuore/jira.rkt
         (bind (:: (meta "1") nil) "scalpello-arpione-vai-1")
         (bind (:: (meta "2") nil) "scalpello-arpione-vai-2")
         (bind (:: (meta "3") nil) "scalpello-arpione-vai-3")
         (bind (:: (meta "4") nil) "scalpello-arpione-vai-4")
         (bind (:: (ctrl "x") (:: (ctrl "b") nil)) "ibuffer")
         (bind (:: (ctrl "x") (:: (plain "b") nil)) "consult-buffer")
         (bind (:: (meta "y") nil) "consult-yank-pop"))
   auto))
; Se a questa lista si aggiungesse (lega (cz "p") "…"), auto non troverebbe la prova e il kernel
; direbbe quali sequenze si urtano: la mappa non si potrebbe scrivere.
