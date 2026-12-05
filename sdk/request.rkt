#lang bottega
(require bottega/lib/text "datum.rkt")
; What can be asked of Emacs, and what it answers.
;
; Each request is something Emacs already does: the minibuffer, a file, a process, a letter. The
; shell carries out each kind once, for every application (lisp/scalpello-asking.el), and its
; answer is read once, here, into a value with a type. What is not here cannot be asked: there is
; no request that deletes a file, nor one that hands a line to a shell, and a file is always a
; place inside a root the application was given when it started.
;
; The answer arrives as a Datum (sdk/datum.rkt), or as the error Emacs signalled instead (a
; process that exits badly, a file that is not there, C-g).

; A place: a root, named when the application starts (the shell knows its directory), and the
; names that lead down from it. The shell refuses a name that is empty, «.», «..» or has a «/»:
; checked while running, in one place, so that no place leads out of its root.
(record Place
  (root String)
  (steps (List String)))

(data Request
  ; the minibuffer
  (choose String (List String))        ; what is asked, and the choices
  (enter String)                       ; what is asked: any text
  (in-person String (List String))     ; as choose, but only a person may answer: never an agent
  ; files, inside a root
  (list-files Place)                   ; the names in a directory (none if it is not there)
  (read-file Place)                    ; its text
  (write-file Place String)            ; a new text for it; the directories are made
  (move-file String (List String) (List String))  ; within one root: from, to
  (edit-file Place)                    ; open it in a buffer, for a person to write
  (fresh-name)                         ; a name no file has had: time, a random number, the host
  ; processes
  (run-process String (List String))   ; a program and its arguments, no shell: its code and output
  ; letters, as Emacs reads and writes them (mail-utils, rfc2047, mm-decode, message)
  (parse-letter String)                ; the text of a letter: its headers and its plain text
  (compose-letter String (List String) String String String)  ; from, to, subject, answering, text
  (send-letter String)                 ; with send-mail-function
  ; the network, the clock, text
  (get-url String (List Datum))        ; a URL and its query, (key . value) texts: the body it answers
  (clock)                              ; the seconds since the epoch, now
  (parse-json String)                  ; a JSON text, as a datum (see below)
  (match-regexp String String)         ; a regexp with one group, a text: the group, or none
  (sort-texts (List String))           ; in the order Emacs sorts strings
  ; what an application's own shell offers, by name: still for those not yet on the requests above
  (call String (List Datum)))

(data Reply
  (gives Datum)                        ; the answer
  (refuses String))                    ; the error, as Emacs worded it

; JSON as a datum. Every compound value carries a tag, so that nothing is ambiguous and a datum
; can go back to JSON as it came:
;   a string      (text s)
;   a natural     (number n)
;   null          none
;   an array      (cell (text "[") items)               items: a list of values
;   an object     (cell (text "{") members)             members: a list of (cell (text key) value)
;   anything else (cell (text "#") (text written))      true, false, -3, 0.25, as JSON writes them

; --- what the answers are, read once ---

; A process that ended: its exit code, and what it wrote.
(record Ran
  (code Nat)
  (output String))

(claim ran-from (→ Datum (Maybe Ran)))
(define (ran-from d)
  (match d
    ((cell (number c) (cell (text o) none)) (just (ran c o)))
    (_ nothing)))

; A letter as Emacs reads it: who, to whom, what, when (as shown, and in seconds), its id, its
; plain text.
(record Parsed
  (from String)
  (to (List String))
  (subject String)
  (date String)
  (time Nat)
  (message-id String)
  (body String))

(claim texts-of (→ Datum (Maybe (List String))))
(define (texts-of d)
  (match d
    (none (just nil))
    ((cell (text s) rest) (match (texts-of rest)
                            (nothing nothing)
                            ((just ss) (just (:: s ss)))))
    (_ nothing)))

(claim parsed-with (→ String (Maybe (List String)) String String Nat String String (Maybe Parsed)))
(define (parsed-with from to subject date time id body)
  (match to
    (nothing nothing)
    ((just ts) (just (parsed from ts subject date time id body)))))

(claim parsed-from (→ Datum (Maybe Parsed)))
(define (parsed-from d)
  (match d
    ((cell (text from) (cell to (cell (text subject) (cell (text date) (cell (number time)
       (cell (text id) (cell (text body) none)))))))
     (parsed-with from (texts-of to) subject date time id body))
    (_ nothing)))

(claim text-of (→ Datum (Maybe String)))
(define (text-of d)
  (match d
    ((text s) (just s))
    (_ nothing)))

(claim done-of (→ Datum (Maybe Datum)))
(define (done-of d) (just d))
