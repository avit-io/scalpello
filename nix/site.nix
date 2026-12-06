# The site: the documentation (Scribble) as HTML, in the colours of Ocra like garzoncello's book.
# The Emacs Lisp examples are evaluated while the site is built (doc/elisp.rkt): that is why Emacs
# and lisp/ are needed, and a broken example breaks the build.
{ lib, runCommand, racket, emacs-nox
, bottega # bottega, compiled (flake.nix): the modules, and Ocra's colours
, intonaco # Intonaco's package: its lisp/ (the bench, tmux, Ocra), which examples load
}:

runCommand "scalpello-site"
{
  nativeBuildInputs = [ racket emacs-nox ];
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../doc ../lisp ../core ../sdk ../mestica ../affresco ../tavole ];
  };
} ''
  export HOME=$TMPDIR
  # the examples load the house libraries, made of modules in bottega (bottega-require)
  export BOTTEGA=${bottega}
  export INTONACO=${intonaco.config}
  cp -r $src/. . && chmod -R u+w .
  emacs --batch -Q -L ${bottega}/lisp -l bottega-ocra -f bottega-ocra-batch css > ocra.css
  raco scribble --htmls ++style ocra.css ++style doc/style.css \
    --dest out doc/scalpello.scrbl
  cp -r out/scalpello $out
''
