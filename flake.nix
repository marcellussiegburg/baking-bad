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
          mkdir -p $out/gfx/sprites
          cp ${bitmaps}/*.bmp $out/gfx/sprites/
          rm $out/baking-bad.cabal
        '';

        game = hPkgs.developPackage {
          root = preprocessedSource;
          name = "baking-bad";
        };

        # The build output for shipping: the Haskell libraries are linked into
        # the executable, and the GHC package db plus all .so and .a files are
        # dropped from the output, so it is just bin/baking-bad and the data
        # files (sprites and sounds).
        #
        # Not a *fully* static binary: nixpkgs only ships static archives for
        # freeglut and libGLU, not for libGL (glvnd), libopenal or libalut, so
        # the C libraries behind gloss and ALUT stay dynamically linked from
        # the Nix store. A plain `gcc -static` against freeglut fails with
        # "cannot find -lGL" for exactly that reason.
        staticGame = pkgs.haskell.lib.justStaticExecutables game;

        # A relocatable folder to hand to people without Nix: the executable,
        # the shared libraries it needs copied out of the store and rewired to
        # find each other through $ORIGIN, and the asset files. Run the
        # top-level baking-bad, not bin/baking-bad.
        #
        # The GL driver is deliberately left to the host: libGL is glvnd, a
        # dispatcher that dlopen()s the vendor driver, so shipping it would
        # shadow the GPU driver. Everything else, glibc included, is bundled
        # and started through the bundled loader, so the host C library does
        # not have to be as new as the one this was built against.
        bundle =
          pkgs.runCommand "baking-bad-bundle"
            {
              nativeBuildInputs = [
                pkgs.patchelf
                pkgs.perl
                pkgs.binutils-unwrapped
              ];
            }
            ''
              set -eu

              mkdir -p $out/bin $out/lib $out/assets
              cp ${staticGame}/bin/baking-bad $out/bin/baking-bad
              chmod u+w $out/bin/baking-bad

              # cabal installs data files into a second output; the store path of
              # that output is baked into the binary and rewritten further down.
              sfx=$(find ${staticGame.data} -type d -name sfx | head -1)
              cp -rL $(dirname $sfx)/gfx $(dirname $sfx)/sfx $out/assets/

              # Every store library carries a RUNPATH naming the store directories
              # of its own dependencies, so the ELF graph can be walked without
              # asking nix for the closure.
              search=$(patchelf --print-rpath $out/bin/baking-bad)
              queue=$(patchelf --print-needed $out/bin/baking-bad)
              seen=
              while [ -n "$queue" ]; do
                next=
                for soname in $queue; do
                  case " $seen " in *" $soname "*) continue ;; esac
                  seen="$seen $soname"
                  case "$soname" in
                    libGL.so* | libGLX.so* | libEGL.so* | libOpenGL.so*) continue ;;
                  esac
                  found=
                  oldIFS=$IFS
                  IFS=:
                  for dir in $search; do
                    if [ -e "$dir/$soname" ]; then
                      found=$dir/$soname
                      break
                    fi
                  done
                  IFS=$oldIFS
                  if [ -z "$found" ]; then
                    echo "baking-bad-bundle: cannot find $soname" >&2
                    exit 1
                  fi
                  cp -L "$found" $out/lib/$soname
                  chmod u+w $out/lib/$soname
                  case "$soname" in
                    # the loader has to be copied verbatim, patchelf breaks it
                    ld-linux*) ;;
                    *) patchelf --set-rpath '$ORIGIN' $out/lib/$soname ;;
                  esac
                  search=$search:$(patchelf --print-rpath "$found" 2>/dev/null || true)
                  next="$next $(patchelf --print-needed $out/lib/$soname 2>/dev/null || true)"
                done
                queue=$next
              done

              patchelf --set-rpath '$ORIGIN/../lib' \
                --set-interpreter ./lib/ld-linux-x86-64.so.2 $out/bin/baking-bad

              # The asset directory inside the binary is that absolute store path.
              # Overwrite it with a path of exactly the same length padded with
              # slashes, which POSIX collapses: GHC may keep a string literal
              # NUL-terminated or length-prefixed, and this is safe either way.
              baked=$(strings -a $out/bin/baking-bad | grep -m1 -- '-data/share')
              perl -0777 -pe '
                BEGIN { $from = shift; $to = shift; $to .= "/" x (length($from) - length($to)); }
                s/\Q$from\E/$to/g
              ' "$baked" assets $out/bin/baking-bad > $out/bin/baking-bad.patched
              mv $out/bin/baking-bad.patched $out/bin/baking-bad
              chmod +x $out/bin/baking-bad

              cat > $out/baking-bad <<'EOF'
              #!/bin/sh
              # cd first: the binary looks for its assets relative to the working
              # directory and for its libraries through $ORIGIN. The bundled loader
              # is spelled out so this also works where the kernel refuses the
              # relative PT_INTERP set on the executable.
              cd "$(dirname "$(readlink -f "$0")")"
              exec ./lib/ld-linux-x86-64.so.2 ./bin/baking-bad "$@"
              EOF
              chmod +x $out/baking-bad

              cat > $out/README <<'EOF'
              Baking Bad - portable build (x86-64 Linux)

              Run ./baking-bad

              Needs a GL driver on the host: libGL.so.1 is looked up in the
              usual system places (it is glvnd, which then loads your GPU
              driver). If your distro keeps it somewhere unusual, export
              LD_LIBRARY_PATH first. Everything else, glibc included,
              ships in lib/. If the window opens but the screen is blank,
              the assets were not found: the game looks for them relative
              to the working directory, so start it with ./baking-bad from
              inside this folder.
              EOF
            '';
      in
      {
        packages = {
          inherit fourmolu;
          inherit bitmaps;
          inherit bundle;
          default = game;
          static = staticGame;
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
