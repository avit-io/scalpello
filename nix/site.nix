# Il sito: la documentazione (Scribble) in HTML, nei colori di Ocra come il libro di garzoncello.
# Gli esempi di Emacs Lisp sono valutati mentre il sito si costruisce (doc/elisp.rkt): per questo
# servono Emacs e lisp/, e un esempio rotto rompe il build.
{ lib, runCommand, racket, emacs-nox, ocra }:

runCommand "scalpello-site"
{
  nativeBuildInputs = [ racket emacs-nox ];
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../doc ../lisp ../cuore ../emacs ];
  };
} ''
  export HOME=$TMPDIR
  cp -r $src/. . && chmod -R u+w .
  racket ${ocra} css > ocra.css
  raco scribble --htmls ++style ocra.css ++style doc/stile.css \
    --dest out doc/scalpello.scrbl
  cp -r out/scalpello $out
''
