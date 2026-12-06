# The site: the documentation (Scribble) as HTML, in the colours of Ocra like garzoncello's book.
# The Emacs Lisp examples are evaluated while the site is built (doc/elisp.rkt): that is why Emacs
# and lisp/ are needed, and a broken example breaks the build.
{ lib, runCommand, racket, emacs-nox, ocra
, bottega # bottega, compiled (flake.nix)
}:

runCommand "scalpello-site"
{
  nativeBuildInputs = [ racket emacs-nox ];
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../doc ../lisp ../core ../sdk ../mestica ../affresco ];
  };
} ''
  export HOME=$TMPDIR
  # the examples load the house libraries, made of modules in bottega (bottega-require)
  export BOTTEGA=${bottega}
  cp -r $src/. . && chmod -R u+w .
  racket ${ocra} css > ocra.css
  raco scribble --htmls ++style ocra.css ++style doc/style.css \
    --dest out doc/scalpello.scrbl
  cp -r out/scalpello $out
''
