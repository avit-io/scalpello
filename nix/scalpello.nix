# Emacs with the packages already inside and Scalpello's configuration.
#
# The package exposes:
#   bin/scalpello              → the configured Emacs (alias of bin/emacs)
#   bin/emacs                  → the same, so `emacsclient -a ''` starts this one
#   bin/emacsclient            → finds the bin/emacs above
#   bin/scalpello-sessionizer  → with fzf and this emacsclient on the PATH
#   bin/scalpello-mcp          → joins an agent to the applications of a running Emacs
#   share/scalpello/           → early-init.el, init.el, lisp/, tmux/
#   share/scalpello/tmux/ocra.conf → the colours of Ocra for tmux, from bottega (bottega-ocra.el)
#
# The configuration is in the Nix store (read-only): the state goes to
# $XDG_STATE_HOME/scalpello, as set in early-init.el.
{ lib
, stdenvNoCC
, makeWrapper
, emacs
, racket
, ripgrep
, fzf
, direnv
, scalpello-sessionizer
, scalpello-mcp
, bottega # bottega, compiled (flake.nix): lisp/ checks and compiles the modules, bottega/lib/ is their library
, requiring # the files of lisp/ that bring in a module in bottega (bottega-require)
}:

let
  emacsWithPackages = emacs.pkgs.withPackages (epkgs: with epkgs; [
    # search
    vertico
    orderless
    marginalia
    consult
    # code
    envrc
    racket-mode
    magit
    vundo
    treesit-auto
    haskell-mode
    nix-mode
    gleam-ts-mode
    treesit-grammars.with-all-grammars
    # keys
    which-key
  ]);
in
stdenvNoCC.mkDerivation {
  pname = "scalpello";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../early-init.el ../init.el ../lisp ../tmux ../sdk ../mestica ../affresco ../core ../tavole ];
  };

  nativeBuildInputs = [ makeWrapper emacs ];

  # The files that bring in the modules in bottega are compiled here: bottega's kernel checks every
  # proof, and a broken one stops the build at its line. Compiled, they load without bottega.
  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR
    emacs --batch -Q -L lisp -L ${bottega}/lisp --eval '(setq byte-compile-error-on-warn t)' \
      -f batch-byte-compile ${lib.concatStringsSep " " requiring}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    config=$out/share/scalpello
    mkdir -p $config $out/bin
    cp -r early-init.el init.el lisp tmux sdk mestica affresco core tavole $config/
    # bottega, beside lisp/: for editing a module (bottega-mode), and for what is not compiled
    mkdir -p $config/bottega/bottega
    cp -r ${bottega}/lisp $config/bottega/
    cp -r ${bottega}/bottega/lib $config/bottega/bottega/

    export HOME=$TMPDIR
    emacs --batch -Q -L ${bottega}/lisp -l bottega-ocra -f bottega-ocra-batch tmux > $config/tmux/ocra.conf
    emacs --batch -Q -L ${bottega}/lisp -l bottega-ocra -f bottega-ocra-batch tmux-light > $config/tmux/ocra-light.conf

    # Racket is on the PATH for racket-mode, which needs `racket' for the prompt and the checking:
    # Scalpello itself does not.
    makeWrapper ${emacsWithPackages}/bin/emacs $out/bin/emacs \
      --add-flags "--init-directory=$config" \
      --suffix PATH : "${lib.makeBinPath [ racket ripgrep direnv ]}" \
      --prefix PATH : "$out/bin"
    ln -s emacs $out/bin/scalpello

    makeWrapper ${emacsWithPackages}/bin/emacsclient $out/bin/emacsclient \
      --prefix PATH : "$out/bin"

    makeWrapper ${lib.getExe scalpello-sessionizer} $out/bin/scalpello-sessionizer \
      --prefix PATH : "$out/bin:${lib.makeBinPath [ fzf ]}"

    ln -s ${lib.getExe scalpello-mcp} $out/bin/scalpello-mcp

    runHook postInstall
  '';

  passthru = { inherit emacsWithPackages; };

  meta = {
    description = "A pre-configured Emacs, the workbench of garzoncello and bottega";
    homepage = "https://github.com/avit-io/scalpello";
    mainProgram = "scalpello";
    platforms = lib.platforms.unix;
  };
}
