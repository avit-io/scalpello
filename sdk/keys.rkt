#lang bottega
(require bottega/lib/text)
; Keys, sequences, keymaps.
;
; A key is a letter with its modifiers: C-x is x with Control, M-x is x with Meta. A sequence is
; a list of keys: C-x C-f is two presses. A keymap binds sequences to commands, and for it to
; work none of its sequences may be the beginning of another: if C-z p were a command, C-z p f
; could never be pressed.
;
; Whoever writes a keymap proves nothing: they write the list and put auto, and the kernel
; computes the clashes. If there are any, the error names them: «C-z p f clashes with C-z p».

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

; As Emacs writes it: "C-x", "M-1", "C-M-x".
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

; --- equal, prefixes, conflicts ---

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

; a is the beginning of b (all of b too)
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

; A conflict has no direction: if a clashes with b, b clashes with a.
(claim conflict-symmetric (Π ((a (List Key)) (b (List Key)))
                               (≡ (conflict? a b) (conflict? b a))))
(define (conflict-symmetric a b) (or-commutes (prefix? a b) (prefix? b a)))

; --- bindings and keymaps ---

(record Binding
  (keys (List Key))
  (command String))             ; the command, by name: "project-find-file"

; The clashes of a binding with those that follow it, said in words.
; The call to itself is a single one, outside the choice: in bottega if is a function and the
; kernel computes both its branches, so a recursion in both would double at every binding.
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

; A keymap: its bindings, and the proof that they do not clash. The proof is an equality with
; the empty list because, when it fails, the kernel shows the list it found in its place.
(record Keymap
  (bindings (List Binding))
  (coherent (≡ (clashes bindings) nil)))

(claim bind (→ (List Key) String Binding))
(define (bind ts c) (binding ts c))

; --- Scalpello's keymap (lisp/scalpello-keys.el), with its proof ---

(claim cz (→ String (List Key)))           ; C-z followed by a key
(define (cz x) (:: (ctrl "z") (:: (plain x) nil)))
(claim czp (→ String (List Key)))          ; C-z p followed by a key
(define (czp x) (:: (ctrl "z") (:: (plain "p") (:: (plain x) nil))))

(claim scalpello Keymap)
(define scalpello
  (keymap
   (list (bind (czp "f") "project-find-file")
         (bind (czp "s") "consult-ripgrep")
         (bind (czp "v") "dired-jump")
         (bind (czp "b") "consult-project-buffer")
         (bind (czp "c") "project-compile")
         (bind (cz "a") "scalpello-harpoon-add")
         (bind (cz "e") "scalpello-harpoon-menu")
         (bind (cz "f") "scalpello-tmux-sessionizer")
         (bind (cz "t") "scalpello-tmux-window")
         (bind (cz "s") "scalpello-tmux-send")
         (bind (cz "r") "scalpello-bench-recipe")
         (bind (cz "R") "recompile")
         (bind (cz "q") "scalpello-bench-notebook")
         (bind (cz "o") "scalpello-ocra-toggle")
         (bind (cz "u") "vundo")
         (bind (cz "g") "magit-status")
         (bind (cz "b") "consult-buffer")
         (bind (cz "(") "scalpello-wrap")            ; written on the SDK: core/commands.rkt
         (bind (cz ";") "scalpello-comment-line")
         (bind (cz "k") "scalpello-stacks")              ; the stacks on every cluster
         (bind (cz "w") "scalpello-limes")           ; the watch: core/limes.rkt
         (bind (cz "i") "scalpello-jira")               ; an application: core/jira.rkt
         (bind (cz "m") "scalpello-mail")               ; the mail: core/mail.rkt
         (bind (:: (meta "1") nil) "scalpello-harpoon-go-1")
         (bind (:: (meta "2") nil) "scalpello-harpoon-go-2")
         (bind (:: (meta "3") nil) "scalpello-harpoon-go-3")
         (bind (:: (meta "4") nil) "scalpello-harpoon-go-4")
         (bind (:: (ctrl "x") (:: (ctrl "b") nil)) "ibuffer")
         (bind (:: (ctrl "x") (:: (plain "b") nil)) "consult-buffer")
         (bind (:: (meta "y") nil) "consult-yank-pop"))
   auto))
; If (bind (cz "p") "...") were added to this list, auto would not find the proof and the kernel
; would say which sequences clash: the keymap could not be written.
