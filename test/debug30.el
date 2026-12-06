;;; -*- lexical-binding: t -*-
(load (expand-file-name "test/scalpello-test.el"))
(let ((scalpello-jira-fake
       (list (list "AV-1" "The site does not build" "to do" "The flake.lock is missing."))))
  (scalpello-test--with-an-agent
    (call "initialize" nil)
    (princ (format "OPEN %S\n" (call "tools/call" '((name . "open") (arguments (app . "issues"))))))
    (princ (format "PRESS %S\n" (call "tools/call" '((name . "press") (arguments (buffer . "*issues*") (key . "s") (row . "AV-1"))))))
    (princ (format "ANSWER %S\n" (call "tools/call" '((name . "answer") (arguments (buffer . "*issues*") (answer . "in progress"))))))
    (princ (format "SAID %S FAKE %S\n" (buffer-local-value 'scalpello-app--said (get-buffer "*issues*")) scalpello-jira-fake))
    (princ (format "MODEL %S\n" (buffer-local-value 'scalpello-app--model (get-buffer "*issues*"))))))
