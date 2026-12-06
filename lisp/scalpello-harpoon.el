;;; scalpello-harpoon.el --- A few files, immediate jumps  -*- lexical-binding: t; -*-

;;; Commentary:
;; The idea of harpoon, written from scratch in Emacs Lisp.  Each project
;; keeps a short, ordered list of files; each one has a key.
;;
;; - `scalpello-harpoon-add'     appends the current file
;; - `scalpello-harpoon-menu'    opens the list as editable text: reorder
;;                               or delete lines, then C-c C-c
;; - `scalpello-harpoon-go-1'..4 jump to the file in that slot
;;
;; A library: loading it changes nothing; it depends only on Emacs and on
;; its core.  The lists live in a `lisp-data' file you can read by hand.
;;
;; The core -- what adding a file means, where a file sits -- is not
;; written here: it is in core/harpoon.bot, in bottega, together with the
;; theorems about it (for instance, that the harpoon never grows by more
;; than one slot).  bottega checks it and compiles it to
;; scalpello-harpoon-core.el; this file does the rest: opening files,
;; saving the lists, the menu.
;;
;; For beginners -- what reading this file teaches:
;;
;; - The state is an "alist", a list of pairs (KEY . VALUE):
;;   (("/projects/scalpello/" "init.el" "lisp/scalpello-harpoon.el") ...).
;;   `alist-get' reads a key; with `setf' one writes it.
;; - Saving means printing the list with `pp' (pretty print); loading
;;   means reading it back with `read'.  No format to invent: the format
;;   of the data is that of the code.
;; - `defvar-local' declares a variable with one value per buffer: the
;;   project root is computed once per buffer and remembered.
;; - The macro `scalpello-harpoon--define-jumps' writes nine functions
;;   for us.  A macro is a function that receives code and returns code:
;;   M-x pp-macroexpand-last-sexp after its call shows the nine `defun'
;;   forms it produces.
;; - `user-error' reports a user's mistake ("empty slot") without opening
;;   the debugger: it is a message, not a fault.

;;; Code:

