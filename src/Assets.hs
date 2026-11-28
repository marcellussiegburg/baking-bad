module Assets (SoundAsset (..), playSound) where

import System.Directory (doesFileExist)
import System.FilePath ((</>))

import Paths_baking_bad (getDataFileName)
import Sound (playSoundFile)

data SoundAsset = Bounce

findAsset :: FilePath -> IO (Maybe FilePath)
findAsset rel = do
  path <- getDataFileName rel
  exists <- doesFileExist path
  return $ if exists then Just path else Nothing

assetFile :: SoundAsset -> FilePath
assetFile = \case
  Bounce -> "bounce.wav"

playSound :: SoundAsset -> IO ()
playSound asset = do
  maybePath <- findAsset ("sfx" </> file)
  case maybePath of
    Just path -> playSoundFile path
    Nothing -> putStrLn $ "Could not play sound " <> file
  where
    file = assetFile asset
