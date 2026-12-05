{
  description = "Scalpello: Emacs già configurato, il banco di lavoro di garzoncello e bottega";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  # Di bottega servono Ocra (ocra/main.rkt: i colori del tema, di tmux e del sito) e il backend
  # Emacs Lisp (bottega/elisp.rkt: i cuori di cuore/). Come sorgente, senza valutarne il flake.
  # ponytail: il ramo verso-emacs finché il backend non è su main.
  inputs.bottega = { url = "github:avit-io/bottega/verso-emacs"; flake = false; };

  outputs = { self, nixpkgs, bottega }:
    let
      # ponytail: solo x86_64-linux, come bottega e garzoncello; genAttrs sui sistemi quando serve.
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; overlays = [ self.overlays.default ]; };
      ocra = "${bottega}/ocra/main.rkt";
      # bottega controlla le prove di un cuore e lo compila in Emacs Lisp.
      compila-cuore = modulo: nome: ''
        export HOME=''${TMPDIR:-/tmp} PLTCOLLECTS="${bottega}:"
        ${pkgs.racket}/bin/racket -l bottega/elisp -- ${modulo} ${nome}
      '';
      # I moduli in bottega e il file Emacs Lisp che ne viene: l'SDK (emacs/) e ciò che Scalpello
      # ci scrive sopra (cuore/).
      cuori =
        map (m: { modulo = "emacs/${m}.rkt"; nome = "scalpello-emacs-${m}"; })
          [ "posizione" "comando" "prova" "tasti" "app" "sessione" ]
        ++ map (m: { modulo = "cuore/${m}.rkt"; nome = "scalpello-${m}-cuore"; })
          [ "arpione" "comandi" "jira" "opere" ];
      ricompila-tutti = dest: pkgs.lib.concatMapStrings (c: ''
        ${compila-cuore c.modulo c.nome} > ${dest}/${c.nome}.el
      '') cuori;
    in
    {
      # Per chi vuole Scalpello nel proprio nixpkgs (NixOS, home-manager…).
      overlays.default = final: prev: {
        scalpello-sessionizer = final.callPackage ./nix/sessionizer.nix { };
        scalpello = final.callPackage ./nix/scalpello.nix { emacs = final.emacs-nox; inherit ocra; };
        scalpello-gui = final.callPackage ./nix/scalpello.nix { emacs = final.emacs; inherit ocra; };
        scalpello-site = final.callPackage ./nix/site.nix { inherit ocra; };
      };

      packages.${system} = {
        default = pkgs.scalpello;
        site = pkgs.scalpello-site;
        inherit (pkgs) scalpello scalpello-gui scalpello-sessionizer;
      };

      # nix run github:avit-io/scalpello              → Emacs nel terminale
      # nix run github:avit-io/scalpello#sessionizer  → scegli un progetto
      # nix run .#ocra > lisp/scalpello-ocra-colori.eld → rigenera i colori da Ocra
      apps.${system} = {
        default = { type = "app"; program = "${pkgs.scalpello}/bin/scalpello"; };
        sessionizer = { type = "app"; program = "${pkgs.scalpello}/bin/scalpello-sessionizer"; };
        # nix run .#cuore → ricontrolla le prove e ricompila in lisp/ ogni modulo in bottega
        cuore = {
          type = "app";
          program = toString (pkgs.writeShellScript "scalpello-cuore" (ricompila-tutti "lisp"));
        };
        ocra = {
          type = "app";
          program = toString (pkgs.writeShellScript "scalpello-ocra" ''
            exec ${pkgs.racket}/bin/racket ${./tools/ocra-emacs.rkt} ${ocra}
          '');
        };
      };

      checks.${system} = {
        # I test Go girano nella checkPhase di buildGoModule.
        sessionizer = pkgs.scalpello-sessionizer;

        lisp = pkgs.runCommand "scalpello-test-lisp"
          {
            # git: the loop on pretend clusters (giro/) commits to a repository of its own
            nativeBuildInputs = [ pkgs.emacs-nox pkgs.git ];
            src = pkgs.lib.fileset.toSource {
              root = ./.;
              fileset = pkgs.lib.fileset.unions [ ./lisp ./test ./giro ];
            };
          } ''
          export HOME=$TMPDIR
          emacs --batch -Q -L $src/lisp -L $src/giro -l $src/test/scalpello-test.el \
            -f ert-run-tests-batch-and-exit
          touch $out
        '';

        # I colori nel repo sono quelli di Ocra: se bottega li cambia, questo fallisce
        # finché non si esegue `nix run .#ocra > lisp/scalpello-ocra-colori.eld`.
        ocra = pkgs.runCommand "scalpello-ocra-allineata" { nativeBuildInputs = [ pkgs.racket ]; } ''
          export HOME=$TMPDIR
          racket ${./tools/ocra-emacs.rkt} ${ocra} > generati.eld
          diff -u ${./lisp/scalpello-ocra-colori.eld} generati.eld
          touch $out
        '';

        # I moduli in bottega (cuore/, emacs/): il kernel ne ricontrolla le prove, il backend li
        # ricompila, e il risultato deve essere quello nel repository.
        cuore = pkgs.runCommand "scalpello-cuori-allineati" { } ''
          cp -r ${./cuore} cuore
          cp -r ${./emacs} emacs
          mkdir generati
          ${ricompila-tutti "generati"}
          for f in generati/*.el; do diff -u ${./lisp}/$(basename $f) $f; done
          touch $out
        '';

        # Il sito: ogni esempio di Emacs Lisp vi è valutato.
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
        };
        # The loop on real clusters (giro/giro.sh): kind, kubectl, and an Emacs to run the steps.
        giro = pkgs.mkShell {
          packages = [ pkgs.kind pkgs.kubectl pkgs.emacs-nox pkgs.git ];
        };
      };

      formatter.${system} = pkgs.nixpkgs-fmt;
    };
}
