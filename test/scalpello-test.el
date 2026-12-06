;;; scalpello-test.el --- Tests of the house libraries  -*- lexical-binding: t; -*-

;;; Commentary:
;; They run with no external packages and without tmux:
;;   emacs --batch -L lisp -L roundtrip -l test/scalpello-test.el -f ert-run-tests-batch-and-exit

;;; Code:

(require 'ert)
(require 'cl-lib)
(require 'scalpello-harpoon)
(require 'scalpello-tmux)
(require 'scalpello-ocra)
(require 'scalpello-bench)
(require 'scalpello-sdk)
(require 'scalpello-sdk-fake-buffer)
(require 'scalpello-commands)
(require 'roundtrip)
(require 'scalpello-affresco-session)
(require 'scalpello-sdk-keys)
(require 'scalpello-mcp)
(require 'scalpello-banco)
(require 'scalpello-banco-core)
(require 'scalpello-disegno-core)
(require 'scalpello-tavole)
(require 'scalpello-jira-core)
(require 'scalpello-limes-core)

;;;; Harpoon

(defmacro scalpello-test--with-project (&rest body)
  "Run BODY with a fake project in a temporary directory.
Inside BODY, `root' is the directory and the files a.el b.el c.el exist."
  (declare (indent 0))
  `(let* ((root (file-name-as-directory (make-temp-file "scalpello-" t)))
          (scalpello-harpoon-file (expand-file-name "state/harpoon.eld" root))
          (scalpello-harpoon-root-function (lambda () root))
          (scalpello-harpoon--lists nil)
          (scalpello-harpoon--loaded nil))
     (dolist (f '("a.el" "b.el" "c.el"))
       (write-region "" nil (expand-file-name f root)))
     (unwind-protect
         (progn ,@body)
       (dolist (b (buffer-list))
         (when (and (buffer-file-name b)
                    (string-prefix-p root (buffer-file-name b)))
           (kill-buffer b)))
       (delete-directory root t))))

(defun scalpello-test--visit (root file)
  "Visit FILE under ROOT and return the buffer."
  (find-file-noselect (expand-file-name file root)))

(defun scalpello-test--add (root file)
  "Add FILE to the harpoon as the user would."
  (with-current-buffer (scalpello-test--visit root file)
    (scalpello-harpoon-add)))

(ert-deftest scalpello-harpoon-adds-in-order-without-duplicates ()
  (scalpello-test--with-project
    (scalpello-test--add root "a.el")
    (scalpello-test--add root "b.el")
    (scalpello-test--add root "a.el")
    (should (equal (scalpello-harpoon-list root) '("a.el" "b.el")))))

(ert-deftest scalpello-harpoon-jumps-to-the-slot ()
  (scalpello-test--with-project
    (scalpello-test--add root "a.el")
    (scalpello-test--add root "c.el")
    (with-current-buffer (scalpello-test--visit root "b.el")
      (scalpello-harpoon-go-2)
      (should (equal (file-name-nondirectory buffer-file-name) "c.el")))
    (with-current-buffer (scalpello-test--visit root "b.el")
      (should-error (scalpello-harpoon-go 3) :type 'user-error))))

(ert-deftest scalpello-harpoon-survives-a-restart ()
  (scalpello-test--with-project
    (scalpello-test--add root "b.el")
    (should (file-exists-p scalpello-harpoon-file))
    ;; As if Emacs started again: the state in memory is wiped.
    (setq scalpello-harpoon--lists nil
          scalpello-harpoon--loaded nil)
    (should (equal (scalpello-harpoon-list root) '("b.el")))))

(ert-deftest scalpello-harpoon-menu-reorders-and-deletes ()
  (scalpello-test--with-project
    (dolist (f '("a.el" "b.el" "c.el"))
      (scalpello-test--add root f))
    (with-current-buffer (scalpello-test--visit root "a.el")
      (scalpello-harpoon-menu))
    (with-current-buffer "*harpoon*"
      (should (equal (buffer-string) "a.el\nb.el\nc.el\n"))
      (erase-buffer)
      (insert "c.el\n\n  a.el  \nc.el\n")
      (scalpello-harpoon-menu-confirm))
    (should (equal (scalpello-harpoon-list root) '("c.el" "a.el")))))

(ert-deftest scalpello-harpoon-indicator-in-the-mode-line ()
  (scalpello-test--with-project
    (scalpello-test--add root "a.el")
    (scalpello-test--add root "b.el")
    (with-current-buffer (scalpello-test--visit root "b.el")
      (should (equal (scalpello-harpoon-indicator) "⚓2")))
    (with-current-buffer (scalpello-test--visit root "c.el")
      (should-not (scalpello-harpoon-indicator)))))

;;;; The core of the harpoon, compiled from bottega

(ert-deftest scalpello-harpoon-core ()
  "The compiled functions speak Emacs's lists and numbers."
  (should (equal (scalpello-harpoon-core-add "b.el" '("a.el")) '("a.el" "b.el")))
  (should (equal (scalpello-harpoon-core-add "a.el" '("a.el" "b.el")) '("a.el" "b.el")))
  (should (equal (scalpello-harpoon-core-add "a.el" nil) '("a.el")))
  (should (equal (scalpello-harpoon-core-slot "b.el" '("a.el" "b.el")) '(2)))
  (should-not (scalpello-harpoon-core-slot "c.el" '("a.el" "b.el"))))

;;;; tmux

(ert-deftest scalpello-tmux-arguments ()
  (let ((scalpello-tmux-popup '("-w" "80%"))
        (scalpello-tmux-sessionizer "s"))
    (should (equal (scalpello-tmux--sessionizer-arguments)
                   '("display-popup" "-E" "-w" "80%" "s"))))
  (should (equal (scalpello-tmux--window-arguments "/p/" "go test ./...")
                 '("new-window" "-c" "/p/" "go test ./...")))
  (should (equal (scalpello-tmux--window-arguments "/p/")
                 '("new-window" "-c" "/p/")))
  (should (equal (scalpello-tmux--full-target ":2" "scalpello")
                 "scalpello:2"))
  (should (equal (scalpello-tmux--full-target "%7" "scalpello") "%7"))
  (should (equal (scalpello-tmux--send-arguments "x:2" "make")
                 '(("send-keys" "-t" "x:2" "-l" "make")
                   ("send-keys" "-t" "x:2" "Enter")))))

(ert-deftest scalpello-tmux-sends-the-current-line ()
  (let ((calls nil)
        (process-environment (cons "TMUX=/tmp/fake,1,0" process-environment)))
    (let ((scalpello-tmux-run-function
           (lambda (arguments &optional _)
             (push arguments calls)
             (when (equal (car arguments) "display-message") "work"))))
      (with-temp-buffer
        (insert "first\n(+ 1 2)   \nlast")
        (goto-char (point-min))
        (forward-line 1)
        (scalpello-tmux-send ":2")))
    (should (member '("send-keys" "-t" "work:2" "-l" "(+ 1 2)") calls))
    (should (member '("send-keys" "-t" "work:2" "Enter") calls))))

(ert-deftest scalpello-tmux-osc52 ()
  (should (equal (scalpello-tmux--osc52 "ciao") "\e]52;c;Y2lhbw==\a"))
  (should (equal (scalpello-tmux--osc52 "è") "\e]52;c;w6g=\a")))

(ert-deftest scalpello-tmux-clipboard-mode-is-reversible ()
  (let ((interprogram-cut-function #'ignore)
        (scalpello-tmux--previous-cut nil))
    (scalpello-tmux-clipboard-mode 1)
    (scalpello-tmux-clipboard-mode 1)     ; twice: no recursion
    (should (eq interprogram-cut-function #'scalpello-tmux-copy))
    (should (eq scalpello-tmux--previous-cut #'ignore))
    (scalpello-tmux-clipboard-mode -1)
    (should (eq interprogram-cut-function #'ignore))))

;;;; Ocra

(ert-deftest scalpello-ocra-palette-is-complete ()
  "Every role the table of faces uses exists in Ocra."
  (let ((names (mapcar #'car (scalpello-ocra-read))))
    (dolist (row scalpello-ocra-faces)
      (dolist (role (list (nth 1 row) (nth 2 row)))
        (when role
          (should (memq role names)))))))

(ert-deftest scalpello-ocra-attributes ()
  (should (equal (scalpello-ocra--attributes '(x ink surface bold italic) 'light)
                 '(:foreground "#15130f" :background "#efe0b4"
                   :weight bold :slant italic)))
  (should (equal (scalpello-ocra--attributes '(x nil nil (wave cinabro)) 'dark)
                 '(:underline (:style wave :color "#ee8f78"))))
  (should-error (scalpello-ocra--attributes '(x nil nil sparkling) 'dark)))

(ert-deftest scalpello-ocra-themes-toggle ()
  (let ((custom-enabled-themes custom-enabled-themes))
    (scalpello-ocra-activate 'dark)
    (should (equal custom-enabled-themes '(ocra-scura)))
    (should (equal (face-background 'default) "#2a2418"))
    (scalpello-ocra-toggle)
    (should (equal custom-enabled-themes '(ocra)))
    (should (equal (face-foreground 'font-lock-string-face) "#38641f"))
    (disable-theme 'ocra)))

;;;; Bench

(defconst scalpello-test--workshops
  '((garzoncello :marker "libro/garzoncello.scrbl")
    (bottega     :marker "lisp/bottega-check.el")))

(ert-deftest scalpello-bench-recognizes-the-workshop ()
  (let ((root (file-name-as-directory (make-temp-file "bench-" t))))
    (unwind-protect
        (progn
          (should-not (scalpello-bench--recognize root scalpello-test--workshops))
          (make-directory (expand-file-name "lisp" root) t)
          (write-region "" nil (expand-file-name "lisp/bottega-check.el" root))
          (should (eq (car (scalpello-bench--recognize root scalpello-test--workshops))
                      'bottega)))
      (delete-directory root t))))

(ert-deftest scalpello-bench-command ()
  (should (equal (scalpello-bench--command '("t" "make test") nil "/p/")
                 "make test"))
  (should (equal (scalpello-bench--command '("c" "make check M=%f") "/p/book/a b.bot" "/p/")
                 "make check M=book/a\\ b.bot"))
  (should-error (scalpello-bench--command '("c" "make check M=%f") nil "/p/")
                :type 'user-error)
  (should (equal (scalpello-bench--command '("t" "make test") nil "/p/"
                                           "nix develop --command sh -c %s")
                 "nix develop --command sh -c make\\ test")))

(ert-deftest scalpello-bench-needs-nix ()
  (let ((root (file-name-as-directory (make-temp-file "bench-" t))))
    (unwind-protect
        (progn
          (should-not (scalpello-bench--needs-nix-p root nil))
          (write-region "" nil (expand-file-name "flake.nix" root))
          (should (scalpello-bench--needs-nix-p root '("HOME=/h")))
          (should-not (scalpello-bench--needs-nix-p root '("IN_NIX_SHELL=impure"))))
      (delete-directory root t))))

(ert-deftest scalpello-bench-the-workshops-of-avit-io ()
  "The default recipes are well formed."
  (dolist (entry scalpello-bench-workshops)
    (should (stringp (plist-get (cdr entry) :marker)))
    (should (stringp (plist-get (cdr entry) :lang)))
    (dolist (recipe (plist-get (cdr entry) :recipes))
      (should (stringp (nth 0 recipe)))
      (should (stringp (nth 1 recipe)))
      (should (memq (nth 2 recipe) '(nil compile tmux))))))

;;;; The SDK (sdk/) and the commands written on it (core/commands.bot)

(defun scalpello-test--on-the-real-one (marked command)
  "Run COMMAND in a real buffer set up from MARKED, like the fake buffer.
In MARKED one | is point; two | are mark and point.  Return the text
that remains, or \"refused: ...\" if the command refuses."
  (let ((pieces (split-string marked (regexp-quote "|"))))
    (with-temp-buffer
      (insert (apply #'concat pieces))
      (pcase (length pieces)
        (2 (goto-char (1+ (length (nth 0 pieces)))))
        (3 (set-mark (1+ (length (nth 0 pieces))))
           (goto-char (+ 1 (length (nth 0 pieces)) (length (nth 1 pieces)))))
        (_ (goto-char (point-min))))
      (condition-case err
          (progn (scalpello-sdk-run command) (buffer-string))
        (user-error (concat "refused: " (downcase (cadr err))))))))

(ert-deftest scalpello-sdk-fake-and-real-agree ()
  "What bottega proves on the fake buffer is what happens in Emacs.
For each case: `run-on', compiled from bottega, and the command run by
the shell on a real buffer must give the same text."
  (let ((cases
         `((,(scalpello-commands-core-wrap) "hello |world|" "hello (world)")
           (,(scalpello-commands-core-wrap) "|world| hello" "(world) hello")
           (,(scalpello-commands-core-wrap) "hello |world"
            "refused: no mark: there is no region")
           (,(scalpello-commands-core-head-with "title") "one\nt|wo" "title\none\ntwo")
           (,(scalpello-commands-core-comment-line) "(one)\n(t|wo)\n(three)" "(one)\n;; (two)\n(three)")
           (,(scalpello-commands-core-comment-line) "|" ";; ")
           (,(scalpello-commands-core-delete-region) "ab|cd|ef" "abef")
           (,(scalpello-commands-core-delete-backward) "abc|def" "abdef")
           (,(scalpello-commands-core-delete-backward) "|abc" "abc")
           ;; two insertions at the same place: in the order they are written
           (((insert-at (here) "1") (insert-at (here) "2")) "a|b" "a12b")
           ;; removing a span and writing at its start: the removal comes first
           (((delete-between (line-start) (line-end)) (insert-at (line-start) "x")) "one\nt|wo" "one\nx")
           ;; an insertion inside a span being deleted: refused, and the text does not change
           (((delete-between (line-start) (line-end)) (insert-at (here) "x")) "ab|cd"
            "refused: two edits touch the same span"))))
    (dolist (case cases)
      (pcase-let ((`(,command ,marked ,expected) case))
        (should (equal (list marked (scalpello-sdk-fake-buffer-run-on command marked))
                       (list marked expected)))
        (should (equal (list marked (scalpello-test--on-the-real-one marked command))
                       (list marked expected)))))))

(ert-deftest scalpello-sdk-point-stays-in-its-place ()
  (with-temp-buffer
    (insert "abc def")
    (goto-char 5)
    (scalpello-head-with "title")
    (should (equal (buffer-string) "title\nabc def"))
    (should (looking-at "def"))))

(ert-deftest scalpello-sdk-one-undo ()
  "The edits of a command are undone all together."
  (with-temp-buffer
    (buffer-enable-undo)
    (insert "hello world")
    (undo-boundary)
    (set-mark 7) (goto-char 12)
    (scalpello-wrap)
    (should (equal (buffer-string) "hello (world)"))
    ;; a single step of undo removes both
    (primitive-undo 1 buffer-undo-list)
    (should (equal (buffer-string) "hello world"))))

(ert-deftest scalpello-sdk-narrowed ()
  "In a narrowed buffer the SDK sees only the visible part."
  (with-temp-buffer
    (insert "one\ntwo\nthree")
    (narrow-to-region 5 8)
    (scalpello-head-with ">")
    (widen)
    (should (equal (buffer-string) "one\n>\ntwo\nthree"))))

(ert-deftest scalpello-sdk-large-buffer ()
  "Proofs are not recomputed at run time: a large buffer costs nothing."
  (with-temp-buffer
    (dotimes (_ 20000) (insert "some line of text or other\n"))
    (goto-char (point-max))
    (scalpello-head-with "title")
    (goto-char (point-min))
    (should (looking-at "title\n"))))

(ert-deftest scalpello-sdk-the-proved-keymap-is-the-real-one ()
  "The keymap bottega proves coherent is the keymap Emacs uses."
  (unless (fboundp 'which-key-mode)       ; no which-key here: the keys, yes
    (defalias 'which-key-mode #'ignore))
  (let ((use-package-always-ensure nil)
        (inhibit-message t))
    (require 'scalpello-keys))
  (let ((bindings (scalpello-sdk-keys-Keymap.bindings (scalpello-sdk-keys-scalpello))))
    (should (> (length bindings) 20))
    (dolist (b bindings)
      (let ((keys (scalpello-sdk-keys-describe-sequence
                   (scalpello-sdk-keys-Binding.keys b)))
            (command (intern (scalpello-sdk-keys-Binding.command b))))
        (should (equal (cons keys (keymap-lookup nil keys))
                       (cons keys command)))))))

;;;; The applications (affresco/app.bot) and the first one, the issues (core/jira.bot)

;; The applications that are tavole (tavole/) are opened as a person opens them: hung, with the
;; roots and settings of the test; what was remembered elsewhere is not looked at.

(defun scalpello-test--hang (name)
  "Hang the tavola NAME of tavole/, alone; return it."
  (let ((tavola (scalpello-tavole--load (expand-file-name name (expand-file-name "tavole" scalpello-tavole--scalpello)))))
    (setf (alist-get name scalpello-tavole nil nil #'equal) tavola)
    tavola))

(defmacro scalpello-test--in-tavola (name settings roots &rest body)
  "Run BODY in the buffer of the tavola NAME, with SETTINGS and ROOTS chosen."
  (declare (indent 3))
  `(let ((scalpello-tavole-settings (list (cons ,name ,settings)))
         (scalpello-tavole-roots (list (cons ,name ,roots)))
         (scalpello-tavole (copy-sequence scalpello-tavole)))
     (cl-letf (((symbol-function 'scalpello-tavole--remembered) #'ignore))
       (scalpello-test--hang ,name)
       (save-window-excursion
         (with-current-buffer (scalpello-tavola-open ,name)
           (unwind-protect (progn ,@body)
             (kill-buffer)))))))

(defconst scalpello-test--three-issues
  '(("AV-1" "The site does not build" "to do" "The flake.lock is missing.")
    ("AV-2" "The logo is crooked" "in progress" "The sphere sticks out of the block.")
    ("AV-3" "Write the README" "done" "Done in December."))
  "The issues of the tests, as issues.eld writes them: KEY, TITLE, STATUS, DESCRIPTION.")

(defvar scalpello-test--issues-dir nil "The root of the issues, in a test.")

(defun scalpello-test--status (key)
  "The status of the issue KEY, as its file says now."
  (nth 2 (assoc key (with-temp-buffer
                      (insert-file-contents (expand-file-name "issues.eld" scalpello-test--issues-dir))
                      (read (current-buffer))))))

(defmacro scalpello-test--with-issues (issues &rest body)
  "Run BODY with a root of the issues holding ISSUES, and the tavola hung on it."
  (declare (indent 1))
  `(let* ((scalpello-test--issues-dir (make-temp-file "issues" t))
          (scalpello-tavole-roots `(("issues" ("issues" . ,scalpello-test--issues-dir))))
          (scalpello-tavole (copy-sequence scalpello-tavole)))
     (with-temp-file (expand-file-name "issues.eld" scalpello-test--issues-dir)
       (prin1 ,issues (current-buffer)))
     (unwind-protect
         (cl-letf (((symbol-function 'scalpello-tavole--remembered) #'ignore))
           (scalpello-test--hang "issues")
           ,@body)
       (delete-directory scalpello-test--issues-dir t))))

(defmacro scalpello-test--with-the-issues (&rest body)
  "Run BODY in the buffer of the issues, on a newborn file of three."
  (declare (indent 0))
  `(let ((inhibit-message t))
     (scalpello-test--with-issues scalpello-test--three-issues
       (save-window-excursion
         (with-current-buffer (scalpello-tavola-open "issues")
           (unwind-protect (progn ,@body)
             (kill-buffer)))))))

(defun scalpello-test--shown ()
  "What Emacs does before it shows the current buffer: run `pre-redisplay-functions'.
In batch there is no redisplay; this is the moment a person would see the page."
  (run-hook-with-args 'pre-redisplay-functions (selected-window)))

(defun scalpello-test--account ()
  "What is seen, as `session' tells it in bottega: the screen, then what was said."
  (scalpello-test--shown)
  (concat (buffer-substring-no-properties (point-min) (point-max))
          (mapconcat (lambda (s) (concat "\n» " s)) (reverse scalpello-app--said) "")))

(ert-deftest scalpello-app-fake-and-real-agree ()
  "The session bottega proves in the fake world is the one that happens in Emacs.
Each case: the keys to press (with the row, and the answer if a question
follows), and the matching messages for `session' in the fake world."
  (let ((cases
         '((() ())
           ((("RET" "AV-2")) ((open "AV-2")))
           ((("s" "AV-1" "in progress")) ((move "AV-1")))
           ((("s" "AV-3")) ((move "AV-3")))
           ((("RET" "AV-2") ("RET" "AV-2") ("s" "AV-2" "to do") ("s" "AV-2" "in progress"))
            ((open "AV-2") (open "AV-2") (move "AV-2") (move "AV-2"))))))
    (dolist (case cases)
      (pcase-let ((`(,keys ,messages) case))
        (scalpello-test--with-the-issues
          (dolist (key keys)
            (scalpello-app-press (nth 0 key) (nth 1 key))
            (when (nth 2 key)
              (scalpello-app-answer (nth 2 key))))
          (should (equal (scalpello-test--account)
                         (scalpello-affresco-session-session
                          (scalpello-jira-core-jira) #'scalpello-jira-core-fake-jira messages))))))))

(ert-deftest scalpello-app-the-pending-question ()
  "Driven from outside, a question waits: it is seen, and only one of its choices is accepted."
  (scalpello-test--with-the-issues
    (let ((seen (scalpello-app-press "s" "AV-1")))
      (should (equal (plist-get seen :question) '("Move AV-1 to" ("in progress")))))
    ;; while it waits no other key is pressed, as with the minibuffer open
    (should-error (scalpello-app-press "RET" "AV-2") :type 'user-error)
    ;; "done" from "to do" is not offered: the answer does not pass
    (should-error (scalpello-app-answer "done") :type 'user-error)
    (let ((seen (scalpello-app-answer "in progress")))
      (should-not (plist-get seen :question))
      (should (equal (plist-get seen :said) "AV-1: now «in progress»")))
    (should-error (scalpello-app-answer "in progress") :type 'user-error)))

(ert-deftest scalpello-app-look-and-press ()
  "Whoever can only look and press sees the screen as data, and the keys of every row."
  (scalpello-test--with-the-issues
    (let ((seen (scalpello-app-look)))
      (should (equal (plist-get seen :title) "My issues"))
      (should (equal (mapcar #'car (plist-get seen :rows)) '("AV-1" "AV-2" "AV-3")))
      (should (equal (nth 2 (car (plist-get seen :rows))) '(("RET" . "open") ("s" . "move"))))
      ;; g is not the application's: it is Emacs's revert-buffer, as in every such buffer
      (should-not (plist-get seen :anywhere))
      (should (eq (key-binding (kbd "g")) #'revert-buffer)))
    ;; Emacs's keys remain Emacs's: C-n goes down one row
    (should (equal (plist-get (scalpello-app-press "C-n" "AV-1") :point) "AV-2"))
    ;; a row that is not there, and a key that does not hold there
    (should-error (scalpello-app-press "RET" "AV-9") :type 'user-error)
    (let ((seen (scalpello-app-press "RET" "AV-2")))
      (should (member "AV-2/description" (mapcar #'car (plist-get seen :rows)))))
    (should-error (scalpello-app-press "s" "AV-2/description") :type 'user-error)))

(ert-deftest scalpello-app-point-stays-on-its-row ()
  "After the screen has been redrawn point is still on the same issue."
  (scalpello-test--with-the-issues
    (scalpello-app-press "RET" "AV-1")           ; AV-1 opens: one more row appears below
    (scalpello-app--go-to-row "AV-3")
    (scalpello-app-press "RET" "AV-1")           ; it closes again: the rows below move up
    (should (equal (plist-get (scalpello-app-look) :point) "AV-1"))
    (scalpello-app--go-to-row "AV-3")
    (scalpello-app-press "g")                    ; reverted: the whole page is rewritten
    (should (looking-at "AV-3"))))

(ert-deftest scalpello-app-the-question-is-emacs-s ()
  "With no prepared answers, the asking is done by Emacs's minibuffer, with only the allowed choices."
  (scalpello-test--with-the-issues
    (let (asked)
      (cl-letf (((symbol-function 'completing-read)
                 (lambda (question choices &rest _)
                   (setq asked (list question choices))
                   "in review")))
        (scalpello-test--shown)
        (scalpello-app--go-to-row "AV-2")
        ;; as from the keyboard: the key is looked up where point is, by Emacs
        (call-interactively (key-binding (kbd "s"))))
      (should (equal asked '("Move AV-2 to: " ("to do" "in review"))))
      (should (equal (scalpello-test--status "AV-2") "in review")))))

(ert-deftest scalpello-app-c-g-refuses-the-plan ()
  "C-g in the minibuffer stops the plan: nothing is moved, and the application says why."
  (scalpello-test--with-the-issues
    (cl-letf (((symbol-function 'completing-read) (lambda (&rest _) (signal 'quit nil))))
      (scalpello-test--shown)
      (scalpello-app--go-to-row "AV-2")
      (call-interactively (key-binding (kbd "s"))))
    (should (equal (scalpello-test--status "AV-2") "in progress"))
    (should (equal (plist-get (scalpello-app-look) :said) "nothing was chosen"))))

(ert-deftest scalpello-app-a-request-that-is-refused ()
  "A request Emacs refuses ends the plan by the way it was recovered: here, saying why."
  (scalpello-test--with-the-issues
    (cl-letf (((symbol-function 'write-region) (lambda (&rest _) (error "The disk is full"))))
      (scalpello-app-press "s" "AV-1")
      (scalpello-app-answer "in progress"))
    (should (equal (scalpello-test--status "AV-1") "to do"))
    (should (equal (plist-get (scalpello-app-look) :said) "The disk is full"))))

;;;; Stacks on clusters: the tavola stacks (core/stacks.bot, stacks-git.bot, stacks-view.bot)

(defmacro scalpello-test--with-the-stacks (&rest body)
  "Run BODY on the page of the tavola stacks, on two pretend clusters already synced.
Inside BODY, `eu' and `us' are the clusters, and `fake-cluster-gets' counts how
often a cluster was read."
  (declare (indent 0))
  `(let* ((inhibit-message t)
          (scalpello-asking-run-function #'fake-cluster-run)
          (scalpello-asking-json-function #'fake-cluster-json)
          (roundtrip-kubectl-function #'fake-cluster-kubectl)
          (roundtrip--repo (progn (require 'fake-cluster) (fake-cluster-reset) (roundtrip--make-repo)))
          (eu (nth 0 roundtrip-clusters))
          (us (nth 1 roundtrip-clusters)))
     (ignore eu us)
     (mapc #'roundtrip-sync roundtrip-clusters)
     (let ((page (roundtrip--open-page)))
       (save-window-excursion
         (with-current-buffer page
           (unwind-protect (progn ,@body)
             (when (buffer-live-p page) (kill-buffer page))))))))

(defun scalpello-test--file-text (file)
  (with-temp-buffer (insert-file-contents file) (buffer-string)))

(ert-deftest scalpello-stacks-the-loop-closes ()
  "Declare in git, sync, observe, change, refuse: every step of roundtrip/roundtrip.el."
  (let ((inhibit-message t))
    (should (zerop (roundtrip-run-fake)))))

(defun scalpello-test--one-replica-less (value)
  "VALUE, JSON as parse-json gives it, with one replica less wherever replicas are."
  (cond ((and (consp value) (equal (car value) "replicas") (natnump (cdr value)))
         (cons "replicas" (1- (cdr value))))
        ((consp value) (cons (scalpello-test--one-replica-less (car value))
                             (scalpello-test--one-replica-less (cdr value))))
        (t value)))

(ert-deftest scalpello-stacks-an-adapter-is-not-believed ()
  "What was written is read back: a writing that is not what was wanted is caught, and undone."
  (scalpello-test--with-the-stacks
    (let* ((file (roundtrip--file roundtrip--repo eu "api"))
           (before (scalpello-test--file-text file))
           (honest (symbol-function 'scalpello-asking--json-text)))
      ;; a JSON writer that always writes one replica less than it was asked
      (cl-letf (((symbol-function 'scalpello-asking--json-text)
                 (lambda (value) (funcall honest (scalpello-test--one-replica-less value)))))
        (should (equal (roundtrip--change eu "api" "replicas" "4")
                       "what was written does not read back as what was wanted")))
      ;; nothing was committed, and the file is as it was
      (should (= (roundtrip--commits) 1))
      (should (equal (scalpello-test--file-text file) before)))))

(ert-deftest scalpello-stacks-a-failed-commit-is-undone ()
  "Whatever fails once the writing has begun, the writing is undone: here git refuses to commit."
  (scalpello-test--with-the-stacks
    (let* ((file (roundtrip--file roundtrip--repo eu "api"))
           (before (scalpello-test--file-text file))
           (scalpello-asking-run-function
            (lambda (program arguments directory give refuse)
              (if (and (equal program "git") (equal (car arguments) "commit"))
                  (funcall give (list 128 "fatal: the index is locked\n"))
                (fake-cluster-run program arguments directory give refuse)))))
      (should (equal (roundtrip--change eu "api" "replicas" "4")
                     (format "git commit -q -m %s/api: 4 replicas of %s: fatal: the index is locked"
                             eu roundtrip-image)))
      (should (= (roundtrip--commits) 1))
      (should (equal (scalpello-test--file-text file) before)))))

(ert-deftest scalpello-asking-json-both-ways ()
  "A JSON text read and written back has the same members, in the same order, one a line."
  (let* ((text "{\"b\":1,\"a\":[\"x\",{\"c\":null,\"d\":false,\"e\":true,\"f\":-3,\"g\":0.25}],\"é\":\"ü\"}")
         (datum (scalpello-asking--json (json-parse-string text :object-type 'hash-table :array-type 'array
                                                             :null-object nil :false-object :false)))
         (written (scalpello-asking--json-text datum)))
    (should (equal (scalpello-asking--json (json-parse-string written :object-type 'hash-table :array-type 'array
                                                             :null-object nil :false-object :false))
                   datum))
    (should (string-prefix-p "{\n  \"b\": 1,\n  \"a\": [" written))
    (should (string-suffix-p "}\n" written))
    (should (string-search "\"é\": \"ü\"" written))))

;;;; The page of the stacks (core/stacks-view.bot)

(ert-deftest scalpello-stacks-the-page-says-why-it-cannot-read ()
  "A repository that cannot be read is not shown as if it were fine."
  (let ((inhibit-message t)
        (roundtrip--repo "/nowhere/at/all"))
    (save-window-excursion
      (with-current-buffer (roundtrip--open-page)
        (unwind-protect
            (should (string-prefix-p "The stacks cannot be read: "
                                     (plist-get (scalpello-app-look) :title)))
          (kill-buffer))))))

;;;; The control loop: nothing is waited for, and what changes is told

(defun scalpello-test--row (id)
  "The text of the row ID of the application in the current buffer."
  (nth 1 (assoc id (plist-get (scalpello-app-look) :rows))))

(ert-deftest scalpello-app-nothing-is-waited-for ()
  "A request is answered later: until then the page shows that it is waiting."
  (require 'fake-cluster)
  (fake-cluster-reset)
  (let* ((inhibit-message t)
         (scalpello-asking-json-function #'fake-cluster-json)
         (roundtrip--repo (roundtrip--make-repo))
         answers
         (scalpello-asking-run-function
          (lambda (program arguments directory give refuse)
            (if (equal program "kubectl")
                (push give answers)
              (fake-cluster-run program arguments directory give refuse)))))
    (roundtrip--hang)
    (save-window-excursion
      (with-current-buffer (let ((scalpello-tavole-roots `(("stacks" ("repository" . ,roundtrip--repo)))))
                             (scalpello-tavola-open "stacks"))
        (unwind-protect
            (progn
              ;; both clusters were asked, at once, and Emacs is free
              (should (= (length answers) 2))
              (should (equal (plist-get (scalpello-app-look) :title) "Stacks: reading..."))
              (should (equal (scalpello-test--faces-of "Stacks: reading...") '(shadow bold)))
              ;; one answers: the page still waits for the other
              (funcall (pop answers) '(0 "{\"items\":[]}"))
              (should (equal (plist-get (scalpello-app-look) :title) "Stacks: reading..."))
              (funcall (pop answers) '(0 "{\"items\":[]}"))
              (should (scalpello-test--row "shop/api"))
              ;; g asks again, and a cluster that cannot be read leaves the page as old
              (scalpello-app-press "g")
              (funcall (pop answers) '(1 "connection refused\n"))
              (funcall (pop answers) '(0 "{\"items\":[]}"))
              (should (string-match-p "(stale: .*connection refused)\\'"
                                      (plist-get (scalpello-app-look) :title)))
              (should (scalpello-test--row "shop/api")))
          (kill-buffer))))))

(ert-deftest scalpello-stacks-the-page-hears-what-is-declared ()
  "What git declares is files: when one changes, Emacs says so, and the page reads again."
  (skip-unless (and (require 'filenotify nil t) file-notify--library))
  (scalpello-test--with-the-stacks
    (should (= fake-cluster-gets 2))
    (should (string-match-p "\\`api +aligned +aligned\\'" (scalpello-test--row "shop/api")))
    ;; a manifest is written by someone else, as an editor or a pull would
    (let ((file (roundtrip--file roundtrip--repo eu "api")))
      (with-temp-file file
        (insert (replace-regexp-in-string "\"replicas\": 2" "\"replicas\": 3"
                                          (scalpello-test--file-text file)))))
    (should (roundtrip--listen-until
             (lambda () (string-match-p "\\`api +unsynced +aligned\\'" (scalpello-test--row "shop/api")))))
    (should (> fake-cluster-gets 2))))

(ert-deftest scalpello-stacks-change-from-the-page ()
  "c on a component, from the cage: where, what, how many, yes; then git has the commit."
  (scalpello-test--with-the-stacks
    (let ((seen (scalpello-app-press "c" "shop/api")))
      (should (equal (car (plist-get seen :question)) "Change api on")))
    (scalpello-app-answer eu)
    (scalpello-app-answer "replicas")
    (should (equal (plist-get (scalpello-app-look) :question)
                   (list (format "Replicas of api on %s, now 2 replicas of %s" eu roundtrip-image)
                         '("1" "2" "3" "4" "5" "6" "7" "8" "9"))))
    (scalpello-app-answer "4")
    (should (equal (car (plist-get (scalpello-app-look) :question))
                   (format "Declare %s/api: 4 replicas of %s?" eu roundtrip-image)))
    (scalpello-app-answer "yes")
    ;; git runs as a process: the word comes when it has committed
    (should (roundtrip--listen-until (lambda () (plist-get (scalpello-app-look) :said))))
    (should (equal (plist-get (scalpello-app-look) :said)
                   (format "declared in git: %s/api: 4 replicas of %s" eu roundtrip-image)))
    (should (equal (roundtrip--git roundtrip--repo "log" "-1" "--format=%s")
                   (format "%s/api: 4 replicas of %s" eu roundtrip-image)))
    ;; a pause wants words: any text is an answer, and the rules still judge it
    (scalpello-app-press "c" "shop/api")
    (scalpello-app-answer eu)
    (scalpello-app-answer "pause")
    (should (eq (cadr (plist-get (scalpello-app-look) :question)) 'any))
    (scalpello-app-answer "")
    (should (string-prefix-p "forbidden: "
                             (plist-get (scalpello-app-answer "yes") :said)))))

(ert-deftest scalpello-stacks-the-page-follows-the-clusters ()
  "Once read, the page listens: a cluster tells a change, and one row changes.
Nothing is read again unless the buffer is reverted."
  (scalpello-test--with-the-stacks
    (should (= fake-cluster-gets 2))
    (should (= (length fake-cluster--listeners) 2))
    (should (string-match-p "aligned +aligned" (scalpello-test--row "shop/api")))
    ;; eu tells that api has lost a replica: it is coming back
    (let ((api (json-parse-string (json-serialize (gethash "api" (fake-cluster--deployments eu)))
                                  :object-type 'hash-table :array-type 'array)))
      (puthash "readyReplicas" 1 (gethash "status" api))
      (fake-cluster--tell eu api))
    (should (string-match-p "converging +aligned" (scalpello-test--row "shop/api")))
    (should (= fake-cluster-gets 2))
    ;; eu falls silent: what is shown is old, and no cluster is listened to any more
    (fake-cluster-hang-up eu)
    (should (string-match-p (format "(stale: the watch on %s ended)\\'" eu)
                            (plist-get (scalpello-app-look) :title)))
    (should-not fake-cluster--listeners)
    (should (= fake-cluster-gets 2))
    ;; listening again is for whoever looks: g, which is Emacs's revert-buffer
    (scalpello-app-press "g")
    (should (= fake-cluster-gets 4))
    (should (= (length fake-cluster--listeners) 2))
    (should-not (string-match-p "stale" (plist-get (scalpello-app-look) :title)))
    ;; a buffer that is killed listens to nothing
    (kill-buffer)
    (should-not fake-cluster--listeners)))

;;;; The watch (core/limes.bot): Prometheus, played by a function at the URL request

(defun scalpello-test--vector (label &rest samples)
  "The JSON Prometheus answers for SAMPLES, pairs (NAME . VALUE-AS-WRITTEN), under LABEL."
  (format "{\"status\":\"success\",\"data\":{\"resultType\":\"vector\",\"result\":[%s]}}"
          (mapconcat (lambda (s)
                       (format "{\"metric\":{\"%s\":\"%s\"},\"value\":[1796472000.5,\"%s\"]}"
                               label (car s) (cdr s)))
                     samples ",")))

(defun scalpello-test--bad-night (query &optional _time)
  "A Prometheus on a bad night: the same night as `bad-night' in core/limes.bot."
  (cond ((string-search "queue_messages_total" query)
          (scalpello-test--vector "queue" '("queue" . "0.6666")))
         ((string-search "duration_seconds_bucket" query)
          (scalpello-test--vector "service" '("api" . "0.12") '("checkout" . "0.84")
                                  '("reports" . "NaN") '("search" . "0.45")))
         ((string-search "code=~" query)
          (scalpello-test--vector "service" '("api" . "0.012") '("checkout" . "0.108")
                                  '("search" . "0.01")))
         (t
          (scalpello-test--vector "service" '("api" . "12") '("checkout" . "1.5")
                                  '("reports" . "0") '("search" . "5")))))

(defun scalpello-test--prometheus (answer)
  "A Prometheus that answers at once the JSON ANSWER, a function of the query, returns.
If ANSWER signals an error, that is the reason no answer comes."
  (lambda (_url query give refuse)
    (condition-case err
        (funcall give (funcall answer (cdr (assoc "query" query)) (cdr (assoc "time" query))))
      (error (funcall refuse (error-message-string err))))))

(defconst scalpello-test--queue
  '(:name "queue" :label "queue" :rate "sum by (queue) (rate(queue_messages_total[%w]))")
  "A second probe, for the queues.")

(defun scalpello-test--read-all (&optional window probes)
  "What the edge gives, read as the watch reads it, from a Prometheus that answers at once.
PROBES are plists, as the setting writes them; the tavola's own if nil."
  (scalpello-test--hang "limes")
  (let ((edge (scalpello-limes-core-edge-of
               "http://localhost:9090" (or window "5m")
               (scalpello-tavola--limes-probes-of
                (if probes (scalpello-plan-datum probes) (scalpello-tavola--limes-traefik)))))
        readings)
    (scalpello-plan-follow (scalpello-limes-core-edge-data edge)
                           (lambda (r g f) (scalpello-plan-call nil r g f))
                           (lambda (d) (setq readings (scalpello-plan-lisp d)))
                           (lambda (why) (setq readings why)))
    readings))

(defmacro scalpello-test--with-the-watch (query-function &rest body)
  "Run BODY in the watch's buffer, with QUERY-FUNCTION playing Prometheus.
The probes are the tavola's, and the queues'; PLEDGES, if bound, are the pledges."
  (declare (indent 1))
  `(let ((scalpello-asking-fetch-function (scalpello-test--prometheus ,query-function))
         (inhibit-message t))
     (scalpello-test--hang "limes")
     (scalpello-test--in-tavola "limes"
         `(("probes" . ,(append (scalpello-plan-lisp (scalpello-tavola--limes-traefik))
                                (list scalpello-test--queue)))
           ("max-errors" . 10) ("max-duration" . 500)
           ("pledges" . ,(bound-and-true-p scalpello-test--pledges)))
         nil
       ,@body)))

(defvar scalpello-test--pledges nil "The pledges of the watch, in a test.")

(ert-deftest scalpello-limes-reads-the-probes ()
  "Fractions become whole numbers; what a probe does not measure stays unmeasured."
  (let ((scalpello-asking-fetch-function (scalpello-test--prometheus #'scalpello-test--bad-night)))
    (should (equal (scalpello-test--read-all)
                   '(("api" 720 1 120) ("checkout" 90 72 840)
                     ;; no traffic: no error ratio, and a NaN percentile is no measure
                     ("reports" 0 nil nil) ("search" 300 2 450))))
    (should (equal (scalpello-test--read-all nil (list scalpello-test--queue)) '(("queue" 40 nil nil))))))

(ert-deftest scalpello-limes-one-window-one-instant ()
  (let* (asked
         (scalpello-asking-fetch-function
          (lambda (_url query give _refuse)
            (push (cons (cdr (assoc "query" query)) (cdr (assoc "time" query))) asked)
            (funcall give (scalpello-test--vector "service")))))
    (scalpello-test--read-all "1m")
    (should (= (length asked) 3))
    (should (cl-every (lambda (a) (string-search "[1m]" (car a))) asked))
    ;; one reading is one instant: asked a moment apart, errors and requests do not add up
    (should (= 1 (length (delete-dups (mapcar #'cdr asked)))))))

(ert-deftest scalpello-limes-nothing-is-waited-for ()
  "Prometheus is asked everything at once, and the page says it is waiting until all is there."
  (let* ((inhibit-message t)
         answers
         (scalpello-asking-fetch-function
          (lambda (_url query give _refuse)
            (push (lambda () (funcall give (scalpello-test--bad-night (cdr (assoc "query" query)))))
                  answers))))
    (scalpello-test--in-tavola "limes" nil nil
      (should (= (length answers) 3))
      (should (equal (plist-get (scalpello-app-look) :title) "Limes: reading..."))
      (funcall (pop answers))
      (funcall (pop answers))
      (should (equal (plist-get (scalpello-app-look) :title) "Limes: reading..."))
      (funcall (pop answers))
      (should (string-prefix-p "1 suffering" (plist-get (scalpello-app-look) :title))))))

(ert-deftest scalpello-limes-fake-and-real-agree ()
  "The page bottega proves for a bad night is the page Emacs draws from Prometheus."
  (scalpello-test--with-the-watch #'scalpello-test--bad-night
    (scalpello-test--shown)
    (should (equal (buffer-substring-no-properties (point-min) (point-max))
                   (scalpello-affresco-session-session
                    (scalpello-limes-core-watch) (scalpello-limes-core-bad-night) nil)))
    (should (equal (plist-get (scalpello-app-look) :title)
                   "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services"))
    ;; the worst is where point lands, and RET shows its signals
    (should (equal (plist-get (scalpello-app-look) :point) "checkout"))
    (let ((seen (scalpello-app-press "RET")))
      (should (equal (mapcar #'car (plist-get seen :rows))
                     '("checkout" "checkout/rate" "checkout/errors" "checkout/p95"
                       "reports" "queue" "search" "api"))))))

(defun scalpello-test--faces-of (word)
  "The faces of WORD where it first appears in the buffer, as a list."
  (scalpello-test--shown)
  (save-excursion
    (goto-char (point-min))
    (search-forward word)
    (ensure-list (get-text-property (match-beginning 0) 'face))))

(ert-deftest scalpello-limes-tones-are-painted-by-emacs ()
  "The core says what a word means; a table in Emacs says how it looks."
  (scalpello-test--with-the-watch #'scalpello-test--bad-night
    (should (equal (scalpello-test--faces-of "1 suffering") '(error bold)))   ; the title
    (should (equal (scalpello-test--faces-of "suffering  ") '(error)))
    (should (equal (scalpello-test--faces-of "strained  ") '(warning)))
    (should (equal (scalpello-test--faces-of "blind  ") '(shadow)))
    (should (equal (scalpello-test--faces-of "fine") '(success)))
    (should-not (scalpello-test--faces-of "checkout"))
    (scalpello-app-press "RET" "checkout")
    (should (equal (scalpello-test--faces-of "beyond") '(error)))
    ;; another stylesheet: other faces, the same text
    ;; another stylesheet: no step is needed, Emacs paints again when it shows the buffer
    (let ((text (buffer-substring-no-properties (point-min) (point-max)))
          (scalpello-app-tone-faces '((bad . highlight))))
      (should (equal (scalpello-test--faces-of "beyond") '(highlight)))
      (should-not (scalpello-test--faces-of "fine"))
      (should (equal (buffer-substring-no-properties (point-min) (point-max)) text)))))

(ert-deftest scalpello-limes-looks-after-the-pledges-of-the-stacks ()
  "What the stacks undertake, as their charter writes it, is looked at from the edge."
  (let ((scalpello-test--pledges '(("sell" "api" "checkout") ("find" "search") ("archive" "api" "vault"))))
    (scalpello-test--with-the-watch #'scalpello-test--bad-night
      (scalpello-test--shown)
      (should (equal (seq-take (split-string (buffer-string) "\n") 4)
                     (list (concat "1 pledge at risk, 1 pledge unvouched, 1 suffering, 1 silent,"
                                   " 1 blind, 1 strained, of 5 services")
                           "«sell» is at risk: checkout suffering"
                           "«archive» cannot be vouched for: vault is not at the edge"
                           "«find» holds")))
      (should (equal (scalpello-test--faces-of "«sell»") '(error)))
      (should (equal (scalpello-test--faces-of "«archive»") '(warning)))
      (should (equal (scalpello-test--faces-of "«find»") '(success)))
      ;; point still lands on the worst service, below the pledges
      (should (equal (plist-get (scalpello-app-look) :point) "checkout")))))

(ert-deftest scalpello-limes-a-probe-names-components ()
  "The name the stacks know: Emacs's regexp takes it from the value of the label."
  (should (equal (scalpello-test--ask nil '(match-regexp "\\`[^-]+-\\([^-]+\\)-" "shop-checkout-80@kubernetes"))
                 '(gives (text "checkout"))))
  (should (equal (scalpello-test--ask nil '(match-regexp "\\`[^-]+-\\([^-]+\\)-" "api@file"))
                 '(gives (none)))))

(ert-deftest scalpello-limes-a-probe-names-components-on-the-page ()
  "With :component, the readings carry the names the stacks use."
  (let ((probes
         '((:name "traefik" :label "service" :rate "rate"
            :component "\\`[^-]+-\\(.+\\)-[0-9]+@kubernetes\\'")))
        (scalpello-asking-fetch-function
         (scalpello-test--prometheus
          (lambda (_q _t) (scalpello-test--vector "service" '("shop-checkout-80@kubernetes" . "1")
                                                  '("api@file" . "2"))))))
    (should (equal (scalpello-test--read-all nil probes) '(("api@file" 120 nil nil) ("checkout" 60 nil nil))))))

(ert-deftest scalpello-limes-does-not-pretend ()
  "If Prometheus cannot be asked, the page says so; what was read before is kept, as stale."
  (let ((answers t))
    (scalpello-test--with-the-watch
        (lambda (q _time) (if answers (scalpello-test--bad-night q) (error "Connection refused")))
      (setq answers nil)
      (let ((seen (scalpello-app-press "g")))
        (should (equal (plist-get seen :title)
                       (concat "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services"
                               " (stale: Prometheus does not answer at http://localhost:9090:"
                               " Connection refused)")))
        (should (equal (plist-get seen :said)
                       (concat "the limes cannot be read: Prometheus does not answer at"
                               " http://localhost:9090: Connection refused"))))))
  (scalpello-test--with-the-watch (lambda (_q _time) (error "Connection refused"))
    (should (equal (plist-get (scalpello-app-look) :title)
                   (concat "The limes cannot be read: Prometheus does not answer at"
                           " http://localhost:9090: Connection refused")))))

(ert-deftest scalpello-limes-a-failed-query-is-an-error ()
  "Prometheus answers that the query failed: the page says what Prometheus said."
  (scalpello-test--with-the-watch
      (lambda (_q _time) "{\"status\":\"error\",\"errorType\":\"bad_data\",\"error\":\"parse error\"}")
    (should (equal (plist-get (scalpello-app-look) :title)
                   "The limes cannot be read: Prometheus: parse error"))))

;;;; The requests of the SDK (sdk/request.bot), carried out by Emacs (lisp/scalpello-asking.el)

(defun scalpello-test--ask (roots r)
  "What Emacs answers to R inside ROOTS: (gives DATUM) or (refuses WHY)."
  (let (answer)
    (scalpello-plan-call nil r (lambda (d) (setq answer (list 'gives d)))
                         (lambda (why) (setq answer (list 'refuses why))) roots)
    (let ((deadline (time-add (current-time) 5)))
      (while (and (not answer) (time-less-p (current-time) deadline))
        (accept-process-output nil 0.05)))
    answer))

(ert-deftest scalpello-asking-no-place-leads-out ()
  "A place is inside its root: «..», «/» and unknown roots are refused, in one place."
  (let* ((dir (make-temp-file "root" t))
         (roots `(("box" . ,dir))))
    (with-temp-file (expand-file-name "a" dir) (insert "inside"))
    (should (equal (scalpello-test--ask roots '(read-file (place "box" ("a"))))
                   '(gives (text "inside"))))
    (should (equal (scalpello-test--ask roots '(read-file (place "box" (".." "etc" "passwd"))))
                   '(refuses "«..» is not a name inside a root")))
    (should (equal (scalpello-test--ask roots '(read-file (place "box" ("x/../../etc"))))
                   '(refuses "«x/../../etc» is not a name inside a root")))
    (should (equal (car (scalpello-test--ask roots '(read-file (place "elsewhere" ("a")))))
                   'refuses))
    ;; a move never goes over another file
    (with-temp-file (expand-file-name "b" dir) (insert "other"))
    (should (eq (car (scalpello-test--ask roots '(move-file "box" ("a") ("b")))) 'refuses))
    (should (equal (with-temp-buffer (insert-file-contents (expand-file-name "b" dir)) (buffer-string))
                   "other"))))

(ert-deftest scalpello-asking-a-program-without-a-shell ()
  "A program gets its arguments as a list: a «;» is an argument, not a second command."
  (should (equal (scalpello-test--ask nil '(run-process "echo" ("a;" "rm" "-rf" "x")))
                 '(gives (cell (number 0) (cell (text "a; rm -rf x\n") (none))))))
  (should (equal (car (scalpello-test--ask nil '(run-process "no-such-program-here" nil)))
                 'refuses)))

(ert-deftest scalpello-asking-letters-in-their-charsets ()
  "A letter is bytes: headers in 8 bits, a body in Latin-1 or quoted-printable, all read right."
  (let ((latin (concat "From: a@b.c\nTo: me@avit.io\nSubject: L'intonaco è pronto\n"
                       "Content-Type: text/plain; charset=iso-8859-1\n\n"
                       (decode-coding-string (encode-coding-string "finché è fresco" 'latin-1)
                                             'utf-8)))
        (qp (concat "From: a@b.c\nTo: me@avit.io\nSubject: =?utf-8?q?Perch=C3=A9?=\n"
                    "Content-Type: text/plain; charset=utf-8\n"
                    "Content-Transfer-Encoding: quoted-printable\n\nfinch=C3=A9 =C3=A8 fresco")))
    (should (equal (nth 2 (scalpello-asking--parse latin)) "L'intonaco è pronto"))
    (should (equal (nth 6 (scalpello-asking--parse latin)) "finché è fresco"))
    (should (equal (nth 2 (scalpello-asking--parse qp)) "Perché"))
    (should (equal (nth 6 (scalpello-asking--parse qp)) "finché è fresco"))))

(ert-deftest scalpello-asking-letters-there-and-back ()
  "A letter Emacs composes, Emacs reads back as it was written."
  (let ((text (scalpello-asking--compose "me@avit.io" '("anna@bottega.it" "bob@bottega.it")
                                         "Perché no" "<x@y>" "Ciao.\nA domani.")))
    (pcase-let ((`(,from ,to ,subject ,_date ,_time ,_id ,body) (scalpello-asking--parse text)))
      (should (equal (list from to subject body)
                     '("me@avit.io" ("anna@bottega.it" "bob@bottega.it") "Perché no"
                       "Ciao.\nA domani."))))))

(ert-deftest scalpello-plan-at-once ()
  "At once: every part asked together; the values in order, when the last arrives; or the first stop."
  (let (pending end)
    (scalpello-plan-follow '(at-once ((ask (fresh-name)) (ret "b") (ask (fresh-name))))
                           (lambda (_r give _refuse) (push give pending))
                           (lambda (a) (setq end (list 'gave a)))
                           (lambda (why) (setq end (list 'stopped why))))
    (should (= (length pending) 2))     ; both asked, none answered yet
    (should-not end)
    (funcall (pop pending) "c")         ; the last asked answers first
    (should-not end)
    (funcall (pop pending) "a")
    (should (equal end '(gave ("a" "b" "c")))))
  (let (end)
    (scalpello-plan-follow '(at-once ((ask (fresh-name)) (fail "no")))
                           (lambda (_r _give _refuse) nil)
                           (lambda (a) (setq end (list 'gave a)))
                           (lambda (why) (setq end (list 'stopped why))))
    (should (equal end '(stopped "no")))))

(ert-deftest scalpello-plan-as-long-as-it-needs ()
  "A plan of thousands of requests, each answered at once, does not deepen the Lisp stack."
  (let ((plan '(ret 0)))
    (dotimes (_ 5000)
      (setq plan (list 'bind plan (lambda (n) (list 'bind '(ask (fresh-name))
                                                    (lambda (_) (list 'ret (1+ n))))))))
    (let (end)
      (scalpello-plan-follow plan (lambda (_r give _refuse) (funcall give '(text "x")))
                             (lambda (a) (setq end a)) #'ignore)
      (should (= end 5000)))))

;;;; The mail (core/mail.bot), on a Maildir made here

(defun scalpello-test--letter (dir name headers body)
  "Write in DIR the letter NAME with HEADERS (alist) and BODY."
  (make-directory dir t)
  (with-temp-file (expand-file-name name dir)
    (dolist (h headers) (insert (car h) ": " (cdr h) "\n"))
    (insert "\n" body "\n")))

(defvar scalpello-test--mail-sync "" "The sync command of the mail in the tests: none.")

(defmacro scalpello-test--with-the-mail (&rest body)
  "Run BODY in the page of the mail, on a Maildir with two letters and a draft.
Inside BODY, `root' is the Maildir and `sent' collects what was sent."
  (declare (indent 0))
  `(let* ((inhibit-message t)
          (root (make-temp-file "maildir" t))
          (sent nil)
          (scalpello-asking-send-function (lambda (text) (push text sent))))
     (scalpello-test--letter (expand-file-name "INBOX/new" root) "1.a.host"
                             '(("From" . "Anna <anna@bottega.it>") ("To" . "me@avit.io")
                               ("Subject" . "The fresco") ("Message-ID" . "<fresco@bottega.it>")
                               ("Date" . "Sat, 05 Dec 2026 09:00:00 +0100"))
                             "The plaster is ready.\nCome tomorrow.")
     (scalpello-test--letter (expand-file-name "INBOX/cur" root) "2.b.host:2,S"
                             '(("From" . "ci@github.com") ("To" . "me@avit.io")
                               ("Subject" . "Run failed")
                               ("Date" . "Fri, 04 Dec 2026 09:00:00 +0100"))
                             "roundtrip: failed")
     (scalpello-test--letter (expand-file-name "Drafts/cur" root) "9.c.host:2,DS"
                             '(("From" . "me@avit.io") ("To" . "anna@bottega.it")
                               ("Subject" . "Re: The fresco"))
                             "I will be there.")
     (scalpello-test--in-tavola "mail"
         `(("sync" . ,scalpello-test--mail-sync) ("address" . ,user-mail-address))
         `(("mail" . ,root))
       ,@body)))

(ert-deftest scalpello-mail-reads-the-maildir ()
  "The page is what the Maildir holds: the newest first, the unseen ones counted."
  (scalpello-test--with-the-mail
    (should (equal (plist-get (scalpello-app-look) :title) "Inbox: 1 unseen, of 2"))
    (should (equal (mapcar #'car (plist-get (scalpello-app-look) :rows)) '("1.a.host" "2.b.host" "9.c.host")))
    (should (equal (cadr (assoc "9.c.host" (plist-get (scalpello-app-look) :rows)))
                   "anna@bottega.it  Re: The fresco"))))

(ert-deftest scalpello-mail-read-and-archive ()
  "RET shows the text and marks the letter seen in its file; a moves it to the archive."
  (scalpello-test--with-the-mail
    (let ((rows (plist-get (scalpello-app-press "RET" "1.a.host") :rows)))
      (should (member "    Come tomorrow." (mapcar #'cadr rows))))
    (should (file-exists-p (expand-file-name "INBOX/cur/1.a.host:2,S" root)))
    (should (equal (plist-get (scalpello-app-look) :title) "Inbox: 0 unseen, of 2"))
    (should (equal (plist-get (scalpello-app-press "a" "2.b.host") :said) "archived"))
    (should (file-exists-p (expand-file-name "Archive/cur/2.b.host:2,S" root)))
    (should-not (assoc "2.b.host" (plist-get (scalpello-app-look) :rows)))))

(ert-deftest scalpello-mail-a-reply-is-a-draft ()
  "r writes a draft that answers the letter: a file in Drafts, and nothing sent."
  (scalpello-test--with-the-mail
    (should (equal (plist-get (scalpello-app-press "r" "1.a.host") :question)
                   '("Reply to anna@bottega.it" any)))
    (should (equal (plist-get (scalpello-app-answer "Yes, at nine.") :said)
                   "a draft to anna@bottega.it is in Drafts"))
    (let ((drafts (directory-files (expand-file-name "Drafts/cur" root) t "\\`[^.]")))
      (should (= (length drafts) 2))
      (should (cl-some (lambda (f)
                         (with-temp-buffer
                           (insert-file-contents f)
                           (and (search-forward "Subject: Re: The fresco" nil t)
                                (search-forward "In-Reply-To: <fresco@bottega.it>" nil t)
                                (search-forward "Yes, at nine." nil t))))
                       drafts)))
    (should-not sent)))

(ert-deftest scalpello-mail-a-person-sends ()
  "s asks, only of a person, whether to send and to whom; «send» sends and files it."
  (scalpello-test--with-the-mail
    (scalpello-app-press "s" "9.c.host")
    (should (equal (plist-get (scalpello-app-look) :question)
                   '("Send «Re: The fresco» to anna@bottega.it?" ("send" "keep"))))
    (should (equal (plist-get (scalpello-app-answer "send") :said) "sent to anna@bottega.it"))
    (should (= (length sent) 1))
    (should (string-match-p "^To: anna@bottega.it$" (car sent)))
    (should (file-exists-p (expand-file-name "Sent/cur/9.c.host:2,DS" root)))))

(ert-deftest scalpello-mail-an-agent-does-not-send ()
  "An agent can press s: its plan stops at the question that only a person answers.
Nor can it answer that question when a person's plan asks it."
  (scalpello-test--with-the-mail
    (let ((scalpello-app--agent t))
      (should (equal (plist-get (scalpello-app-press "s" "9.c.host") :said)
                     "only a person can answer «Send «Re: The fresco» to anna@bottega.it?»")))
    (scalpello-app-press "s" "9.c.host")
    (let ((scalpello-app--agent t))
      (should-error (scalpello-app-answer "send") :type 'user-error))
    (scalpello-app-press "C-g")
    (should-not sent)
    (should (file-exists-p (expand-file-name "Drafts/cur/9.c.host:2,DS" root)))))

(ert-deftest scalpello-mail-what-was-confirmed-is-sent ()
  "If the draft's recipients change after the question, nothing is sent: checked while running."
  (scalpello-test--with-the-mail
    (scalpello-app-press "s" "9.c.host")
    (let ((file (expand-file-name "Drafts/cur/9.c.host:2,DS" root)))
      (with-temp-file file
        (insert "From: me@avit.io\nTo: someone@else.com\nSubject: Re: The fresco\n\nHi\n")))
    (should (string-prefix-p "the recipients changed since they were confirmed"
                             (plist-get (scalpello-app-answer "send") :said)))
    (should-not sent)))

(ert-deftest scalpello-mail-a-failed-sync-is-a-warning ()
  "A synchronization that fails does not stop the reading: the title says why."
  (let* ((script (make-temp-file "sync" nil ".sh" "echo cannot reach the server; exit 1\n"))
         (scalpello-test--mail-sync (concat "sh " script)))
    (scalpello-test--with-the-mail
      (let ((deadline (time-add (current-time) 5)))
        ;; a file event may have the folders read before the sync ends: wait for the sync
        (while (and (not (string-match-p "synchronized" (plist-get (scalpello-app-look) :title)))
                    (time-less-p (current-time) deadline))
          (accept-process-output nil 0.05)))
      (should (equal (plist-get (scalpello-app-look) :title)
                     "Inbox: 1 unseen, of 2 (not synchronized: cannot reach the server)")))))

;;;; The applications, offered to an agent (lisp/scalpello-mcp.el)

(defmacro scalpello-test--with-an-agent (&rest body)
  "Run BODY with an Emacs offering its applications on a socket, and an agent on it.
Inside BODY, (call METHOD PARAMS) sends a request and returns its answer."
  (declare (indent 0))
  `(let* ((process-environment (cons (concat "XDG_STATE_HOME=" (make-temp-file "state" t))
                                     process-environment))
          (inhibit-message t)
          (received "")
          (socket (scalpello-mcp-start))
          (agent (make-network-process
                  :name "agent" :family 'local :service socket :noquery t
                  :coding 'utf-8-unix
                  :filter (lambda (_p text) (setq received (concat received text)))))
          (id 0))
     (cl-flet ((call (method params)
                 (setq id (1+ id))
                 (process-send-string
                  agent (concat (json-serialize `((jsonrpc . "2.0") (id . ,id) (method . ,method)
                                                  (params . ,params)))
                                "\n"))
                 (let ((deadline (time-add (current-time) 5)) answer)
                   (while (and (not answer) (time-less-p (current-time) deadline))
                     (accept-process-output agent 0.05)
                     (while (string-match "\n" received)
                       (let ((m (json-parse-string (substring received 0 (match-beginning 0))
                                                   :object-type 'alist :array-type 'list
                                                   :null-object nil :false-object nil)))
                         (setq received (substring received (match-end 0)))
                         (when (equal (alist-get 'id m) id) (setq answer m)))))
                   answer)))
       (unwind-protect (progn ,@body)
         (delete-process agent)
         (scalpello-mcp-stop)
         (when (get-buffer "*issues*") (kill-buffer "*issues*"))))))

(defun scalpello-test--tool (answer)
  "What a tool returned in ANSWER: the page seen, or the refusal."
  (let ((result (alist-get 'result answer)))
    (if (alist-get 'isError result)
        (list :refused (alist-get 'text (car (alist-get 'content result))))
      (alist-get 'structuredContent result))))

(ert-deftest scalpello-mcp-only-the-cage ()
  "An agent is offered the cage and nothing else: no eval, no files, no shell."
  (scalpello-test--with-an-agent
    (should (equal (alist-get 'name (alist-get 'serverInfo (alist-get 'result
                                                                     (call "initialize" nil))))
                   "scalpello"))
    (should (equal (mapcar (lambda (tool) (alist-get 'name tool))
                           (alist-get 'tools (alist-get 'result (call "tools/list" nil))))
                   '("apps" "open" "look" "press" "answer" "wait")))
    (should (equal (alist-get 'code (alist-get 'error (call "emacs/eval" nil))) -32601))))

(ert-deftest scalpello-mcp-an-agent-moves-an-issue ()
  "Open, press s on a row, answer: the same story a person would make, told as data."
  (scalpello-test--with-issues '(("AV-1" "The site does not build" "to do" "The flake.lock is missing."))
    (scalpello-test--with-an-agent
      (call "initialize" nil)
      (let ((seen (scalpello-test--tool (call "tools/call" '((name . "open")
                                                             (arguments (app . "issues")))))))
        (should (equal (alist-get 'buffer seen) "*issues*"))
        (should (equal (mapcar (lambda (k) (alist-get 'key k))
                               (alist-get 'keys (car (alist-get 'rows seen))))
                       '("RET" "s"))))
      (let ((seen (scalpello-test--tool
                   (call "tools/call" '((name . "press")
                                        (arguments (buffer . "*issues*") (key . "s")
                                                   (row . "AV-1")))))))
        (should (equal (alist-get 'question seen)
                       '((what . "Move AV-1 to") (choices "in progress") (in_person)))))
      ;; what a person could not do, the agent cannot: the refusal is an answer, not a failure
      (should (equal (scalpello-test--tool
                      (call "tools/call" '((name . "press")
                                           (arguments (buffer . "*issues*") (key . "RET")))))
                     '(:refused "A question is pending: Move AV-1 to (answer it, or press C-g)")))
      ;; a refusal is shown whole, a page by what it says
      (should (equal (let ((seen (scalpello-test--tool
                                  (call "tools/call" '((name . "answer")
                                                       (arguments (buffer . "*issues*")
                                                                  (answer . "in progress")))))))
                       (if (eq (car-safe seen) :refused) seen (alist-get 'said seen)))
                     "AV-1: now «in progress»"))
      (should (equal (scalpello-test--status "AV-1") "in progress")))))

(ert-deftest scalpello-mcp-c-g-gives-up ()
  "C-g gives a pending question up, as in the minibuffer: nothing moves, and the plan says so."
  (scalpello-test--with-the-issues
    (scalpello-app-press "s" "AV-2")
    (let ((seen (scalpello-app-press "C-g")))
      (should-not (plist-get seen :question))
      (should (equal (plist-get seen :said) "nothing was chosen")))
    (should (equal (scalpello-test--status "AV-2") "in progress"))
    ;; and what was said before the next key is not shown as if it were new
    (should-not (plist-get (scalpello-app-press "RET" "AV-1") :said))))


;;;; The tavole: applications that are modules of bottega (affresco/tavola.bot, lisp/scalpello-tavole.el)


(defconst scalpello-test--peek
  "(require bottega/lib/text scalpello/sdk/datum scalpello/sdk/request scalpello/mestica/plan
         scalpello/mestica/emacs scalpello/affresco/app scalpello/affresco/tavola)
(data Message (arrived (List String)) (refused String))
(claim peek (App (List String) Message ⊥))
(define peek
  (app (step nil (list (asking (names-in (place \"notes\" nil)) arrived refused)))
       (λ (m msg) (match msg ((arrived ns) (step ns nil)) ((refused why) (step m (list (say why))))))
       (λ (m) (page (map (λ (n) (laid row-line (just n) (list (span neutral n)) nil)) m) nil))
       (λ (_ _) (refused \"?\"))
       (λ (_) nil)))
(claim tavola Tavola)
(define tavola (tavola-of \"@name@\" \"It looks where it did not say it would\" \"@key@\" nil peek))
"
  "A tavola that declares nothing, and reads the notes all the same.")

(defun scalpello-test--peek (name key)
  (string-replace "@key@" key (string-replace "@name@" name scalpello-test--peek)))

(defmacro scalpello-test--with-tavole (own &rest body)
  "BODY with Scalpello's tavole and OWN, ((DIRECTORY . SOURCE) …), hung.
The notes are in a new directory, NOTES, with two of them."
  (declare (indent 1))
  `(let* ((home (make-temp-file "tavole" t))
          (notes (expand-file-name "notes" home))
          (mine (expand-file-name "own" home))
          (scalpello-tavole-directories (list (expand-file-name "tavole" scalpello-tavole--scalpello) mine))
          (scalpello-tavole-roots `(("notes" ("notes" . ,notes))))
          (scalpello-tavole nil) (scalpello-tavole-refused nil) (scalpello-tavole--where nil)
          (inhibit-message t))
     (ignore notes)
     (make-directory notes t)
     (dolist (f '("ideas.md" "shopping.md")) (write-region "" nil (expand-file-name f notes)))
     (dolist (o ,own)
       (make-directory (expand-file-name (car o) mine) t)
       (write-region (cdr o) nil (expand-file-name "tavola.bot" (expand-file-name (car o) mine))))
     (unwind-protect (progn (scalpello-tavole-hang) ,@body)
       (delete-directory home t))))

(ert-deftest scalpello-tavole-the-notes-hang-and-open ()
  "The tavola of the notes hangs on C-z SPC n, and what bottega proves of it is what Emacs shows."
  (scalpello-test--with-tavole nil
    (should (assoc "notes" scalpello-tavole))
    (should (eq (keymap-lookup scalpello-tavole-map "n") 'scalpello-tavola-notes))
    (save-window-excursion
      (with-current-buffer (scalpello-tavola-open "notes")
        (unwind-protect
            (progn
              (should (equal (scalpello-test--account)
                             (scalpello-affresco-session-session
                              (scalpello-tavola--notes-notes) #'scalpello-tavola--notes-two-notes nil)))
              ;; n asks a name, writes the note, opens it for a person, and the page reads the directory again
              (scalpello-app-press "n")
              (scalpello-app-answer "letters.md")
              (should (file-exists-p (expand-file-name "letters.md" notes)))
              (should (equal (mapcar #'car (plist-get (scalpello-app-look) :rows))
                             '("ideas.md" "letters.md" "shopping.md")))
              (should (equal (car scalpello-app--said) "letters.md: written")))
          (when (get-file-buffer (expand-file-name "letters.md" notes))
            (kill-buffer (get-file-buffer (expand-file-name "letters.md" notes))))
          (kill-buffer))))))

(ert-deftest scalpello-tavole-what-is-not-declared-is-refused ()
  "A tavola that declared no root cannot read one: the request does not reach Emacs."
  (scalpello-test--with-tavole (list (cons "peek" (scalpello-test--peek "peek" "p")))
    (should (assoc "peek" scalpello-tavole))
    (save-window-excursion
      (with-current-buffer (scalpello-tavola-open "peek")
        (unwind-protect
            (progn
              (should (string-prefix-p "peek did not declare what this asks: (list-files"
                                       (car scalpello-app--said)))
              (should-not (plist-get (scalpello-app-look) :rows)))
          (kill-buffer))))))

(ert-deftest scalpello-tavole-what-does-not-hang ()
  "A key that clashes, a module that does not check: the tavola does not hang, and says why."
  (scalpello-test--with-tavole (list (cons "other" (scalpello-test--peek "other" "n"))
                                     (cons "broken" "(require scalpello/affresco/tavola)\n(claim tavola Tavola)\n(define tavola 3)\n"))
    (should (assoc "notes" scalpello-tavole))
    (should-not (assoc "other" scalpello-tavole))
    (should (equal (cdr (cl-find-if (lambda (r) (string-suffix-p "/other" (car r))) scalpello-tavole-refused))
                   "C-z SPC n clashes with C-z SPC n"))
    (should (string-match-p "broken/tavola.bot:3:[0-9]+: tavola: .*expected Tavola"
                            (cdr (cl-find-if (lambda (r) (string-suffix-p "/broken" (car r))) scalpello-tavole-refused))))))

(ert-deftest scalpello-tavole-for-an-agent ()
  "An agent sees the tavole that let it, and only those."
  (scalpello-test--with-tavole (list (cons "peek" (scalpello-test--peek "peek" "p")))
    (should (assoc "notes" (scalpello-tavole-for-agents)))
    (should-not (assoc "peek" (scalpello-tavole-for-agents)))
    (should (assoc "notes" (scalpello-mcp--apps)))))

;;;; Banco: a shell where a line is a term of bottega

(defmacro scalpello-test--with-banco (&rest body)
  "BODY with the tavole hung, in a new directory DIR with a.txt, sessions kept in SESSIONS."
  (declare (indent 0))
  `(let* ((dir (file-name-as-directory (make-temp-file "banco" t)))
          (sessions (make-temp-file "sessions" t))
          (default-directory dir))
     (write-region "uno\ndue\ntre\n" nil (expand-file-name "a.txt" dir))
     (scalpello-test--with-tavole nil
       (let ((scalpello-tavole-roots `(("banco" ("sessions" . ,sessions)))))
         (unwind-protect (progn ,@body)
           (delete-directory dir t)
           (delete-directory sessions t))))))

(defun scalpello-test--wait-for (test)
  "Wait until TEST holds, ten seconds at most."
  (let ((deadline (+ (float-time) 10)))
    (while (and (not (funcall test)) (< (float-time) deadline))
      (accept-process-output nil 0.02))))

(ert-deftest scalpello-banco-a-person-writes ()
  "At banco's prompt: processes run, declarations stay for the lines after, plans answer terms."
  (scalpello-test--with-banco
    (save-window-excursion
      (with-current-buffer (scalpello-tavola-open "banco")
        (unwind-protect
            (let ((scalpello-app--driven t))
              (scalpello-test--wait-for (lambda () (not (string-empty-p (scalpello-banco-core-Model.file scalpello-app--model)))))
              (dolist (line '("(into (cat \"a.txt\") (grep \"u\"))"
                              "(claim f (→ Nat Nat)) (define (f n) (+ n 1))"
                              "(f 2)"
                              "(bind (glob \"*.txt\") (λ (fs) (ret (length fs))))"
                              "(g 2)"
                              "(ls \"nothing-here\")"))
                ;; RET once: after each line, banco asks the next
                (unless scalpello-app--question (scalpello-app-press "RET"))
                (scalpello-app-answer line)
                (scalpello-test--wait-for (lambda () scalpello-app--question)))
              (scalpello-test--wait-for (lambda () (string-match-p "✗ exit" (scalpello-test--account))))
              (let ((page (scalpello-test--account)))
                (should (string-match-p "❯ (into (cat \"a.txt\") (grep \"u\"))\n  uno\n  due\n" page))
                (should (string-match-p "declared f\n" page))
                (should (string-match-p "❯ (f 2)\n  3 : Nat\n" page))
                (should (string-match-p "  1 : Nat\n" page))
                (should (string-match-p "❯ (g 2)\n  <line>:1:1: unknown name: g" page))
                (should (string-match-p "nothing-here.*\n  ✗ exit [12]" page)))
              ;; the session is a script: every line that was not refused, in order
              (let ((file (expand-file-name (scalpello-banco-core-Model.file scalpello-app--model) sessions)))
                (scalpello-test--wait-for (lambda () (file-exists-p file)))
                (should (equal (scalpello-test--file-text file)
                               (concat "(into (cat \"a.txt\") (grep \"u\"))\n"
                                       "(claim f (→ Nat Nat)) (define (f n) (+ n 1))\n"
                                       "(f 2)\n"
                                       "(bind (glob \"*.txt\") (λ (fs) (ret (length fs))))\n")))))
          (kill-buffer))))))

(ert-deftest scalpello-banco-opened-by-another ()
  "Another tavola opens banco with lines, and has what each did: the first that fails stops it."
  (scalpello-test--with-banco
    (should (equal (scalpello-banco-run '("(echo \"ciao\")" "(+ 2 3)") 10)
                   '(t ("(echo \"ciao\")" "ran" 0 "ciao\n" "") ("(+ 2 3)" "value" "5" "Nat"))))
    (pcase-let ((`(,ok (,line ,kind ,why) . ,more) (scalpello-banco-run '("(f 2)" "(echo \"ciao\")") 10)))
      (should-not ok)
      (should (equal (list line kind more) '("(f 2)" "refused" nil)))
      (should (string-prefix-p "<line>:1:1: unknown name: f" why)))
    ;; and it closed: nothing is left open
    (let ((open (lambda () (cl-find-if (lambda (b) (string-prefix-p "*banco" (buffer-name b))) (buffer-list)))))
      (scalpello-test--wait-for (lambda () (not (funcall open))))
      (should-not (funcall open)))))

(ert-deftest scalpello-banco-opens-an-application ()
  "A line opens an application, a value: the plan goes on with what it finishes with, typed."
  (scalpello-test--with-banco
    (should (equal (scalpello-banco-run
                    '("(require scalpello/core/banco)"
                      "(bind (open (script (list \"(echo \\\"a\\\")\" \"(ls \\\"non-c-e\\\")\"))) (λ (t) (ret (length (Transcript.entries t)))))")
                    20)
                   '(t ("(require scalpello/core/banco)" "declared" "scalpello/core/banco")
                       ("(bind (open (script (list \"(echo \\\"a\\\")\" \"(ls \\\"non-c-e\\\")\"))) (λ (t) (ret (length (Transcript.entries t)))))"
                        "value" "2" "Nat"))))))

(ert-deftest scalpello-banco-requires-a-module ()
  "(require \"defs.bot\"): from banco's directory, kept by its full name; change it, the next line sees it."
  (scalpello-test--with-banco
    (let ((defs (expand-file-name "defs.bot" dir))
          (elsewhere (make-temp-file "elsewhere" t)))
      (write-region "; twice\n(claim twice (→ Nat Nat))\n(define (twice n) (* 2 n))\n" nil defs)
      (save-window-excursion
        (with-current-buffer (scalpello-tavola-open "banco")
          (unwind-protect
              (let ((scalpello-app--driven t)
                    (write (lambda (line)
                             (unless scalpello-app--question (scalpello-app-press "RET"))
                             (scalpello-app-answer line)
                             (scalpello-test--wait-for (lambda () scalpello-app--question)))))
                (funcall write "(require \"defs.bot\")")
                (funcall write "(twice 3)")
                (write-region "(claim twice (→ Nat Nat))\n(define (twice n) (* 3 n))\n" nil defs)
                ;; and elsewhere: it was kept by its full name
                (funcall write (format "(cd %S)" elsewhere))
                (funcall write "(twice 3)")
                (let ((page (scalpello-test--account)))
                  (should (string-match-p "❯ (require \"defs.bot\")\n  declared defs.bot" page))
                  (should (string-match-p "❯ (twice 3)\n  6 : Nat\n" page))
                  (should (string-match-p "❯ (twice 3)\n  9 : Nat" page))))
            (kill-buffer)
            (delete-directory elsewhere t)))))))

(ert-deftest scalpello-banco-speaks-disegno ()
  "Disegno's words are on banco's lines: a drawing is a value; a wrong one is refused before nix."
  (scalpello-test--with-banco
    (pcase-let ((`(,ok . ,entries)
                 (scalpello-banco-run
                  '("(length (drawing 0 (dir-of (pipe container (with-dir \"src\" (host \".\")) (with-exec (list \"make\"))) \"out\")))"
                    "(realize (dir-of container \"/etc\"))")
                  20)))
      (should-not ok)
      (should (equal (nth 0 entries)
                     '("(length (drawing 0 (dir-of (pipe container (with-dir \"src\" (host \".\")) (with-exec (list \"make\"))) \"out\")))" "value" "5" "Nat")))
      (should (equal (nth 1 entries)
                     '("(realize (dir-of container \"/etc\"))" "refused" "/etc: a path inside, below its root"))))))

(ert-deftest scalpello-banco-and-an-agent ()
  "An agent sees banco only if the person said yes; then it writes lines, and reads the page."
  (scalpello-test--with-banco
    (should-not (assoc "banco" (scalpello-mcp--apps)))
    (let ((scalpello-tavole-settings '(("banco" ("agents" . "yes"))))
          (got nil))
      (should (assoc "banco" (scalpello-mcp--apps)))
      (cl-flet ((call (tool arguments)
                  (setq got nil)
                  (scalpello-mcp--call tool arguments (lambda (r) (setq got (alist-get 'structuredContent r))))
                  got))
        (let ((buffer (alist-get 'buffer (call "open" '((app . "banco"))))))
          (unwind-protect
              (progn
                (call "press" `((buffer . ,buffer) (key . "RET")))
                (call "answer" `((buffer . ,buffer) (answer . "(claim twice (→ Nat Nat)) (define (twice n) (* 2 n))")))
                (scalpello-test--wait-for (lambda () (alist-get 'question (call "look" `((buffer . ,buffer))))))
                (call "answer" `((buffer . ,buffer) (answer . "(twice 21)")))
                (scalpello-test--wait-for
                 (lambda () (string-match-p "42 : Nat" (alist-get 'text (call "look" `((buffer . ,buffer)))))))
                (should (string-match-p "❯ (twice 21)\n  42 : Nat" (alist-get 'text (call "look" `((buffer . ,buffer)))))))
            (kill-buffer buffer)))))))

(ert-deftest scalpello-banco-a-script ()
  "A script: the lines of a file, a claim with its define; banco without a screen."
  (should (equal (scalpello-banco-lines "; a comment\n(echo \"a\")\n(claim f (→ Nat Nat))\n(define (f n) n)\n\n(f 1)\n")
                 '("(echo \"a\")" "(claim f (→ Nat Nat))\n(define (f n) n)" "(f 1)"))))

(ert-deftest scalpello-tavole-a-new-one ()
  "A new tavola starts whole: it checks, and hangs on its own key."
  (scalpello-test--with-tavole nil
    (save-window-excursion
      (scalpello-tavola-new "mine" "j")
      (kill-buffer))
    (scalpello-tavole-hang)
    (should (assoc "mine" scalpello-tavole))
    (should (eq (keymap-lookup scalpello-tavole-map "j") 'scalpello-tavola-mine))))

;;; scalpello-test.el ends here
