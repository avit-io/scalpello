#lang bottega
(require bottega/lib/text "../sdk/datum.rkt" "../sdk/request.rkt" "plan.rkt" "emacs.rkt")
; Maildir: letters as files, worked from what Emacs offers on files.
;
; Emacs reads and renames files; it has no word for a Maildir. This is that word. A folder has
; three directories: new (arrived, not yet looked at by any program), cur (looked at), tmp (being
; written). The name of a file in cur ends with «:2,» and its flags, in the order of the
; alphabet: S is seen, D draft, R replied, F flagged. The id of a letter is its name without that
; ending, so that it does not change when a flag does.
;
; Nothing here deletes, because nothing in sdk/request.rkt can: a letter only moves, within the
; root of the mail.

; A letter where it is kept: the folder (names from the root), new or cur, the name of its file.
(record Stored
  (folder (List String))
  (sub String)
  (name String))

(claim id-of (→ String String))
(define (id-of name)
  (match (split name ":2,")
    (nil name)
    ((:: id _) id)))

(claim flags-of (→ String String))
(define (flags-of name)
  (match (split name ":2,")
    ((:: _ (:: flags _)) flags)
    (_ "")))

(claim seen-stored? (→ Stored Bool))
(define (seen-stored? s)
  (if (same? (Stored.sub s) "cur") (contains? (flags-of (Stored.name s)) "S") false))

(claim stored-id (→ Stored String))
(define (stored-id s) (id-of (Stored.name s)))

(claim place-of (→ String Stored Place))
(define (place-of root s) (place root (++ (Stored.folder s) (list (Stored.sub s) (Stored.name s)))))

; §flags
; The flags of a name with one more, in the order Maildir wants.
(claim flag-order (List String))
(define flag-order (list "D" "F" "P" "R" "S" "T"))

(claim keep-flags (→ String String (List String) String))
(define (keep-flags flags new order)
  (match order
    (nil "")
    ((:: f rest) (concat (if (if (contains? flags f) true (same? f new)) f "")
                         (keep-flags flags new rest)))))

(claim flagged (→ String String String))
(define (flagged name new) (concat (id-of name) (concat ":2," (keep-flags (flags-of name) new flag-order))))
; §

(claim in-sub (→ (List String) String (List String) (List Stored)))
(define (in-sub folder sub names)
  (match names
    (nil nil)
    ((:: n rest) (:: (stored folder sub n) (in-sub folder sub rest)))))

; The letters of a folder: those in new, then those in cur.
(claim stored-in (→ String (List String) (Cmd (List Stored))))
(define (stored-in root folder)
  (bind (names-in (place root (++ folder (list "new"))))
        (λ (fresh) (as (λ (looked) (++ (in-sub folder "new" fresh) (in-sub folder "cur" looked)))
                       (names-in (place root (++ folder (list "cur"))))))))

(claim with-id (→ String (List Stored) (Maybe Stored)))
(define (with-id id ss)
  (match ss
    (nil nothing)
    ((:: s rest) (if (same? id (stored-id s)) (just s) (with-id id rest)))))

(claim concat-all (→ (List (List Stored)) (List Stored)))
(define (concat-all sss)
  (match sss
    (nil nil)
    ((:: ss rest) (++ ss (concat-all rest)))))

; Where the letter ID is, among FOLDERS, if anywhere.
(claim find-letter (→ String (List (List String)) String (Cmd (Maybe Stored))))
(define (find-letter root folders id)
  (as (λ (ss) (with-id id ss)) (bind (each (map (stored-in root) folders)) (λ (sss) (ret (concat-all sss))))))

; §move
; Moving a letter: into cur of the folder, with one more flag («» for none). The request it makes
; is one rename, inside the root.
(claim moving (→ String Stored (List String) String Request))
(define (moving root s folder flag)
  (move-file root (++ (Stored.folder s) (list (Stored.sub s) (Stored.name s)))
                  (++ folder (list "cur" (flagged (Stored.name s) flag)))))

(claim move-letter (→ String Stored (List String) String (Cmd Stored)))
(define (move-letter root s folder flag)
  (as (λ (_) (stored folder "cur" (flagged (Stored.name s) flag))) (ask (moving root s folder flag))))
; §

; A new letter in FOLDER, with FLAGS: a fresh name, written in cur.
(claim put-letter (→ String (List String) String String (Cmd Stored)))
(define (put-letter root folder flags text)
  (bind a-fresh-name
        (λ (n) (as (λ (_) (stored folder "cur" (concat n (concat ":2," flags))))
                   (written (place root (++ folder (list "cur" (concat n (concat ":2," flags))))) text)))))

; The letter at S, as Emacs reads it.
(claim read-letter (→ String Stored (Cmd Parsed)))
(define (read-letter root s) (bind (text-in (place-of root s)) letter-in))

; --- facts ---

(claim seen-is-added (≡ (flagged "17.a.host:2,R" "S") "17.a.host:2,RS"))
(define seen-is-added auto)

(claim from-new (≡ (flagged "17.a.host" "S") "17.a.host:2,S"))
(define from-new auto)

(claim seen-twice (≡ (flagged "17.a.host:2,DS" "S") "17.a.host:2,DS"))
(define seen-twice auto)
