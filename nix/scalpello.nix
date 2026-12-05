# Emacs con i pacchetti già dentro e la configurazione di Scalpello.
#
# Il pacchetto espone:
#   bin/scalpello              → Emacs configurato (alias di bin/emacs)
#   bin/emacs                  → lo stesso, così `emacsclient -a ''` avvia questo
#   bin/emacsclient            → trova il bin/emacs qui sopra
#   bin/scalpello-sessionizer  → con fzf e questo emacsclient nel PATH
#   share/scalpello/           → early-init.el, init.el, lisp/, tmux/
#   share/scalpello/tmux/ocra.conf → i colori di Ocra per tmux, da bottega
#
# La configurazione è nel Nix store (sola lettura): lo stato va in
# $XDG_STATE_HOME/scalpello, come stabilito in early-init.el.
{ lib
, stdenvNoCC
, makeWrapper
, emacs
, racket
, ripgrep
, fzf
, direnv
, scalpello-sessionizer
, ocra # percorso di ocra/main.rkt, da bottega
}:

let
  emacsConPacchetti = emacs.pkgs.withPackages (epkgs: with epkgs; [
    # ricerca
    vertico
    orderless
    marginalia
    consult
    # codice
    envrc
    racket-mode
    magit
    vundo
    treesit-auto
    haskell-mode
    nix-mode
    gleam-ts-mode
    treesit-grammars.with-all-grammars
    # tasti
    which-key
  ]);
in
stdenvNoCC.mkDerivation {
  pname = "scalpello";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../early-init.el ../init.el ../lisp ../tmux ];
  };

  nativeBuildInputs = [ makeWrapper racket ];
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    config=$out/share/scalpello
    mkdir -p $config $out/bin
    cp -r early-init.el init.el lisp tmux $config/

    export HOME=$TMPDIR
    racket ${ocra} tmux > $config/tmux/ocra.conf
    racket ${ocra} tmux-light > $config/tmux/ocra-chiara.conf

    # Racket resta nel PATH: racket-mode ha bisogno di `racket' per il prompt e il controllo.
    makeWrapper ${emacsConPacchetti}/bin/emacs $out/bin/emacs \
      --add-flags "--init-directory=$config" \
      --suffix PATH : "${lib.makeBinPath [ racket ripgrep direnv ]}" \
      --prefix PATH : "$out/bin"
    ln -s emacs $out/bin/scalpello

    makeWrapper ${emacsConPacchetti}/bin/emacsclient $out/bin/emacsclient \
      --prefix PATH : "$out/bin"

    makeWrapper ${lib.getExe scalpello-sessionizer} $out/bin/scalpello-sessionizer \
      --prefix PATH : "$out/bin:${lib.makeBinPath [ fzf ]}"

    runHook postInstall
  '';

  passthru = { inherit emacsConPacchetti; };

  meta = {
    description = "Emacs già configurato, il banco di lavoro di garzoncello e bottega";
    homepage = "https://github.com/avit-io/scalpello";
    mainProgram = "scalpello";
    platforms = lib.platforms.unix;
  };
}
