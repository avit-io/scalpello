;;; publish.el --- the site, in org: a pilot on one page  -*- lexical-binding: t; -*-

;;; Commentary:
;; The decisions (decisioni.org) exported to HTML by Emacs, in Ocra's colours:
;;
;;   emacs --batch -Q -L $BOTTEGA/lisp -l doc-org/publish.el -f scalpello-site-publish
;;
;; What Scribble gave with functions is here in three pieces, and the build stops, with the
;; line, when one does not hold:
;;
;;   - a decision is a heading «Dn — title» with :CUSTOM_ID: Dn and :STATO:, its context,
;;     and the three items «La scelta», «Le strade lasciate», «Che cosa costa»; the numbers
;;     follow one another;
;;   - [[sez:TAG]] is a reference: to a decision of the page, or to a section of the rest
;;     of the site (still Scribble); a tag nobody has is an error;
;;   - {{{key(C-g)}}} is a key.

;;; Code:

(require 'ox-html)
(require 'subr-x)
(require 'cl-lib)
(require 'bottega-ocra)

(defconst scalpello-site--dir (file-name-directory (or load-file-name buffer-file-name)))

(defconst scalpello-site-statuses '("accettata" "provvisoria" "presa")
  "What a decision may be.")

(defconst scalpello-site-items '("La scelta" "Le strade lasciate" "Che cosa costa")
  "The items of a decision, in this order.")

;; The sections of the rest of the site, while it is Scribble: their titles, and where they are.
(defconst scalpello-site-elsewhere
  '(("agente" "Un agente, dalla stessa gabbia" "../scalpello/applicazione.html#(part._agente)")
    ("cammino" "Cammino" "../scalpello/cammino.html")
    ("dimostrare" "Che cosa si dimostra, e che cosa no" "../scalpello/principi.html#(part._dimostrare)")
    ("leggere" "Leggere Scalpello" "../scalpello/leggere.html")
    ("piano" "Il piano" "../scalpello/architettura.html#(part._piano)")))

;;;; Decisions: checked, then given their status line

(defun scalpello-site--fail (format-string &rest arguments)
  "Stop the build, at the current line of the page."
  (error "decisioni.org:%d: %s" (line-number-at-pos) (apply #'format format-string arguments)))

(defun scalpello-site--decisions (_backend)
  "Check every decision of the buffer; then write its status under its title.
Everything is checked before anything is written, so that a line number
is the line of the page."
  (scalpello-site--each-decision #'scalpello-site--check)
  (scalpello-site--each-decision #'scalpello-site--status))

(defun scalpello-site--each-decision (f)
  "Call F on each decision heading, with its tag and its number, from the last."
  (goto-char (point-max))
  (while (re-search-backward "^\\* \\(D\\([0-9]+\\)\\) — \\(.+\\)$" nil t)
    (save-excursion (funcall f (match-string 1) (string-to-number (match-string 2))))))

(defun scalpello-site--status (_tag _n)
  "Write the status of the decision at point under its title, with its class."
  (let ((status (org-entry-get (point) "STATO")))
    (org-end-of-meta-data)
    (insert (format "#+attr_html: :class stato stato-%s\n/Decisione %s./\n\n" status status))))

(defun scalpello-site--check (tag n)
  "The decision TAG, number N, at point, as a decision must be."
  (let ((before (save-excursion
                  (and (re-search-backward "^\\* D\\([0-9]+\\) — " nil t)
                       (string-to-number (match-string 1))))))
    (unless (= n (if before (1+ before) 1))
      (scalpello-site--fail "D%d comes where D%d was expected" n (if before (1+ before) 1))))
  (let ((id (org-entry-get (point) "CUSTOM_ID"))
        (status (org-entry-get (point) "STATO"))
        (end (save-excursion (or (outline-next-heading) (point-max)))))
    (unless (equal id tag) (scalpello-site--fail "%s: its CUSTOM_ID is %s" tag id))
    (unless (member status scalpello-site-statuses)
      (scalpello-site--fail "%s: STATO is %s, not one of %s"
                            tag status (string-join scalpello-site-statuses ", ")))
    (let ((found (save-excursion
                   (cl-loop while (re-search-forward "^- \\([^:\n]+\\) :: " end t)
                            collect (match-string 1)))))
      (unless (equal found scalpello-site-items)
        (scalpello-site--fail "%s: the items are %S, not %S" tag found scalpello-site-items)))))

(defun scalpello-site--decision-class (text backend _info)
  "Each decision in a <div class=\"decisione\">."
  (when (and (org-export-derived-backend-p backend 'html)
             (string-match-p "id=\"D[0-9]+\"" text))
    (concat "<div class=\"decisione\">" text "</div>")))

;;;; References

(defun scalpello-site--tags ()
  "The decisions of the page being exported: alist TAG → title."
  (save-excursion
    (goto-char (point-min))
    (cl-loop while (re-search-forward "^\\* \\(\\(D[0-9]+\\) — .+\\)$" nil t)
             collect (cons (match-string 2) (match-string 1)))))

(defvar scalpello-site--here nil "The decisions of the page being exported: TAG → title.")

(defun scalpello-site--references (_backend)
  "Every [[sez:TAG]] leads somewhere, or the build stops at it."
  (setq scalpello-site--here (scalpello-site--tags))
  (goto-char (point-min))
  (while (re-search-forward "\\[\\[sez:\\([^]]+\\)\\]\\]" nil t)
    (let ((tag (match-string 1)))
      (unless (or (assoc tag scalpello-site--here) (assoc tag scalpello-site-elsewhere))
        (scalpello-site--fail "no section is called «%s»" tag)))))

(org-link-set-parameters
 "sez"
 :export (lambda (tag description backend _info)
           (let* ((here (assoc tag scalpello-site--here))
                  (there (assoc tag scalpello-site-elsewhere))
                  (where (if here (concat "#" tag) (nth 2 there)))
                  (text (or description (if here (cdr here) (nth 1 there)))))
             (if (org-export-derived-backend-p backend 'html)
                 (format "<a href=\"%s\">%s</a>" (url-encode-url where) text)
               text))))

;;;; Publishing

(defun scalpello-site-publish ()
  "Export the pages of doc-org/ into _build/org, with Ocra's stylesheet."
  (let* ((out (expand-file-name "../_build/org/" scalpello-site--dir))
         (org-export-before-processing-functions
          (list #'scalpello-site--references #'scalpello-site--decisions))
         (org-export-filter-headline-functions (list #'scalpello-site--decision-class))
         (org-html-head-include-default-style nil)
         (org-html-head-include-scripts nil)
         (org-html-validation-link nil)
         (org-html-doctype "html5")
         (org-html-html5-fancy t)
         (coding-system-for-write 'utf-8-unix))
    (make-directory out t)
    (with-temp-file (expand-file-name "ocra.css" out) (insert (bottega-ocra-css)))
    (copy-file (expand-file-name "style.css" scalpello-site--dir) out t)
    (dolist (page (directory-files scalpello-site--dir t "\\.org\\'"))
      (with-current-buffer (find-file-noselect page)
        (org-export-to-file 'html (expand-file-name (concat (file-name-base page) ".html") out))
        (message "%s → %s" (file-name-nondirectory page) out)))))

(provide 'publish)
;;; publish.el ends here
