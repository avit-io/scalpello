# Commands for working on the repository without Nix. With Nix: `nix flake check`.

EMACS  ?= emacs
RACKET ?= racket
RACO   ?= raco
# Ocra, if bottega is cloned alongside: the site takes its colours; without it, Scribble's style.
OCRA   ?= ../bottega/ocra/main.rkt
# bottega, to compile the modules written in it (sdk/*.rkt, core/*.rkt) to Emacs Lisp.
BOTTEGA ?= ../bottega

# The modules written in bottega and compiled: not to be touched by hand (make core).
SDK       = position command fake-buffer keys app boundary layout remote session
ON_TOP    = harpoon commands jira stacks stacks-view limes
COMPILED  = $(foreach m,$(SDK),lisp/scalpello-sdk-$(m).el) $(foreach m,$(ON_TOP),lisp/scalpello-$(m)-core.el)
LIBRARIES = $(COMPILED) lisp/scalpello-sdk.el lisp/scalpello-commands.el lisp/scalpello-app.el \
            lisp/scalpello-jira.el lisp/scalpello-stacks.el lisp/scalpello-limes.el lisp/scalpello-harpoon.el \
            lisp/scalpello-tmux.el lisp/scalpello-ocra.el lisp/scalpello-bench.el

.PHONY: test test-lisp test-go compile site logo ocra core roundtrip clean

test: test-lisp test-go

test-lisp:
	$(EMACS) --batch -Q -L lisp -L roundtrip -l test/scalpello-test.el -f ert-run-tests-batch-and-exit

test-go:
	go vet ./...
	go test ./...

# The house libraries only: the other modules want the external packages.
compile:
	$(EMACS) --batch -Q -L lisp --eval '(setq byte-compile-error-on-warn t)' \
	  -f batch-byte-compile $(LIBRARIES)
	rm -f lisp/*.elc

# The site; every Emacs Lisp example is evaluated while it is built.
site:
	mkdir -p _build
	if [ -f $(OCRA) ]; then $(RACKET) $(OCRA) css > _build/ocra.css; else : > _build/ocra.css; fi
	$(RACO) scribble --htmls ++style _build/ocra.css ++style doc/style.css \
	  --dest _build doc/scalpello.scrbl
	@echo "Open _build/scalpello/index.html"

logo:
	$(RACKET) tools/logo.rkt > logo.svg
	$(RACKET) tools/logo.rkt page > doc/logo.svg

ocra:
	$(RACKET) tools/ocra-emacs.rkt $(OCRA) > lisp/scalpello-ocra-colors.eld

# Every module in bottega: the kernel checks its proofs, then it becomes Emacs Lisp.
#   sdk/NAME.rkt   → lisp/scalpello-sdk-NAME.el    the SDK
#   core/NAME.rkt  → lisp/scalpello-NAME-core.el   what Scalpello writes on top of it
BOTTEGA_RACKET = PLTCOLLECTS="$(abspath $(BOTTEGA)):" $(RACKET) -l bottega/elisp --
core:
	for m in $(SDK); do \
	  $(BOTTEGA_RACKET) sdk/$$m.rkt scalpello-sdk-$$m > lisp/scalpello-sdk-$$m.el || exit 1; \
	done
	for m in $(ON_TOP); do \
	  $(BOTTEGA_RACKET) core/$$m.rkt scalpello-$$m-core > lisp/scalpello-$$m-core.el || exit 1; \
	done

# On real clusters, made by kind (needs docker): the stacks loop, and Limes at a real edge.
# On pretend clusters and with a pretend Prometheus they run in make test.
roundtrip:
	sh roundtrip/roundtrip.sh
	sh roundtrip/limes.sh

clean:
	rm -rf _build lisp/*.elc result
