# Intonaco's Emacs, with Scalpello's engine on it.
#
# The package exposes:
#   bin/scalpello              → the configured Emacs (alias of bin/emacs)
#   bin/emacs                  → the same, so `emacsclient -a ''` starts this one
#   bin/emacsclient            → finds the bin/emacs above
#   bin/scalpello-sessionizer  → Intonaco's sessionizer, with fzf and this emacsclient on the PATH
#                                (also as bin/intonaco-sessionizer, the name Intonaco's tmux uses)
#   bin/scalpello-mcp          → joins an agent to the applications of a running Emacs
#   share/scalpello/           → early-init.el, init.el, lisp/, the modules in bottega, bottega/,
#                                and intonaco/, Intonaco's configuration, loaded first
#   share/scalpello/tmux/      → Intonaco's fragment for tmux and the colours of Ocra
#
# The configuration is in the Nix store (read-only): the state goes to
# $XDG_STATE_HOME/scalpello, as set in early-init.el.
{ lib
, stdenvNoCC
, makeWrapper
, racket
, ripgrep
, fzf
, direnv
, intonaco # Intonaco's package: its configuration (passthru.config) and its Emacs (passthru.emacsWithPackages)
, intonaco-sessionizer
, scalpello-mcp
, bottega # bottega, compiled (flake.nix): lisp/ checks and compiles the modules, bottega/lib/ is their library
, requiring # the files of lisp/ that bring in a module in bottega (bottega-require)
}:

let
  # Intonaco's Emacs, with its packages: Scalpello adds none of its own.
  emacsWithPackages = intonaco.emacsWithPackages;
in
stdenvNoCC.mkDerivation {
  pname = "scalpello";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../early-init.el ../init.el ../lisp ../sdk ../mestica ../affresco ../core ../tavole ];
  };

  nativeBuildInputs = [ makeWrapper emacsWithPackages ];

  # The files that bring in the modules in bottega are compiled here: bottega's kernel checks every
  # proof, and a broken one stops the build at its line. Compiled, they load without bottega.
  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR
    emacs --batch -Q -L lisp -L ${bottega}/lisp -L ${intonaco.config}/lisp \
      --eval '(setq byte-compile-error-on-warn t)' \
      -f batch-byte-compile ${lib.concatStringsSep " " requiring}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    config=$out/share/scalpello
    mkdir -p $config $out/bin
    cp -r early-init.el init.el lisp sdk mestica affresco core tavole $config/
    # Intonaco, loaded first (early-init.el finds it in intonaco/), and its tmux fragment
    ln -s ${intonaco.config} $config/intonaco
    ln -s ${intonaco.config}/tmux $config/tmux
    # bottega, beside lisp/: for editing a module (bottega-mode), and for what is not compiled
    mkdir -p $config/bottega/bottega
    cp -r ${bottega}/lisp $config/bottega/
    cp -r ${bottega}/bottega/lib $config/bottega/bottega/

    # Racket is on the PATH for racket-mode, which needs `racket' for the prompt and the checking.
    makeWrapper ${emacsWithPackages}/bin/emacs $out/bin/emacs \
      --add-flags "--init-directory=$config" \
      --suffix PATH : "${lib.makeBinPath [ racket ripgrep direnv ]}" \
      --prefix PATH : "$out/bin"
    ln -s emacs $out/bin/scalpello

    makeWrapper ${emacsWithPackages}/bin/emacsclient $out/bin/emacsclient \
      --prefix PATH : "$out/bin"

    makeWrapper ${lib.getExe intonaco-sessionizer} $out/bin/scalpello-sessionizer \
      --prefix PATH : "$out/bin:${lib.makeBinPath [ fzf ]}"
    ln -s scalpello-sessionizer $out/bin/intonaco-sessionizer

    ln -s ${lib.getExe scalpello-mcp} $out/bin/scalpello-mcp

    runHook postInstall
  '';

  passthru = { inherit emacsWithPackages; };

  meta = {
    description = "Intonaco's Emacs, with an engine written in bottega";
    homepage = "https://github.com/avit-io/scalpello";
    mainProgram = "scalpello";
    platforms = lib.platforms.unix;
  };
}
