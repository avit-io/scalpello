# Commands for working on the repository without Nix. With Nix: `nix flake check`.

EMACS  ?= emacs
# Racket, for the site only (Scribble)
RACO   ?= raco
# bottega, which checks the modules written in it (sdk/, mestica/, affresco/, core/) and compiles
# them to Emacs Lisp, from Emacs Lisp: its lisp/ goes on the load-path. In nix develop it is the one
# of flake.lock; without Nix, a clone alongside, at the revision flake.lock names.
BOTTEGA ?= ../bottega
# Intonaco, which Scalpello starts from: the look, the search, tmux, the recipes, the keys on C-z.
# In nix develop it is the one of flake.lock; without Nix, a clone alongside.
INTONACO ?= ../intonaco

# The files that bring the modules written in bottega into Emacs Lisp, one line each
# (bottega-require): compiling them checks the modules (make core).
#   sdk/       what Emacs has to offer, as types
#   mestica/   what Emacs does not have, worked from that
#   affresco/  the shape of an application and of its page
#   core/      what Scalpello writes with them
SDK       = datum position command fake-buffer keys request
MESTICA   = boundary remote plan emacs maildir json decimal shell
AFFRESCO  = app layout session tavola parete
ON_TOP    = harpoon commands jira stacks stacks-git stacks-view limes mail banco disegno
COMPILED  = $(foreach m,$(SDK),lisp/scalpello-sdk-$(m).el) \
            $(foreach m,$(MESTICA),lisp/scalpello-mestica-$(m).el) \
            $(foreach m,$(AFFRESCO),lisp/scalpello-affresco-$(m).el) \
            $(foreach m,$(ON_TOP),lisp/scalpello-$(m)-core.el)
LIBRARIES = $(COMPILED) lisp/scalpello-sdk.el lisp/scalpello-commands.el lisp/scalpello-asking.el lisp/scalpello-plan.el lisp/scalpello-app.el \
            lisp/scalpello-mcp.el lisp/scalpello-harpoon.el lisp/scalpello-tavole.el lisp/scalpello-line.el lisp/scalpello-banco.el \
            lisp/scalpello-base.el

.PHONY: test test-lisp test-go compile site logo ocra core roundtrip clean

# bottega compiled: interpreted, its kernel would be many times slower. In nix develop it already is.
BOTTEGA_ELC = $(BOTTEGA)/lisp/bottega.elc
$(BOTTEGA_ELC): $(wildcard $(BOTTEGA)/lisp/bottega*.el)
	$(EMACS) --batch -Q -L $(BOTTEGA)/lisp -f batch-byte-compile $^

test: test-lisp test-go

test-lisp: $(BOTTEGA_ELC)
	$(EMACS) --batch -Q -L lisp -L roundtrip -L $(BOTTEGA)/lisp -L $(INTONACO)/lisp -l test/scalpello-test.el -f ert-run-tests-batch-and-exit

test-go:
	go vet ./...
	go test ./...

# The house libraries only: the other modules want the external packages.
compile: $(BOTTEGA_ELC)
	$(EMACS) --batch -Q -L lisp -L $(BOTTEGA)/lisp -L $(INTONACO)/lisp --eval '(setq byte-compile-error-on-warn t)' \
	  -f batch-byte-compile $(LIBRARIES)
	rm -f lisp/*.elc

# The site; every Emacs Lisp example is evaluated while it is built.
site: $(BOTTEGA_ELC)
	mkdir -p _build
	$(EMACS) --batch -Q -L $(BOTTEGA)/lisp -l bottega-ocra -f bottega-ocra-batch css > _build/ocra.css
	BOTTEGA=$(abspath $(BOTTEGA)) INTONACO=$(abspath $(INTONACO)) $(RACO) scribble --htmls ++style _build/ocra.css ++style doc/style.css \
	  --dest _build doc/scalpello.scrbl
	@echo "Open _build/scalpello/index.html"

logo:
	$(EMACS) --batch -Q -l tools/logo.el > logo.svg
	$(EMACS) --batch -Q -l tools/logo.el page > doc/logo.svg

# Every module in bottega: the kernel checks its proofs while the file that requires it compiles.
#   sdk/NAME.bot       ← lisp/scalpello-sdk-NAME.el
#   mestica/NAME.bot   ← lisp/scalpello-mestica-NAME.el
#   affresco/NAME.bot  ← lisp/scalpello-affresco-NAME.el
#   core/NAME.bot      ← lisp/scalpello-NAME-core.el
core: $(BOTTEGA_ELC)
	$(EMACS) --batch -Q -L lisp -L $(BOTTEGA)/lisp --eval '(setq byte-compile-error-on-warn t)' \
	  -f batch-byte-compile $(COMPILED)
	rm -f lisp/*.elc

# On real clusters, made by kind (needs docker): the stacks loop, and Limes at a real edge.
# On pretend clusters and with a pretend Prometheus they run in make test.
roundtrip:
	sh roundtrip/roundtrip.sh
	sh roundtrip/limes.sh

clean:
	rm -rf _build lisp/*.elc result
