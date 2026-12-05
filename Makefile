# Comandi per chi lavora sul repository senza Nix. Con Nix: `nix flake check`.

EMACS  ?= emacs
RACKET ?= racket
RACO   ?= raco
# Ocra, se bottega è clonata accanto: il sito prende i suoi colori; senza, esce con lo stile di Scribble.
OCRA   ?= ../bottega/ocra/main.rkt
# bottega, per compilare i cuori scritti in bottega (cuore/*.rkt) in Emacs Lisp.
BOTTEGA ?= ../bottega

CUORI    = lisp/scalpello-arpione-cuore.el lisp/scalpello-emacs-posizione.el lisp/scalpello-emacs-buffer.el \
           lisp/scalpello-emacs-tasti.el lisp/scalpello-emacs-azione.el
LIBRERIE = $(CUORI) lisp/scalpello-emacs.el lisp/scalpello-arpione.el lisp/scalpello-tmux.el lisp/scalpello-ocra.el lisp/scalpello-banco.el

.PHONY: test test-lisp test-go compila sito logo ocra cuore pulisci

test: test-lisp test-go

test-lisp:
	$(EMACS) --batch -Q -L lisp -l test/scalpello-test.el -f ert-run-tests-batch-and-exit

test-go:
	go vet ./...
	go test ./...

# Solo le librerie di casa: gli altri moduli vogliono i pacchetti esterni.
compila:
	$(EMACS) --batch -Q -L lisp --eval '(setq byte-compile-error-on-warn t)' \
	  -f batch-byte-compile $(LIBRERIE)
	rm -f lisp/*.elc

# Il sito; ogni esempio di Emacs Lisp viene valutato mentre si costruisce.
sito:
	mkdir -p _build
	if [ -f $(OCRA) ]; then $(RACKET) $(OCRA) css > _build/ocra.css; else : > _build/ocra.css; fi
	$(RACO) scribble --htmls ++style _build/ocra.css ++style doc/stile.css \
	  --dest _build doc/scalpello.scrbl
	@echo "Apri _build/scalpello/index.html"

logo:
	$(RACKET) tools/logo.rkt > logo.svg
	$(RACKET) tools/logo.rkt pagina > doc/logo.svg

ocra:
	$(RACKET) tools/ocra-emacs.rkt $(OCRA) > lisp/scalpello-ocra-colori.eld

# Ogni modulo in bottega: il kernel ne controlla le prove, poi diventa Emacs Lisp.
#   cuore/arpione.rkt  → lisp/scalpello-arpione-cuore.el
#   emacs/NOME.rkt     → lisp/scalpello-emacs-NOME.el   (l'SDK: Emacs modellato in bottega)
BOTTEGA_RACKET = PLTCOLLECTS="$(abspath $(BOTTEGA)):" $(RACKET) -l bottega/elisp --
cuore:
	$(BOTTEGA_RACKET) cuore/arpione.rkt scalpello-arpione-cuore > lisp/scalpello-arpione-cuore.el
	for m in posizione buffer tasti azione; do \
	  $(BOTTEGA_RACKET) emacs/$$m.rkt scalpello-emacs-$$m > lisp/scalpello-emacs-$$m.el || exit 1; \
	done

pulisci:
	rm -rf _build lisp/*.elc result
