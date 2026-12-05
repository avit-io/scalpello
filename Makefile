# Comandi per chi lavora sul repository senza Nix. Con Nix: `nix flake check`.

EMACS  ?= emacs
RACKET ?= racket
RACO   ?= raco
# Ocra, se bottega è clonata accanto: il sito prende i suoi colori; senza, esce con lo stile di Scribble.
OCRA   ?= ../bottega/ocra/main.rkt
# bottega, per compilare i cuori scritti in bottega (cuore/*.rkt) in Emacs Lisp.
BOTTEGA ?= ../bottega

# I moduli scritti in bottega e compilati: non si toccano a mano (make cuore).
SDK      = posizione comando prova tasti app sessione
SOPRA    = arpione comandi jira opere
CUORI    = $(foreach m,$(SDK),lisp/scalpello-emacs-$(m).el) $(foreach m,$(SOPRA),lisp/scalpello-$(m)-cuore.el)
LIBRERIE = $(CUORI) lisp/scalpello-emacs.el lisp/scalpello-comandi.el lisp/scalpello-app.el \
           lisp/scalpello-jira.el lisp/scalpello-opere.el lisp/scalpello-arpione.el lisp/scalpello-tmux.el \
           lisp/scalpello-ocra.el lisp/scalpello-banco.el

.PHONY: test test-lisp test-go compila sito logo ocra cuore giro pulisci

test: test-lisp test-go

test-lisp:
	$(EMACS) --batch -Q -L lisp -L giro -l test/scalpello-test.el -f ert-run-tests-batch-and-exit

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
#   emacs/NOME.rkt  → lisp/scalpello-emacs-NOME.el   l'SDK
#   cuore/NOME.rkt  → lisp/scalpello-NOME-cuore.el   ciò che Scalpello ci scrive sopra
BOTTEGA_RACKET = PLTCOLLECTS="$(abspath $(BOTTEGA)):" $(RACKET) -l bottega/elisp --
cuore:
	for m in $(SDK); do \
	  $(BOTTEGA_RACKET) emacs/$$m.rkt scalpello-emacs-$$m > lisp/scalpello-emacs-$$m.el || exit 1; \
	done
	for m in $(SOPRA); do \
	  $(BOTTEGA_RACKET) cuore/$$m.rkt scalpello-$$m-cuore > lisp/scalpello-$$m-cuore.el || exit 1; \
	done

# The whole loop on two kind clusters (needs docker). On pretend clusters it runs in make test.
giro:
	sh giro/giro.sh

pulisci:
	rm -rf _build lisp/*.elc result
