;;; scalpello-tavole.el --- Tavole: applications that are modules of bottega  -*- lexical-binding: t; -*-

;;; Commentary:
;; A tavola is an application written in bottega and nothing else, in a
;; directory of its own: DIRECTORY/tavola.bot, which defines `tavola'
;; (affresco/tavola.bot).  Scalpello's are in tavole/; a person's own,
;; written or received, in ~/.config/scalpello/tavole/.
;;
;; Hanging a tavola is three things, and none is decided here:
;;
;; - bottega's kernel checks the module (`bottega-load'): a tavola with
;;   an error, a TODO or a broken proof does not hang, and says its line;
;; - its key, after C-z SPC, must not clash with Scalpello's keys nor
;;   with the tavole hung before it: affresco/parete.bot finds the
;;   clashes, with the same function that proves sdk/keys.bot;
;; - what it may ask of the world is its needs, and the shell of the
;;   applications asks affresco/tavola.bot before every request.
;;
;; What is done here is Emacs's part: finding the directories, binding
;; the keys, remembering which directory the person chose for a root.
;;
;; For beginners: `defalias' gives a function a name, here one per
;; tavola (scalpello-tavola-notes), so that it can be bound to a key and
;; called with M-x.  A keymap held in a variable can be changed while
;; Emacs runs: C-z SPC sees the tavole hung now.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'scalpello-app)
(require 'scalpello-affresco-tavola)
(require 'scalpello-affresco-parete)

(declare-function bottega-load "bottega" (path feature))
(defvar bottega-collections)
(defvar bottega-mode-map)

(defconst scalpello-tavole--scalpello
  (file-name-as-directory (expand-file-name ".." (file-name-directory (or load-file-name buffer-file-name))))
  "Scalpello's directory: the collection scalpello of a tavola's requires.")

(defcustom scalpello-tavole-directories
  (list (expand-file-name "tavole" scalpello-tavole--scalpello)
        (expand-file-name "scalpello/tavole" (or (getenv "XDG_CONFIG_HOME") "~/.config")))
  "Where the tavole are: every subdirectory with a tavola.bot is one.
The first are hung first: a later tavola whose key clashes does not hang."
  :type '(repeat directory)
  :group 'scalpello)

(defcustom scalpello-tavole-settings nil
  "What the person chose for each tavola: ((TAVOLA (NAME . VALUE) ...) ...).
NAME is a site (its URL), a command (its line), or a setting (any Lisp
data).  What is not named here is what `scalpello-tavola-set' remembered,
or else the default the tavola declares."
  :type '(alist :key-type string :value-type (alist :key-type string :value-type sexp))
  :group 'scalpello)

