;;; scalpello-ocra.el --- I colori di Ocra come tema di Emacs  -*- lexical-binding: t; -*-

;;; Commentary:
;; Ocra è il sistema visivo di avit-io: vive in bottega (ocra/main.rkt) e
;; da lì escono i colori per il sito, Neovim, tmux, i terminali.  Questo
;; modulo ne fa due temi di Emacs: `ocra' (chiaro) e `ocra-scura'.
;;
;; L'idea di Ocra è che il codice si colora secondo che cosa ne fa il
;; valutatore, non secondo il tipo di parola: un valore (stringa, numero,
;; dato citato) è terra verde, ciò che viene applicato è blu di Prussia, le
;; forme speciali e le macro sono inchiostro in grassetto, le parentesi
;; sono attenuate.  È il punto di vista di eval/apply, quello di garzoncello.
;;
;; Per chi comincia — che cosa si impara leggendo questo file:
;;
;; - Una «face» è il modo in cui Emacs disegna un pezzo di testo: colore,
;;   sfondo, grassetto.  Ogni cosa a schermo ha la sua: `default' per il
;;   testo normale, `font-lock-string-face' per le stringhe, `region' per
;;   la selezione.  M-x describe-face ti dice tutto di una face.
;; - Un tema è un insieme di impostazioni di face con un nome.  Si accende
;;   con `enable-theme' e si spegne con `disable-theme'.
;; - Qui i colori non sono scritti nel codice: si leggono da un file di
;;   dati (scalpello-ocra-colori.eld) con `read'.  In Lisp un file di dati
;;   e un file di codice hanno la stessa forma: liste.  È il «codice è
;;   dato» del capitolo 6 di garzoncello, visto dall'altra parte.
;; - La tabella `scalpello-ocra-facce' è a sua volta un dato, e una
;;   funzione la traduce in ciò che Emacs vuole.  Per cambiare un colore si
;;   cambia una riga della tabella, non il codice.
;;
;; Libreria: caricarla definisce funzioni e basta; i temi nascono quando
;; chiami `scalpello-ocra-attiva'.

;;; Code:

;;;; I colori: un file di dati accanto a questo

(defconst scalpello-ocra--cartella
  ;; `load-file-name' è il file che Emacs sta caricando in questo momento:
  ;; cioè questo.  Così troviamo i dati accanto al codice, ovunque sia.
  (file-name-directory (or load-file-name buffer-file-name))
  "Cartella di questo modulo.")

