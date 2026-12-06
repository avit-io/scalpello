{
  description = "Scalpello: Intonaco's Emacs with an engine in bottega, the workbench of garzoncello and bottega";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  # From bottega we need bottega itself, in Emacs Lisp (lisp/: the kernel and the backend that
  # bottega-require runs on the modules of sdk/, mestica/, affresco/, core/ and tavole/), and Ocra
  # (lisp/bottega-ocra.el: the colours of the theme, of tmux and of the site). As source, without
  # evaluating its flake.
  inputs.bottega = { url = "github:avit-io/bottega"; flake = false; };
  # Intonaco: the Emacs Scalpello starts from (the look, the search, tmux, the recipes, the keys on
  # C-z, the sessionizer), with the same nixpkgs and the same bottega.
  inputs.intonaco = {
    url = "github:avit-io/intonaco";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.bottega.follows = "bottega";
  };

  outputs = { self, nixpkgs, bottega, intonaco }:
    let
      # ponytail: x86_64-linux only, like bottega and garzoncello; genAttrs over systems when needed.
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; overlays = [ self.overlays.default ]; };
      # The files that bring the modules in bottega into Emacs Lisp, one line each (bottega-require):
      # what Emacs offers (sdk/), what was worked from it (mestica/), the shape of an application
      # (affresco/), and what Scalpello writes with them (core/). Compiling them checks the modules.
      requiring =
        map (m: "lisp/scalpello-sdk-${m}.el") [ "datum" "position" "command" "fake-buffer" "keys" "request" ]
        ++ map (m: "lisp/scalpello-mestica-${m}.el") [ "boundary" "remote" "plan" "emacs" "maildir" "json" "decimal" "shell" ]
        ++ map (m: "lisp/scalpello-affresco-${m}.el") [ "app" "layout" "session" "tavola" "parete" ]
        ++ map (m: "lisp/scalpello-${m}-core.el") [ "harpoon" "commands" "jira" "stacks" "stacks-git" "stacks-view" "limes" "mail" "banco" "disegno" ];
      modules = [ ./sdk ./mestica ./affresco ./core ];
    in
    {
      # For those who want Scalpello in their own nixpkgs (NixOS, home-manager...).
      overlays.default = final: prev: (intonaco.overlays.default final prev) // {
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
        scalpello-mcp = final.callPackage ./nix/mcp.nix { };
        scalpello = final.callPackage ./nix/scalpello.nix { intonaco = final.intonaco; bottega = final.scalpello-bottega; inherit requiring; };
        scalpello-gui = final.callPackage ./nix/scalpello.nix { intonaco = final.intonaco-gui; bottega = final.scalpello-bottega; inherit requiring; };
        scalpello-site = final.callPackage ./nix/site.nix { bottega = final.scalpello-bottega; intonaco = final.intonaco; };
      };

      packages.${system} = {
        default = pkgs.scalpello;
        site = pkgs.scalpello-site;
        inherit (pkgs) scalpello scalpello-gui scalpello-mcp;
      };

      # nix run github:avit-io/scalpello              → Emacs in the terminal
      # nix run github:avit-io/scalpello#sessionizer  → pick a project (Intonaco's, with Scalpello's Emacs)
      apps.${system} = {
        default = { type = "app"; program = "${pkgs.scalpello}/bin/scalpello"; };
        sessionizer = { type = "app"; program = "${pkgs.scalpello}/bin/scalpello-sessionizer"; };
      };

      checks.${system} = {
        # The Go tests run in the checkPhase of buildGoModule.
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
          emacs --batch -Q -L $src/lisp -L $src/roundtrip -L ${pkgs.scalpello-bottega}/lisp -L ${pkgs.intonaco.config}/lisp \
            -l $src/test/scalpello-test.el \
            -f ert-run-tests-batch-and-exit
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
          emacs --batch -Q -L lisp -L ${pkgs.scalpello-bottega}/lisp -L ${pkgs.intonaco.config}/lisp \
            --eval '(setq byte-compile-error-on-warn t)' \
            -f batch-byte-compile ${pkgs.lib.concatStringsSep " " requiring}
          touch $out
        '';

        # The site: every Emacs Lisp example in it is evaluated.
        site = pkgs.scalpello-site;

        # The whole configuration, Intonaco's and Scalpello's, started in the package's Emacs.
        starts = pkgs.runCommand "scalpello-starts" { } ''
          export HOME=$TMPDIR XDG_STATE_HOME=$TMPDIR/state
          ${pkgs.scalpello}/bin/emacs --batch \
            -l ${pkgs.scalpello}/share/scalpello/early-init.el -l ${pkgs.scalpello}/share/scalpello/init.el \
            --eval '(unless (and (featurep (quote intonaco-keys)) (featurep (quote scalpello-keys))
                                 (eq (keymap-lookup nil "C-z a") (quote scalpello-harpoon-add))
                                 (eq (keymap-lookup nil "C-z p f") (quote project-find-file)))
                      (kill-emacs 1))'
          touch $out
        '';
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
          INTONACO = "${pkgs.intonaco.config}";
        };
        # The loops on real clusters (roundtrip/roundtrip.sh, roundtrip/limes.sh): kind, kubectl,
        # and an Emacs to run the steps.
        roundtrip = pkgs.mkShell {
          packages = [ pkgs.kind pkgs.kubectl pkgs.emacs-nox pkgs.git pkgs.curl ];
          # the tavole the loops open are checked by bottega's kernel
          BOTTEGA = "${pkgs.scalpello-bottega}";
        };
      };

      formatter.${system} = pkgs.nixpkgs-fmt;
    };
}