(defcustom scalpello-tavole-roots nil
  "The directory of each root of each tavola.
An alist ((TAVOLA (ROOT . DIRECTORY) ...) ...).  A root not named here
is asked the first time the tavola opens, and remembered."
  :type '(alist :key-type string :value-type (alist :key-type string :value-type directory))
  :group 'scalpello)

(defvar scalpello-tavole nil "The tavole hung: alist NAME → tavola.")
(defvar scalpello-tavole--where nil "Where each tavola hung comes from: alist NAME → directory.")
(defvar scalpello-tavole-refused nil "The tavole that did not hang: alist DIRECTORY → why.")

(defvar-keymap scalpello-tavole-map
  :doc "The tavole, on C-z SPC: one key each.")

;; A tavola requires (require scalpello/affresco/tavola …): the collection is this directory.
(with-eval-after-load 'bottega
  (add-to-list 'bottega-collections (cons "scalpello" scalpello-tavole--scalpello)))

;;;; Hanging

(defun scalpello-tavole--load (dir)
  "The tavola of DIR, checked by bottega's kernel; or signal why not."
  (require 'bottega)
  (let* ((name (file-name-nondirectory (directory-file-name dir)))
         (feature (intern (format "scalpello-tavola--%s" name))))
    (unless (string-match-p "\\`[a-z][a-z0-9-]*\\'" name)
      (error "a tavola's directory is one word: a-z, 0-9, -"))
    (bottega-load (expand-file-name "tavola.bot" dir) feature)
    (funcall (intern (format "%s-tavola" feature)))))

(defun scalpello-tavole--directories ()
  "Every directory of a tavola, in the order they hang."
  (cl-loop for root in scalpello-tavole-directories
           when (file-directory-p root)
           append (cl-loop for d in (directory-files root t "\\`[^.]")
                           when (file-exists-p (expand-file-name "tavola.bot" d))
                           collect d)))

(defun scalpello-tavole--command (name)
  (intern (format "scalpello-tavola-%s" name)))

(defun scalpello-tavole-hang ()
  "Hang every tavola: check it, find its key a place, bind it on C-z SPC.
Say which did not hang, and why."
  (interactive)
  (let ((hung nil) (refused nil) (where nil))
    (dolist (dir (scalpello-tavole--directories))
      (condition-case err
          (let* ((tavola (scalpello-tavole--load dir))
                 (name (scalpello-affresco-tavola-Tavola.name tavola))
                 (clashes (scalpello-affresco-parete-placed
                           (append (mapcar #'cdr hung) (list tavola)))))
            (cond (clashes (push (cons dir (string-join clashes "; ")) refused))
                  ((assoc name hung) (push (cons dir (format "another tavola is called %s" name)) refused))
                  (t (setq hung (append hung (list (cons name tavola))))
                     (push (cons name dir) where))))
        (error (push (cons dir (error-message-string err)) refused))))
    (setq scalpello-tavole hung
          scalpello-tavole--where where
          scalpello-tavole-refused (nreverse refused))
    (setcdr scalpello-tavole-map nil)
    (dolist (entry hung)
      (let ((name (car entry)) (tavola (cdr entry)))
        (defalias (scalpello-tavole--command name)
          (lambda () (interactive) (scalpello-tavola-open name))
          (format "Open the tavola %s: %s" name (scalpello-affresco-tavola-Tavola.says tavola)))
        (keymap-set scalpello-tavole-map (scalpello-affresco-tavola-Tavola.key tavola)
                    (scalpello-tavole--command name))))
    (when (called-interactively-p 'any)
      (message "%d tavole hung%s" (length hung)
               (if refused
                   (concat "; not hung: "
                           (mapconcat (lambda (r) (format "%s (%s)" (file-name-nondirectory (car r)) (cdr r)))
                                      scalpello-tavole-refused "; "))
                 "")))
    hung))

;;;; Opening

(defun scalpello-tavole--remembered-file ()
  (if (fboundp 'scalpello-state)
      (scalpello-state "tavole.eld")
    (locate-user-emacs-file "scalpello-tavole.eld")))

(defun scalpello-tavole--remembered ()
  (let ((file (scalpello-tavole--remembered-file)))
    (and (file-readable-p file)
         (with-temp-buffer (insert-file-contents file) (ignore-errors (read (current-buffer)))))))

(defun scalpello-tavole--remember (name root dir)
  (let* ((all (scalpello-tavole--remembered))
         (own (assoc name all)))
    (if own (setf (alist-get root (cdr own) nil nil #'equal) dir)
      (push (list name (cons root dir)) all))
    (with-temp-file (scalpello-tavole--remembered-file)
      (let ((print-length nil)) (prin1 all (current-buffer))))))

(defun scalpello-tavole--roots (name needs)
  "The directory of each root NEEDS declares: chosen once, by a person."
  (cl-loop for need in needs
           when (eq (car need) 'root)
           collect (let* ((root (nth 1 need)) (what (nth 2 need))
                          (dir (or (alist-get root (alist-get name scalpello-tavole-roots nil nil #'equal) nil nil #'equal)
                                   (alist-get root (alist-get name (scalpello-tavole--remembered) nil nil #'equal) nil nil #'equal)
                                   (let ((d (read-directory-name (format "%s needs %s: " name what))))
                                     (scalpello-tavole--remember name root d)
                                     d))))
                     (cons root (expand-file-name dir)))))

(defun scalpello-tavole--given (name needs)
  "What the person chose for the tavola NAME, as a function from a name to a datum.
For each site, command and setting NEEDS declares: what
`scalpello-tavole-settings' says, or what was remembered, or its default."
  (let ((values
         (cl-loop for need in needs
                  when (memq (car need) '(site command setting))
                  collect (let* ((n (nth 1 need))
                                 (default (nth 3 need))
                                 (configured (assoc n (alist-get name scalpello-tavole-settings nil nil #'equal)))
                                 (remembered (assoc n (alist-get name (scalpello-tavole--remembered) nil nil #'equal))))
                            (cons n (cond (configured (cdr configured))
                                          (remembered (cdr remembered))
                                          ((eq (car need) 'setting) (scalpello-plan-lisp default))
                                          (t default)))))))
    (lambda (n) (scalpello-plan-datum (cdr (assoc n values))))))

(defun scalpello-tavola-set (name setting value)
  "Choose VALUE for SETTING of the tavola NAME, and remember it.
A site is a URL, a command a line, a root a directory, a setting Lisp data."
  (interactive
   (let* ((name (completing-read "Tavola: " (mapcar #'car scalpello-tavole) nil t))
          (needs (scalpello-affresco-tavola-Tavola.needs (cdr (assoc name scalpello-tavole))))
          (named (cl-loop for n in needs when (memq (car n) '(root site command setting))
                          collect (cons (nth 1 n) n)))
          (setting (completing-read (format "%s: what to choose? " name) named nil t))
          (need (cdr (assoc setting named))))
     (list name setting
           (pcase (car need)
             ('root (expand-file-name (read-directory-name (format "%s: %s? " setting (nth 2 need)))))
             ('setting (read--expression (format "%s (Lisp data): " (nth 2 need))
                                         (prin1-to-string (scalpello-plan-lisp (nth 3 need)))))
             (_ (read-string (format "%s: " (nth 2 need)) (nth 3 need)))))))
  (scalpello-tavole--remember name setting value))

(defun scalpello-tavola-open (name &optional another)
  "Open the tavola NAME, hung on C-z SPC; return its buffer.
With ANOTHER, in a buffer of its own, even if it is open already."
  (interactive (list (completing-read "Tavola: " (mapcar #'car scalpello-tavole) nil t)))
  (let* ((tavola (or (cdr (assoc name scalpello-tavole)) (user-error "No tavola %s is hung" name)))
         (needs (scalpello-affresco-tavola-Tavola.needs tavola))
         (given (scalpello-tavole--given name needs)))
    (scalpello-app-start (if another (generate-new-buffer-name (format "*%s*" name)) (format "*%s*" name))
                         (funcall (scalpello-affresco-tavola-Tavola.app tavola) given)
                         nil nil
                         (scalpello-tavole--roots name needs)
                         tavola given)))

(defun scalpello-tavole--open-for (name argument give refuse)
  "Open the tavola NAME for another, with ARGUMENT; GIVE what it finishes with.
It opens in a buffer of its own, where a person sees it; ARGUMENT arrives as
the event opened.  REFUSE if no tavola NAME is hung, or it is closed before
it finishes."
  (if (not (assoc name scalpello-tavole))
      (funcall refuse (format "no tavola %s is hung" name))
    (let ((buffer (scalpello-tavola-open name t)))
      (with-current-buffer buffer (setq scalpello-app--on-finish (cons give refuse)))
      (scalpello-app--deliver buffer "opened" argument))))

(setq scalpello-app-open-function #'scalpello-tavole--open-for)

(defun scalpello-tavole-for-agents ()
  "The tavole an agent may open, as `scalpello-mcp-apps' lists applications."
  (cl-loop for (name . tavola) in scalpello-tavole
           when (scalpello-affresco-tavola-declared-agent? (scalpello-affresco-tavola-Tavola.needs tavola))
           collect (let ((name name))
                     (cons name (cons (scalpello-affresco-tavola-Tavola.says tavola)
                                      (lambda () (scalpello-tavola-open name)))))))

;;;; Writing one

(defun scalpello-tavola-new (name key)
  "Start a tavola NAME on C-z SPC KEY.
It goes in the last of `scalpello-tavole-directories'.
It starts as the tavola of the notes, under another name: a whole one,
that checks and works, to change."
  (interactive "sName of the tavola (one word): \nsIts key, after C-z SPC: ")
  (unless (string-match-p "\\`[a-z][a-z0-9-]*\\'" name) (user-error "One word: a-z, 0-9, -"))
  (let* ((dir (expand-file-name name (car (last scalpello-tavole-directories))))
         (file (expand-file-name "tavola.bot" dir)))
    (when (file-exists-p file) (user-error "%s is there already" file))
    (make-directory dir t)
    (with-temp-file file
      (insert-file-contents (expand-file-name "tavole/notes/tavola.bot" scalpello-tavole--scalpello))
      (goto-char (point-min))
      (when (re-search-forward "^(define tavola\n  (tavola-of \"notes\" \\(\"[^\"]*\"\\) \"n\"" nil t)
        (replace-match (format "(define tavola\n  (tavola-of %S \\1 %S" name key) t)))
    (find-file file)))

(defun scalpello-tavola-try ()
  "In a tavola's module: hang the tavole again, and open this one."
  (interactive)
  (save-buffer)
  (scalpello-tavole-hang)
  (let* ((dir (directory-file-name (file-name-directory (buffer-file-name))))
         (name (car (cl-find-if (lambda (e) (file-equal-p (cdr e) dir)) scalpello-tavole--where))))
    (if name
        (scalpello-tavola-open name)
      (user-error "Not hung: %s" (or (cdr (cl-find-if (lambda (r) (file-equal-p (car r) dir)) scalpello-tavole-refused))
                                     "it is not in `scalpello-tavole-directories'")))))

(with-eval-after-load 'bottega
  (keymap-set bottega-mode-map "C-c C-c" #'scalpello-tavola-try))

(provide 'scalpello-tavole)
;;; scalpello-tavole.el ends here
