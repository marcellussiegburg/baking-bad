{
  mkDerivation,
  aeson,
  ansi-terminal,
  array,
  base,
  binary,
  bytestring,
  Cabal-syntax,
  choice,
  containers,
  Diff,
  directory,
  file-embed,
  filepath,
  ghc-lib-parser,
  hspec,
  hspec-discover,
  hspec-megaparsec,
  lib,
  megaparsec,
  MemoTrie,
  mtl,
  optparse-applicative,
  path,
  path-io,
  pretty,
  process,
  QuickCheck,
  scientific,
  syb,
  temporary,
  terminal-size,
  text,
  th-env,
  unliftio,
  yaml,
}:
mkDerivation {
  pname = "fourmolu";
  version = "0.21.0.0";
  sha256 = "sha256-2zIXFaoI0k+/WCdt1vcFkR1c7QfAA3nprRDAmqoGQHg=";

  isLibrary = true;
  isExecutable = true;

  libraryHaskellDepends = [
    aeson
    ansi-terminal
    array
    base
    binary
    bytestring
    Cabal-syntax
    choice
    containers
    Diff
    directory
    file-embed
    filepath
    ghc-lib-parser
    megaparsec
    MemoTrie
    mtl
    scientific
    syb
    text
  ];
  executableHaskellDepends = [
    base
    Cabal-syntax
    containers
    directory
    filepath
    ghc-lib-parser
    optparse-applicative
    terminal-size
    text
    th-env
    unliftio
    yaml
  ];
  testHaskellDepends = [
    base
    bytestring
    Cabal-syntax
    choice
    containers
    Diff
    directory
    filepath
    ghc-lib-parser
    hspec
    hspec-megaparsec
    megaparsec
    path
    path-io
    pretty
    process
    QuickCheck
    temporary
    text
    yaml
  ];
  testToolDepends = [ hspec-discover ];

  # fourmolu 0.21.0.0 wants Cabal-syntax >=3.16 && <3.17 and
  # ghc-lib-parser >=9.14 && <9.15, which the ghc910 set does not select by
  # default, so the caller pins them (see flake.nix).
  #
  # Tests are skipped: upstream's suite shells out to dist/build/fourmolu
  # (cabal issue #11598); nixpkgs carries a patch for its own fourmolu.
  # Set doCheck = true if you want to run them anyway.
  doCheck = false;

  homepage = "https://github.com/fourmolu/fourmolu";
  description = "A formatter for Haskell source code";
  license = lib.meta.getLicenseFromSpdxId "BSD-3-Clause";
  mainProgram = "fourmolu";
}
