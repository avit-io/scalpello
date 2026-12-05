#lang bottega
(require bottega/lib/text "../sdk/datum.rkt" "../sdk/request.rkt" "plan.rkt")
; Asking Emacs, with types: every request of sdk/request.rkt as a plan whose value has the type
; of its answer. An application writes (text-in p), not (ask (read-file p)) and a reading of the
; datum: the reading is here, once.

(claim names-in (→ Place (Cmd (List String))))
(define (names-in p) (read-as texts-of "a list of names" (ask (list-files p))))

(claim text-in (→ Place (Cmd String)))
(define (text-in p) (read-as text-of "a text" (ask (read-file p))))

(claim written (→ Place String (Cmd Datum)))
(define (written p s) (ask (write-file p s)))

(claim moved (→ String (List String) (List String) (Cmd Datum)))
(define (moved root from to) (ask (move-file root from to)))

(claim edited (→ Place (Cmd Datum)))
(define (edited p) (ask (edit-file p)))

(claim a-fresh-name (Cmd String))
(define a-fresh-name (read-as text-of "a name" (ask fresh-name)))

(claim running (→ String (List String) (Cmd Ran)))
(define (running program arguments) (read-as ran-from "the end of a process" (ask (run-process program arguments))))

(claim letter-in (→ String (Cmd Parsed)))
(define (letter-in s) (read-as parsed-from "a letter" (ask (parse-letter s))))

(claim composed (→ String (List String) String String String (Cmd String)))
(define (composed from to subject answering body)
  (read-as text-of "a letter" (ask (compose-letter from to subject answering body))))

(claim posted (→ String (Cmd Datum)))
(define (posted s) (ask (send-letter s)))

(claim fetched (→ String (List Datum) (Cmd String)))
(define (fetched url query) (read-as text-of "a body" (ask (get-url url query))))

(claim number-of (→ Datum (Maybe Nat)))
(define (number-of d)
  (match d
    ((number n) (just n))
    (_ nothing)))

(claim now-seconds (Cmd Nat))
(define now-seconds (read-as number-of "a time" (ask clock)))

(claim json-in (→ String (Cmd Datum)))
(define (json-in s) (ask (parse-json s)))

; The group of REGEXP in S, if it matches.
(claim matched (→ String String (Cmd (Maybe String))))
(define (matched regexp s) (as text-of (ask (match-regexp regexp s))))

(claim sorted (→ (List String) (Cmd (List String))))
(define (sorted ss) (read-as texts-of "a list of texts" (ask (sort-texts ss))))
