# Baking Bad

## Contributing guide

Before committing perform

```bash
cabal clean # or stack clean
cabal build --ghc-options="-Werror" # or `stack build --ghc-options="-Werror"`
fourmolu -m inplace -c src app
  # This replaces files, use `fourmolu -m check -c src app` first!
editorconfig-checker
```

Nix users can simplify this process by running

```bash
nix run .#formatters
```

Be aware those commands modify existing code inplace.
To check the formatting of your code without modifying it run:

```bash
nix flake check
```
