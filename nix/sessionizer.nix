# Il binario Go, senza dipendenze esterne.  I test girano nella checkPhase.
# fzf ed emacsclient li aggiunge al PATH il wrapper in nix/scalpello.nix.
{ lib, buildGoModule }:

buildGoModule {
  pname = "scalpello-sessionizer";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../go.mod ../cmd ];
  };

  vendorHash = null;
  subPackages = [ "cmd/scalpello-sessionizer" ];

  meta = {
    description = "Sceglie un progetto e apre la sua sessione tmux con Emacs";
    mainProgram = "scalpello-sessionizer";
    platforms = lib.platforms.unix;
  };
}
