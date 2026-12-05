#lang bottega
(require bottega/lib/text)
; I tasti, le sequenze, le mappe.
;
; Un tasto è una lettera con i suoi modificatori: C-x è x con Control, M-x è x con Meta. Una sequenza
; è una lista di tasti: C-x C-f sono due pressioni. Una mappa lega sequenze a comandi, e perché
; funzioni nessuna sua sequenza può essere il principio di un'altra: se C-z fosse un comando,
; C-z a non si potrebbe mai premere. La mappa porta con sé la prova che non succede.

(record Tasto
  (ctrl Bool)
  (meta Bool)
  (lettera String))

(claim semplice (→ String Tasto))
(define (semplice x) (tasto false false x))
(claim ctrl (→ String Tasto))
(define (ctrl x) (tasto true false x))
(claim meta (→ String Tasto))
(define (meta x) (tasto false true x))

; Come lo scrive Emacs: "C-x", "M-1", "C-M-x".
(claim descrivi (→ Tasto String))
(define (descrivi t)
  (concat (if (Tasto.ctrl t) "C-" "")
          (concat (if (Tasto.meta t) "M-" "") (Tasto.lettera t))))

(claim descrivi-sequenza (→ (List Tasto) String))
(define (descrivi-sequenza ts)
  (match ts
    (nil "")
    ((:: t nil) (descrivi t))
    ((:: t resto) (concat (descrivi t) (concat " " (descrivi-sequenza resto))))))

; --- uguali, prefissi, conflitti ---

(claim stesso-bool? (→ Bool Bool Bool))
(define (stesso-bool? a b)
  (match* (a b)
    ((true true) true)
    ((false false) true)
    ((_ _) false)))

(claim stesso-tasto? (→ Tasto Tasto Bool))
(define (stesso-tasto? a b)
  (and (stesso-bool? (Tasto.ctrl a) (Tasto.ctrl b))
       (and (stesso-bool? (Tasto.meta a) (Tasto.meta b))
            (same? (Tasto.lettera a) (Tasto.lettera b)))))

; a è il principio di b (anche tutto b)
(claim prefisso? (→ (List Tasto) (List Tasto) Bool))
(define (prefisso? a b)
  (match* (a b)
    ((nil _) true)
    (((:: _ _) nil) false)
    (((:: x xs) (:: y ys)) (and (stesso-tasto? x y) (prefisso? xs ys)))))

(claim in-conflitto? (→ (List Tasto) (List Tasto) Bool))
(define (in-conflitto? a b) (or (prefisso? a b) (prefisso? b a)))

(claim or-scambia (Π ((x Bool) (y Bool)) (≡ (or x y) (or y x))))
(define (or-scambia x y)
  (match* (x y)
    ((true true) refl)
    ((true false) refl)
    ((false true) refl)
    ((false false) refl)))

; Il conflitto non ha un verso: se a urta b, b urta a.
(claim conflitto-simmetrico (Π ((a (List Tasto)) (b (List Tasto)))
                               (≡ (in-conflitto? a b) (in-conflitto? b a))))
(define (conflitto-simmetrico a b) (or-scambia (prefisso? a b) (prefisso? b a)))

; --- legami e mappe ---

(record Legame
  (tasti (List Tasto))
  (comando String))             ; il comando, per nome: "project-find-file"

(claim urta-qualcuno? (→ (List Tasto) (List Legame) Bool))
(define (urta-qualcuno? ts ls)
  (match ls
    (nil false)
    ((:: l resto) (or (in-conflitto? ts (Legame.tasti l)) (urta-qualcuno? ts resto)))))

(claim senza-conflitti? (→ (List Legame) Bool))
(define (senza-conflitti? ls)
  (match ls
    (nil true)
    ((:: l resto) (and (not (urta-qualcuno? (Legame.tasti l) resto)) (senza-conflitti? resto)))))

(record Mappa
  (legami (List Legame))
  (coerente (So (senza-conflitti? legami))))

(claim lega (→ (List Tasto) String Legame))
(define (lega ts c) (legame ts c))

; --- la mappa di Scalpello (lisp/scalpello-tasti.el), con la sua prova ---

(claim cz (→ String (List Tasto)))           ; C-z seguito da un tasto
(define (cz x) (:: (ctrl "z") (:: (semplice x) nil)))
(claim czp (→ String (List Tasto)))          ; C-z p seguito da un tasto
(define (czp x) (:: (ctrl "z") (:: (semplice "p") (:: (semplice x) nil))))

(claim scalpello Mappa)
(define scalpello
  (mappa
   (list (lega (czp "f") "project-find-file")
         (lega (czp "s") "consult-ripgrep")
         (lega (czp "v") "dired-jump")
         (lega (czp "b") "consult-project-buffer")
         (lega (czp "c") "project-compile")
         (lega (cz "a") "scalpello-arpione-aggiungi")
         (lega (cz "e") "scalpello-arpione-menu")
         (lega (cz "f") "scalpello-tmux-sessionizer")
         (lega (cz "t") "scalpello-tmux-finestra")
         (lega (cz "s") "scalpello-tmux-invia")
         (lega (cz "r") "scalpello-banco-ricetta")
         (lega (cz "R") "recompile")
         (lega (cz "q") "scalpello-banco-quaderno")
         (lega (cz "o") "scalpello-ocra-alterna")
         (lega (cz "u") "vundo")
         (lega (cz "g") "magit-status")
         (lega (cz "b") "consult-buffer")
         (lega (:: (meta "1") nil) "scalpello-arpione-vai-1")
         (lega (:: (meta "2") nil) "scalpello-arpione-vai-2")
         (lega (:: (meta "3") nil) "scalpello-arpione-vai-3")
         (lega (:: (meta "4") nil) "scalpello-arpione-vai-4")
         (lega (:: (ctrl "x") (:: (ctrl "b") nil)) "ibuffer")
         (lega (:: (ctrl "x") (:: (semplice "b") nil)) "consult-buffer")
         (lega (:: (meta "y") nil) "consult-yank-pop"))
   auto))
; Se a questa lista si aggiungesse (lega (cz "p") "…"), auto non troverebbe più la prova: C-z p
; è il principio di C-z p f, e la mappa non si potrebbe scrivere.
