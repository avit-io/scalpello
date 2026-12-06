{
  description = "Scalpello: a pre-configured Emacs, the workbench of garzoncello and bottega";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  # From bottega we need Ocra (ocra/main.rkt: the colours of the theme, of tmux and of the site) and
  # the Emacs Lisp backend (bottega/elisp.rkt: the modules of sdk/ and core/). As source, without
  # evaluating its flake.
  inputs.bottega = { url = "github:avit-io/bottega"; flake = false; };

  outputs = { self, nixpkgs, bottega }:
    let
      # ponytail: x86_64-linux only, like bottega and garzoncello; genAttrs over systems when needed.
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; overlays = [ self.overlays.default ]; };
      ocra = "${bottega}/ocra/main.rkt";
      # bottega checks the proofs of a module and compiles it to Emacs Lisp: one command, on one
      # line, so that what follows it (a redirection) is its own.
      compile-module = module: name:
        "HOME=\${TMPDIR:-/tmp} PLTCOLLECTS=${bottega}: ${pkgs.racket}/bin/racket -l bottega/elisp -- ${module} ${name}";
      # The modules in bottega and the Emacs Lisp file each becomes: what Emacs offers (sdk/),
      # what was worked from it (mestica/), the shape of an application (affresco/), and what
      # Scalpello writes with them (core/).
      modules =
        map (m: { module = "sdk/${m}.rkt"; name = "scalpello-sdk-${m}"; })
          [ "datum" "position" "command" "fake-buffer" "keys" "request" ]
        ++ map (m: { module = "mestica/${m}.rkt"; name = "scalpello-mestica-${m}"; })
          [ "boundary" "remote" "plan" "emacs" "maildir" "json" "decimal" ]
        ++ map (m: { module = "affresco/${m}.rkt"; name = "scalpello-affresco-${m}"; })
          [ "app" "layout" "session" ]
        ++ map (m: { module = "core/${m}.rkt"; name = "scalpello-${m}-core"; })
          [ "harpoon" "commands" "jira" "stacks" "stacks-view" "limes" "mail" ];
      recompile-all = dest: pkgs.lib.concatMapStrings (c: ''
        ${compile-module c.module c.name} > ${dest}/${c.name}.el || exit 1
      '') modules;
    in
    {
      # For those who want Scalpello in their own nixpkgs (NixOS, home-manager...).
      overlays.default = final: prev: {
        scalpello-sessionizer = final.callPackage ./nix/sessionizer.nix { };
        scalpello-mcp = final.callPackage ./nix/mcp.nix { };
        scalpello = final.callPackage ./nix/scalpello.nix { emacs = final.emacs-nox; inherit ocra; };
        scalpello-gui = final.callPackage ./nix/scalpello.nix { emacs = final.emacs; inherit ocra; };
        scalpello-site = final.callPackage ./nix/site.nix { inherit ocra; };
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
        # nix run .#core → recheck the proofs and recompile into lisp/ every module in bottega
        core = {
          type = "app";
          program = toString (pkgs.writeShellScript "scalpello-core" (recompile-all "lisp"));
        };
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
              fileset = pkgs.lib.fileset.unions [ ./lisp ./test ./roundtrip ];
            };
          } ''
          export HOME=$TMPDIR
          emacs --batch -Q -L $src/lisp -L $src/roundtrip -l $src/test/scalpello-test.el \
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

        # The modules in bottega (sdk/, mestica/, affresco/, core/): the kernel rechecks their proofs, the backend
        # recompiles them, and the result must be what is in the repository.
        core = pkgs.runCommand "scalpello-core-aligned" { } ''
          cp -r ${./core} core
          cp -r ${./sdk} sdk
          cp -r ${./mestica} mestica
          cp -r ${./affresco} affresco
          mkdir generated
          ${recompile-all "generated"}
          for f in generated/*.el; do diff -u ${./lisp}/$(basename $f) $f; done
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
          # checks the proofs and the same backend writes lisp/. To try a bottega being changed
          # alongside: make core BOTTEGA=../bottega.
          BOTTEGA = "${bottega}";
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