(require 'project)
(require 'seq)
(require 'subr-x)
(require 'scalpello-harpoon-core)     ; compiled from core/harpoon.bot

(defgroup scalpello-harpoon nil
  "Quick jumps among a few files per project."
  :group 'convenience
  :prefix "scalpello-harpoon-")

(defcustom scalpello-harpoon-file
  (expand-file-name "harpoon.eld"
                    (if (boundp 'scalpello-state-dir)
                        scalpello-state-dir
                      user-emacs-directory))
  "File where the lists are kept, one per project."
  :type 'file)

(defcustom scalpello-harpoon-root-function
  #'scalpello-harpoon--project-root
  "Function of no arguments returning the root of the project."
  :type 'function)

;;;; State

(defvar scalpello-harpoon--lists nil
  "Alist (ROOT . FILES...).  The FILES are relative to ROOT.")

(defvar scalpello-harpoon--loaded nil
  "Non-nil once `scalpello-harpoon-file' has been read.")

(defvar-local scalpello-harpoon--buffer-root nil
  "Root of the project, computed once per buffer.")

(defun scalpello-harpoon--project-root ()
  "Root of the current project, or the buffer's directory."
  (if-let ((project (project-current nil)))
      (project-root project)
    default-directory))

(defun scalpello-harpoon--root ()
  "Normalized root of the current buffer's project."
  (or scalpello-harpoon--buffer-root
      (setq scalpello-harpoon--buffer-root
            (file-name-as-directory
             (expand-file-name (funcall scalpello-harpoon-root-function))))))

(defun scalpello-harpoon--load ()
  "Read the lists from disk, once."
  (unless scalpello-harpoon--loaded
    (setq scalpello-harpoon--lists
          (when (file-readable-p scalpello-harpoon-file)
            (with-temp-buffer
              (insert-file-contents scalpello-harpoon-file)
              (ignore-errors (read (current-buffer))))))
    (setq scalpello-harpoon--loaded t)))

(defun scalpello-harpoon--save ()
  "Write the lists to disk."
  (make-directory (file-name-directory scalpello-harpoon-file) t)
  (let ((print-length nil)
        (print-level nil))
    (with-temp-file scalpello-harpoon-file
      (insert ";; -*- mode: lisp-data -*-\n;; Written by scalpello-harpoon.\n")
      (pp scalpello-harpoon--lists (current-buffer)))))

(defun scalpello-harpoon-list (&optional root)
  "Files of the harpoon for ROOT (default: the current project)."
  (scalpello-harpoon--load)
  (cdr (assoc (or root (scalpello-harpoon--root)) scalpello-harpoon--lists)))

(defun scalpello-harpoon--set (root files)
  "Replace the list of ROOT with FILES and save."
  (scalpello-harpoon--load)
  (setf (alist-get root scalpello-harpoon--lists nil 'remove #'equal) files)
  (scalpello-harpoon--save))

(defun scalpello-harpoon--current-file (root)
  "File of the current buffer, relative to ROOT, or nil."
  (when-let ((file (buffer-file-name (buffer-base-buffer))))
    (file-relative-name file root)))

;;;; Commands

;;;###autoload
(defun scalpello-harpoon-add ()
  "Append the current file to the project's harpoon."
  (interactive)
  (let* ((root (scalpello-harpoon--root))
         (file (or (scalpello-harpoon--current-file root)
                   (user-error "Harpoon: the buffer is not visiting a file")))
         (files (scalpello-harpoon-list root))
         ;; The decision belongs to the core, written and proved in bottega.
         (new (scalpello-harpoon-core-add file files)))
    (if (equal new files)
        (message "Harpoon: %s is already in slot %d"
                 file (car (scalpello-harpoon-core-slot file files)))
      (scalpello-harpoon--set root new)
      (message "Harpoon: %s → %d" file (length new)))))

;;;###autoload
(defun scalpello-harpoon-go (n)
  "Visit the file in slot N (from 1) of the project's harpoon."
  (interactive "p")
  (let* ((root (scalpello-harpoon--root))
         (file (nth (1- n) (scalpello-harpoon-list root))))
    (unless file
      (user-error "Harpoon: slot %d is empty" n))
    (find-file (expand-file-name file root))))

(defmacro scalpello-harpoon--define-jumps (count)
  "Define `scalpello-harpoon-go-1' ... `scalpello-harpoon-go-COUNT'."
  `(progn
     ,@(mapcar
        (lambda (i)
          `(defun ,(intern (format "scalpello-harpoon-go-%d" i)) ()
             ,(format "Visit the file in slot %d of the harpoon." i)
             (interactive)
             (scalpello-harpoon-go ,i)))
        (number-sequence 1 count))))

(scalpello-harpoon--define-jumps 9)

(defun scalpello-harpoon-indicator ()
  "Short text for the mode line: the buffer's slot in the harpoon."
  (when buffer-file-name
    (when-let* ((root (ignore-errors (scalpello-harpoon--root)))
                (file (scalpello-harpoon--current-file root))
                ;; The core answers (N) or nil: (just n) or nothing.
                (slot (car (scalpello-harpoon-core-slot
                            file (scalpello-harpoon-list root)))))
      (format "⚓%d" slot))))

;;;; Menu: the list as text

(defvar-local scalpello-harpoon--menu-root nil
  "Root of the project shown in the menu.")

(defvar-keymap scalpello-harpoon-menu-mode-map
  "C-c C-c" #'scalpello-harpoon-menu-confirm
  "C-c C-k" #'scalpello-harpoon-menu-cancel
  "RET"     #'scalpello-harpoon-menu-visit)

(define-derived-mode scalpello-harpoon-menu-mode text-mode "Harpoon"
  "One line per file: reorder or delete, then confirm.
\\{scalpello-harpoon-menu-mode-map}"
  (setq-local header-line-format
              (substitute-command-keys
               " Harpoon  \\[scalpello-harpoon-menu-confirm] save  \
\\[scalpello-harpoon-menu-cancel] cancel  \\[scalpello-harpoon-menu-visit] visit")))

;;;###autoload
(defun scalpello-harpoon-menu ()
  "Show the project's harpoon in an editable buffer."
  (interactive)
  (let ((root (scalpello-harpoon--root))
        (buffer (get-buffer-create "*harpoon*")))
    (with-current-buffer buffer
      (scalpello-harpoon-menu-mode)
      (setq scalpello-harpoon--menu-root root)
      (erase-buffer)
      (dolist (file (scalpello-harpoon-list root))
        (insert file "\n"))
      (goto-char (point-min))
      (set-buffer-modified-p nil))
    (pop-to-buffer buffer '((display-buffer-at-bottom)
                            (window-height . fit-window-to-buffer)))))

(defun scalpello-harpoon--menu-lines ()
  "Non-empty lines of the menu, trimmed and without duplicates."
  (delete-dups
   (seq-remove #'string-empty-p
               (mapcar #'string-trim
                       (split-string (buffer-string) "\n")))))

(defun scalpello-harpoon-menu-confirm ()
  "Save the list as it appears in the menu and close."
  (interactive)
  (scalpello-harpoon--set scalpello-harpoon--menu-root
                          (scalpello-harpoon--menu-lines))
  (set-buffer-modified-p nil)
  (quit-window t))

(defun scalpello-harpoon-menu-cancel ()
  "Close the menu without saving."
  (interactive)
  (quit-window t))

(defun scalpello-harpoon-menu-visit ()
  "Save the menu and visit the file of the current line."
  (interactive)
  (let ((file (string-trim (buffer-substring-no-properties
                            (line-beginning-position) (line-end-position))))
        (root scalpello-harpoon--menu-root))
    (when (string-empty-p file)
      (user-error "Harpoon: empty line"))
    (scalpello-harpoon-menu-confirm)
    (find-file (expand-file-name file root))))

(provide 'scalpello-harpoon)
;;; scalpello-harpoon.el ends here
