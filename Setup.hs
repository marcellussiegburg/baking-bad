module Main (main) where

import Distribution.Simple (
  Args,
  defaultMainWithHooks,
  preBuild,
  preConf,
  simpleUserHooks,
 )
import Distribution.Simple.Flag (Flag, fromFlagOrDefault)
import Distribution.Simple.Setup (
  BuildFlags,
  ConfigFlags,
  buildVerbosity,
  configVerbosity,
 )
import Distribution.Simple.Utils (rawSystemExit)
import Distribution.Types.HookedBuildInfo (HookedBuildInfo)
import Distribution.Verbosity (Verbosity, normal)

main :: IO ()
main = defaultMainWithHooks simpleUserHooks {preConf = convertSprites, preBuild = convertBuild}

convertSprites :: Args -> ConfigFlags -> IO HookedBuildInfo
convertSprites args flags = do
  rasteriseSprites (verbosity (configVerbosity flags))
  preConf simpleUserHooks args flags

convertBuild :: Args -> BuildFlags -> IO HookedBuildInfo
convertBuild args flags = do
  rasteriseSprites (verbosity (buildVerbosity flags))
  preBuild simpleUserHooks args flags

rasteriseSprites :: Verbosity -> IO ()
rasteriseSprites v = rawSystemExit v "sh" [script, spriteSources, bitmapDir]

script, spriteSources, bitmapDir :: String
script = "scripts/convert-sprites.sh"
spriteSources = "gfx/sprites"
bitmapDir = "gfx/bitmap"

verbosity :: Flag Verbosity -> Verbosity
verbosity = fromFlagOrDefault normal