(defun scalpello-ocra-leggi (&optional file)
  "Legge la tavolozza di Ocra da FILE e restituisce una lista.
Ogni elemento è (NOME CHIARO SCURO), per esempio (ink \"#15130f\" \"#efe0b4\")."
  (with-temp-buffer
    ;; Un buffer temporaneo: si riempie col file, si legge, sparisce.
    (insert-file-contents
     (or file (expand-file-name "scalpello-ocra-colori.eld" scalpello-ocra--cartella)))
    ;; `read' trasforma il testo in una lista Lisp: lo stesso lettore che
    ;; Emacs usa per il codice.
    (read (current-buffer))))

(defvar scalpello-ocra-colori nil
  "La tavolozza di Ocra, letta la prima volta che serve.")

(defun scalpello-ocra-colore (nome variante)
  "Il colore NOME di Ocra nella VARIANTE `chiara' o `scura'."
  (unless scalpello-ocra-colori
    (setq scalpello-ocra-colori (scalpello-ocra-leggi)))
  ;; `assq' cerca in una lista di liste quella che comincia con NOME.
  (let ((riga (assq nome scalpello-ocra-colori)))
    (unless riga
      (error "Ocra non ha un colore `%s'" nome))
    ;; (NOME CHIARO SCURO): `nth' 1 è il chiaro, `nth' 2 lo scuro.
    (nth (if (eq variante 'chiara) 1 2) riga)))

;;;; Quale ruolo colora quale face

(defconst scalpello-ocra-facce
  ;; (FACE TESTO SFONDO STILI...)
  ;; TESTO e SFONDO sono nomi di Ocra, oppure nil per «lascia com'è».
  ;; Gli STILI sono parole: grassetto, corsivo, sottolineato,
  ;; oppure (onda COLORE) per la sottolineatura ondulata degli errori.
  '(;; La pagina
    (default                         ink            surface)
    (cursor                          nil            primary)
    (region                          ink            selection)
    (secondary-selection             nil            surface-sunken)
    (highlight                       nil            surface-raised)
    (hl-line                         nil            surface-raised)
    (shadow                          ink-muted      nil)
    (fringe                          ink-muted      surface)
    (vertical-border                 syn-paren      nil)
    (line-number                     syn-paren      surface)
    (line-number-current-line        ink            surface      grassetto)
    (fill-column-indicator           syn-paren      nil)
    (trailing-whitespace             nil            cinabro)
    (link                            syn-apply      nil          sottolineato)
    (minibuffer-prompt               syn-keyword    nil          grassetto)
    (header-line                     ink            surface-lead)
    (mode-line                       ink            surface-raised)
    (mode-line-active                ink            surface-raised)
    (mode-line-inactive              ink-muted      surface)
    (mode-line-buffer-id             ink            nil          grassetto)
    ;; Esiti: sempre accompagnati da una parola, mai solo dal colore
    (error                           cinabro        nil          grassetto)
    (warning                         syn-special    nil          grassetto)
    (success                         terraverde     nil          grassetto)
    ;; Cercare: un campo verde pallido, così ricerca e selezione non si confondono
    (isearch                         on-primary     primary      grassetto)
    (lazy-highlight                  ink            search)
    (match                           ink            search)
    (show-paren-match                ink            surface-sunken grassetto)
    (show-paren-mismatch             on-primary     cinabro      grassetto)
    ;; Il codice, secondo eval/apply
    (font-lock-comment-face          syn-comment    nil          corsivo)
    (font-lock-comment-delimiter-face syn-comment   nil          corsivo)
    (font-lock-doc-face              syn-comment    nil          corsivo)
    (font-lock-string-face           syn-value      nil)
    (font-lock-constant-face         syn-value      nil)
    (font-lock-number-face           syn-value      nil)
    (font-lock-keyword-face          syn-keyword    nil          grassetto)
    (font-lock-builtin-face          syn-keyword    nil          grassetto)
    (font-lock-function-name-face    syn-apply      nil          grassetto)
    (font-lock-function-call-face    syn-apply      nil)
    (font-lock-variable-name-face    ink            nil          grassetto)
    (font-lock-variable-use-face     ink            nil)
    (font-lock-property-name-face    syn-member     nil)
    (font-lock-property-use-face     syn-member     nil)
    (font-lock-type-face             syn-type       nil          corsivo)
    (font-lock-warning-face          syn-special    nil          grassetto)
    (font-lock-preprocessor-face     syn-special    nil)
    (font-lock-escape-face           syn-special    nil)
    (font-lock-negation-char-face    syn-special    nil)
    (font-lock-bracket-face          syn-paren      nil)
    (font-lock-delimiter-face        syn-paren      nil)
    (font-lock-punctuation-face      syn-paren      nil)
    ;; Completamento (il posto di Telescope)
    (completions-common-part         syn-apply      nil          grassetto)
    (completions-first-difference    syn-special    nil          grassetto)
    (vertico-current                 on-primary     primary)
    (orderless-match-face-0          syn-apply      nil          grassetto)
    (orderless-match-face-1          syn-type       nil          grassetto)
    (orderless-match-face-2          syn-special    nil          grassetto)
    (orderless-match-face-3          terraverde     nil          grassetto)
    (marginalia-documentation        ink-muted      nil          corsivo)
    (which-key-key-face              syn-apply      nil          grassetto)
    ;; Diagnostica, differenze, git
    (flymake-error                   nil            nil          (onda cinabro))
    (flymake-warning                 nil            nil          (onda syn-special))
    (flymake-note                    nil            nil          (onda ink-muted))
    (eglot-highlight-symbol-face     nil            surface-sunken grassetto)
    (diff-added                      terraverde     nil)
    (diff-removed                    cinabro        nil)
    (diff-changed                    syn-special    nil)
    (magit-section-highlight         nil            surface-raised)
    (dired-directory                 ink            nil          grassetto))
  "Per ogni face di Emacs, i ruoli di Ocra che la colorano.
È la stessa tabella che Ocra tiene per Neovim (nvim-groups), con i nomi
delle face di Emacs.")

;;;; Dalla tabella alle specifiche di Emacs

(defun scalpello-ocra--attributi (riga variante)
  "Traduce una RIGA della tabella in attributi di face per VARIANTE.
Restituisce una plist, per esempio (:foreground \"#15130f\" :weight bold)."
  ;; `pcase-let' smonta la riga nei suoi pezzi, come un `match' di Racket:
  ;; il primo elemento lo ignoriamo (_), poi testo, sfondo e il resto.
  (pcase-let ((`(,_ ,testo ,sfondo . ,stili) riga))
    (let ((colore (lambda (nome) (scalpello-ocra-colore nome variante))))
      ;; `append' incolla le liste; un pezzo nil sparisce.
      (append
       (and testo  (list :foreground (funcall colore testo)))
       (and sfondo (list :background (funcall colore sfondo)))
       ;; `mapcan' applica la funzione a ogni stile e incolla i risultati.
       (mapcan (lambda (stile)
                 (pcase stile
                   ('grassetto    (list :weight 'bold))
                   ('corsivo      (list :slant 'italic))
                   ('sottolineato (list :underline t))
                   (`(onda ,nome) (list :underline
                                        (list :style 'wave
                                              :color (funcall colore nome))))
                   (_ (error "Stile sconosciuto: %S" stile))))
               stili)))))

(defun scalpello-ocra-specifiche (variante)
  "Tutte le specifiche di face del tema nella VARIANTE `chiara' o `scura'.
Il risultato è nella forma che vuole `custom-theme-set-faces':
\((FACE ((t ATTRIBUTI))) ...)."
  (mapcar (lambda (riga)
            ;; Il backquote (`) costruisce una lista con dei buchi;
            ;; ,x riempie un buco con il valore di x.
            `(,(car riga) ((t ,@(scalpello-ocra--attributi riga variante)))))
          scalpello-ocra-facce))

;;;; I due temi

(defconst scalpello-ocra-temi
  '((chiara . ocra) (scura . ocra-scura))
  "Variante → nome del tema, come li chiama Ocra.")

(defun scalpello-ocra--definisci (variante)
  "Crea (o ricrea) il tema della VARIANTE e restituisce il suo nome."
  (let ((tema (alist-get variante scalpello-ocra-temi)))
    ;; Queste tre chiamate sono ciò che la macro `deftheme' fa per noi
    ;; quando il nome è scritto nel codice; qui il nome è un valore.
    (custom-declare-theme tema (custom-make-theme-feature tema)
                          (format "Ocra %s, da bottega/ocra." variante))
    ;; `apply' chiama la funzione con gli elementi della lista come
    ;; argomenti: (f tema s1 s2 ...) invece di (f tema (s1 s2 ...)).
    (apply #'custom-theme-set-faces tema (scalpello-ocra-specifiche variante))
    (provide-theme tema)
    tema))

(defvar scalpello-ocra-variante nil
  "La variante accesa: `chiara', `scura' o nil.")

;;;###autoload
(defun scalpello-ocra-attiva (variante)
  "Accende il tema Ocra nella VARIANTE `chiara' o `scura'.
Spegne prima gli altri temi, perché i temi in Emacs si sommano."
  (interactive
   (list (intern (completing-read "Ocra: " '("scura" "chiara") nil t))))
  (mapc #'disable-theme custom-enabled-themes)
  (enable-theme (scalpello-ocra--definisci variante))
  (setq scalpello-ocra-variante variante))

;;;###autoload
(defun scalpello-ocra-alterna ()
  "Passa da Ocra scura a Ocra chiara e viceversa."
  (interactive)
  (scalpello-ocra-attiva (if (eq scalpello-ocra-variante 'scura) 'chiara 'scura)))

(provide 'scalpello-ocra)
;;; scalpello-ocra.el ends here
