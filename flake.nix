{
  description = ''
    A template flake for development in haskell on x86_64-linux
    providing ghc, cabal, stack and all libraries needed for gloss,
    as well as various development tools useful for haskell.
  '';

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            problems.handlers.retrie.broken = "warn";
          };
        };
        pkgs-unstable = nixpkgs-unstable.legacyPackages.${system};
        lib = pkgs.lib;
        hPkgs = pkgs.haskell.packages.ghc910;
        retrie = pkgs.haskell.packages.ghc984.retrie;
        fourmolu = hPkgs.callPackage ./fourmolu.nix {
          Cabal-syntax = hPkgs.Cabal-syntax_3_16_1_0; # fourmolu wants >=3.16 && <3.17
          ghc-lib-parser = hPkgs.ghc-lib-parser_9_14_1_20251220; # wants >=9.14 && <9.15
        };

        haskellDevTools = [
          stack-wrapped # Stack, haskell package manager
          hPkgs.ghc # GHC compiler in the desired version (will be available on PATH)
          hPkgs.ghcid # Continuous terminal Haskell compile checker
          fourmolu # Haskell formatter
          hPkgs.hlint # Haskell codestyle checker
          hPkgs.hoogle # Lookup Haskell documentation
          hPkgs.haskell-language-server # LSP server for editor
          hPkgs.implicit-hie # auto generate LSP hie.yaml file from cabal
          hPkgs.cabal-install
          retrie # Haskell refactoring tool (downgraded)
        ];

        ciDevTools = with pkgs; [
          nixfmt
          zizmor
        ];

        engineDependencies = [
          # External dependencies of gloss
          pkgs.libGL
          pkgs.libGLU
          pkgs.freeglut

          # External dependencies of openAL
          pkgs.openal
          pkgs.freealut
        ];

        # Wrap Stack to work with our Nix integration. We do not want to modify
        # stack.yaml so non-Nix users do not notice anything.
        # - no-nix: We do not want Stack's way of integrating Nix.
        # --system-ghc    # Use the existing GHC on PATH (will come from this Nix file)
        # --no-install-ghc  # Do not try to install GHC if no matching GHC found on PATH
        # Otherwise stack would shadow all env variables during `stack exec / run`
        stack-wrapped = pkgs.symlinkJoin {
          name = "stack"; # will be available as the usual `stack` in terminal
          paths = [ pkgs.stack ];
          buildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/stack \
              --add-flags "\
                --no-nix \
                --system-ghc \
                --no-install-ghc \
              "
          '';
        };
        bitmaps =
          pkgs.runCommandLocal "convert-svgs-to-bitmaps"
            {
              src = ./gfx/sprites;
              nativeBuildInputs = [ pkgs.imagemagick ];
            }
            ''
              mkdir -p $out
              for svg in "$src"/*.svg; do
                name=$(basename "$svg" .svg)
                magick -background none "$svg" \
                  -type TrueColorAlpha "$out/$name.bmp"
              done
            '';

        preprocessedSource = pkgs.runCommand "baking-bad-source" { } ''
          cp -a ${./.} $out
          chmod -R u+w $out
          mkdir -p $out/gfx/bitmap
          cp ${bitmaps}/*.bmp $out/gfx/bitmap/
        '';
      in
      {
        packages = {
          inherit fourmolu;
          inherit bitmaps;
          default = hPkgs.developPackage {
            root = preprocessedSource;
            name = "baking-bad";
          };
        };

        checks = {
          nix-formatting =
            pkgs.runCommandLocal "check-nix-formatting"
              {
                src = ./.;
              }
              ''
                find "$src" -name '*.nix' -print0 \
                  | xargs -0 ${pkgs.nixfmt}/bin/nixfmt --check
                touch $out
              '';
          haskell-formatting =
            pkgs.runCommandLocal "check-haskell-formatting"
              {
                src = ./.;
              }
              ''
                ${fourmolu}/bin/fourmolu -m check "$src/src" "$src/app"
                touch $out
              '';
        };

        apps = {
          default = {
            type = "app";
            program = "${self.packages.${system}.default}/bin/baking-bad";
            meta = self.packages.${system}.default.meta // {
              description = "A baking game written entirely in haskell";
            };
          };
          formatters =
            let
              formatScript = pkgs.writeShellScript "format-source-files" ''
                find . -name '*.nix' -print0 \
                    | xargs -0 ${pkgs.nixfmt}/bin/nixfmt
                ${fourmolu}/bin/fourmolu -m inplace -c src app
              '';
            in
            {
              type = "app";
              program = "${formatScript}";
              meta = with lib; {
                description = "formatting checks for the codebase of BakingBad";
                homepage = "https://llvm-mos.org/";
                license = licenses.mit;
                platforms = platforms.linux ++ platforms.darwin;
              };
            };
        };

        devShells = {
          default = pkgs.mkShell {
            buildInputs = haskellDevTools ++ engineDependencies;
            LD_LIBRARY_PATH = "${pkgs.freeglut}/lib";
          };
          ci = pkgs.mkShell {
            buildInputs = ciDevTools;
          };
          sprites = pkgs.mkShell {
            buildInputs = with pkgs; [
              inkscape
              imagemagick
              imv
            ];
          };
          pi = pkgs.mkShell {
            packages = with pkgs-unstable; [
              pi-coding-agent
              nodejs
              fsv
            ];
            shellHook = ''
              pi install npm:pi-strata
              pi install npm:pi-local-token-costs
              pi install npm:pi-web-access
              pi install npm:pi-better-edit
              pi install npm:pi-token-speed
              pi install npm:@observal/pi-insights
            '';
          };

        };
      }
    );
}
