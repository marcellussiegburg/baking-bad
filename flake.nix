{
  description = ''
    A template flake for development in haskell on x86_64-linux
    providing ghc, cabal, stack and all libraries needed for gloss,
    as well as various development tools useful for haskell.
  '';

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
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
        hPkgs = pkgs.haskell.packages.ghc910;
        hPkgs-legacy = pkgs.haskell.packages.ghc984;
        fourmolu = hPkgs.callPackage ./fourmolu.nix {
          Cabal-syntax = hPkgs.Cabal-syntax_3_16_1_0; # fourmolu wants >=3.16 && <3.17
          ghc-lib-parser = hPkgs.ghc-lib-parser_9_14_1_20251220; # wants >=9.14 && <9.15
        };

        haskellDevTools = [
          stack-wrapped # Stack, haskell package manager
          hPkgs.ghc # GHC compiler in the desired version (will be available on PATH)
          hPkgs.ghcid # Continuous terminal Haskell compile checker
          fourmolu # Haskell formatter (0.21.0.0 from source, see ./fourmolu.nix)
          hPkgs.hlint # Haskell codestyle checker
          hPkgs.hoogle # Lookup Haskell documentation
          hPkgs.haskell-language-server # LSP server for editor
          hPkgs.implicit-hie # auto generate LSP hie.yaml file from cabal
          hPkgs.cabal-install
          hPkgs-legacy.retrie # Haskell refactoring tool (downgraded)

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
      in
      {

        packages.default = hPkgs.developPackage {
          root = ./.;
          name = "baking-bad";
        };

        devShells.default = pkgs.mkShell {
          buildInputs = haskellDevTools;

          # Freeglut is a dynamic runtime dependency of gloss,
          # so we have to point `LD_LIBRARY_PATH` to it.
          LD_LIBRARY_PATH = "${pkgs.freeglut}/lib";
          # Inform stack on where to find `libGL.so` and the concrete OpenGL library.
          #EXTRA_INCLUDE_DIRS="${pkgs.libGL}/include";
          #EXTRA_LIB_DIRS="${pkgs.libGL}/lib ${pkgs.libGLU}/lib";
        };

        apps.default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/baking-bad";
        };

        devShells.nix = pkgs.mkShell {
          buildInputs = with pkgs; [
            nixfmt
          ];
        };
      }
    );
}
