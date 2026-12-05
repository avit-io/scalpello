# The Go binary, with no external dependencies.  The tests run in the checkPhase.
# It only copies lines between the agent and the socket Emacs opens (lisp/scalpello-mcp.el).
{ lib, buildGoModule }:

buildGoModule {
  pname = "scalpello-mcp";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../go.mod ../cmd ];
  };

  vendorHash = null;
  subPackages = [ "cmd/scalpello-mcp" ];

  meta = {
    description = "Joins an agent to the applications of an Emacs (MCP over its local socket)";
    mainProgram = "scalpello-mcp";
    platforms = lib.platforms.unix;
  };
}
