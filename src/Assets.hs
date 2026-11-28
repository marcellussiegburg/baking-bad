module Assets (SoundAsset (..), playSound) where

import Data.Maybe (listToMaybe)
import System.Directory (doesFileExist)
import System.FilePath ((</>))

import Sound (playSoundFile)

data SoundAsset = Bounce

assetFile :: SoundAsset -> FilePath
assetFile = \case
  Bounce -> "bounce.wav"

findAsset :: FilePath -> IO (Maybe FilePath)
findAsset filename = do
  exists <- mapM doesFileExist paths
  return $ listToMaybe [path | (path, True) <- zip paths exists]
  where
    paths = map (</> filename) ["./assets", "/share/glossy-ball-demo/assets"]

playSound :: SoundAsset -> IO ()
playSound asset = do
  maybePath <- findAsset file
  case maybePath of
    Just path -> playSoundFile path
    Nothing -> putStrLn $ "Could not play sound " <> file
  where
    file = assetFile asset
