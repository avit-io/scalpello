# The Go binary, with no external dependencies.  The tests run in the checkPhase.
# fzf and emacsclient are added to the PATH by the wrapper in nix/scalpello.nix.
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
    description = "Picks a project and opens its tmux session with Emacs";
    mainProgram = "scalpello-sessionizer";
    platforms = lib.platforms.unix;
  };
}
