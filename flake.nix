{
  description = "Scalpello: a pre-configured Emacs, the workbench of garzoncello and bottega";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  # From bottega we need Ocra (ocra/main.rkt: the colours of the theme, of tmux and of the site) and
  # bottega itself, in Emacs Lisp (lisp/: the kernel and the backend that bottega-require runs on the
  # modules of sdk/, mestica/, affresco/ and core/). As source, without evaluating its flake.
  inputs.bottega = { url = "github:avit-io/bottega/toelisp"; flake = false; };

  outputs = { self, nixpkgs, bottega }:
    let
      # ponytail: x86_64-linux only, like bottega and garzoncello; genAttrs over systems when needed.
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; overlays = [ self.overlays.default ]; };
      ocra = "${bottega}/ocra/main.rkt";
      # The files that bring the modules in bottega into Emacs Lisp, one line each (bottega-require):
      # what Emacs offers (sdk/), what was worked from it (mestica/), the shape of an application
      # (affresco/), and what Scalpello writes with them (core/). Compiling them checks the modules.
      requiring =
        map (m: "lisp/scalpello-sdk-${m}.el") [ "datum" "position" "command" "fake-buffer" "keys" "request" ]
        ++ map (m: "lisp/scalpello-mestica-${m}.el") [ "boundary" "remote" "plan" "emacs" "maildir" "json" "decimal" ]
        ++ map (m: "lisp/scalpello-affresco-${m}.el") [ "app" "layout" "session" "tavola" "parete" ]
        ++ map (m: "lisp/scalpello-${m}-core.el") [ "harpoon" "commands" "jira" "stacks" "stacks-view" "limes" "mail" ];
      modules = [ ./sdk ./mestica ./affresco ./core ];
    in
    {
      # For those who want Scalpello in their own nixpkgs (NixOS, home-manager...).
      overlays.default = final: prev: {
        # bottega's Emacs Lisp, compiled (interpreted, the kernel would be many times slower), with
        # the library its modules require (bottega/lib/).
        scalpello-bottega = final.runCommand "bottega-lisp" { nativeBuildInputs = [ final.emacs-nox ]; } ''
          export HOME=$TMPDIR
          mkdir -p $out/bottega
          cp -r ${bottega}/lisp $out/
          cp -r ${bottega}/bottega/lib $out/bottega/
          chmod -R u+w $out
          emacs --batch -Q -L $out/lisp -f batch-byte-compile $out/lisp/bottega*.el
        '';
        scalpello-sessionizer = final.callPackage ./nix/sessionizer.nix { };
        scalpello-mcp = final.callPackage ./nix/mcp.nix { };
        scalpello = final.callPackage ./nix/scalpello.nix { emacs = final.emacs-nox; bottega = final.scalpello-bottega; inherit ocra requiring; };
        scalpello-gui = final.callPackage ./nix/scalpello.nix { emacs = final.emacs; bottega = final.scalpello-bottega; inherit ocra requiring; };
        scalpello-site = final.callPackage ./nix/site.nix { bottega = final.scalpello-bottega; inherit ocra; };
      };

      packages.${system} = {
        default = pkgs.scalpello;
        site = pkgs.scalpello-site;
        inherit (pkgs) scalpello scalpello-gui scalpello-sessionizer scalpello-mcp;
      };

      # nix run github:avit-io/scalpello              → Emacs in the terminal
      # nix run github:avit-io/scalpello#sessionizer  → pick a project
      # nix run .#ocra > lisp/scalpello-ocra-colors.eld → regenerate the colours from Ocra
      apps.${system} = {
        default = { type = "app"; program = "${pkgs.scalpello}/bin/scalpello"; };
        sessionizer = { type = "app"; program = "${pkgs.scalpello}/bin/scalpello-sessionizer"; };
        ocra = {
          type = "app";
          program = toString (pkgs.writeShellScript "scalpello-ocra" ''
            exec ${pkgs.racket}/bin/racket ${./tools/ocra-emacs.rkt} ${ocra}
          '');
        };
      };

      checks.${system} = {
        # The Go tests run in the checkPhase of buildGoModule.
        sessionizer = pkgs.scalpello-sessionizer;
        mcp = pkgs.scalpello-mcp;

        lisp = pkgs.runCommand "scalpello-test-lisp"
          {
            # git: the loop on pretend clusters (roundtrip/) commits to a repository of its own
            nativeBuildInputs = [ pkgs.emacs-nox pkgs.git ];
            src = pkgs.lib.fileset.toSource {
              root = ./.;
              fileset = pkgs.lib.fileset.unions ([ ./lisp ./test ./roundtrip ./tavole ] ++ modules);
            };
          } ''
          export HOME=$TMPDIR
          emacs --batch -Q -L $src/lisp -L $src/roundtrip -L ${pkgs.scalpello-bottega}/lisp -l $src/test/scalpello-test.el \
            -f ert-run-tests-batch-and-exit
          touch $out
        '';

        # The colours in the repository are Ocra's: if bottega changes them, this fails until
        # `nix run .#ocra > lisp/scalpello-ocra-colors.eld` is run.
        ocra = pkgs.runCommand "scalpello-ocra-aligned" { nativeBuildInputs = [ pkgs.racket ]; } ''
          export HOME=$TMPDIR
          racket ${./tools/ocra-emacs.rkt} ${ocra} > generated.eld
          diff -u ${./lisp/scalpello-ocra-colors.eld} generated.eld
          touch $out
        '';

        # The modules in bottega (sdk/, mestica/, affresco/, core/): the files that require them compile
        # without a warning, so the kernel has checked every proof. The package compiles them the same
        # way; here it is a check of its own, with the name of what failed.
        core = pkgs.runCommand "scalpello-core-checked"
          {
            nativeBuildInputs = [ pkgs.emacs-nox ];
            src = pkgs.lib.fileset.toSource { root = ./.; fileset = pkgs.lib.fileset.unions ([ ./lisp ] ++ modules); };
          } ''
          export HOME=$TMPDIR
          cp -r $src/. . && chmod -R u+w .
          emacs --batch -Q -L lisp -L ${pkgs.scalpello-bottega}/lisp --eval '(setq byte-compile-error-on-warn t)' \
            -f batch-byte-compile ${pkgs.lib.concatStringsSep " " requiring}
          touch $out
        '';

        # The site: every Emacs Lisp example in it is evaluated.
        site = pkgs.scalpello-site;
      };

      devShells.${system} = {
        default = pkgs.mkShell {
          packages = [
            pkgs.scalpello
            pkgs.go
            pkgs.gopls
            pkgs.racket
            pkgs.tmux
            pkgs.fzf
            pkgs.ripgrep
            pkgs.gnumake
          ];
          # make takes the bottega of flake.lock, the one nix flake check uses: the same kernel
          # checks the proofs and the same backend compiles them. To try a bottega being changed
          # alongside: make core BOTTEGA=../bottega.
          BOTTEGA = "${pkgs.scalpello-bottega}";
          OCRA = ocra;
        };
        # The loops on real clusters (roundtrip/roundtrip.sh, roundtrip/limes.sh): kind, kubectl,
        # and an Emacs to run the steps.
        roundtrip = pkgs.mkShell {
          packages = [ pkgs.kind pkgs.kubectl pkgs.emacs-nox pkgs.git pkgs.curl ];
        };
      };

      formatter.${system} = pkgs.nixpkgs-fmt;
    };
}
