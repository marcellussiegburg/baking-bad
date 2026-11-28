module Assets (SoundAsset (..), playSound) where

import System.Directory (doesFileExist)
import System.FilePath ((</>))

import Paths_baking_bad
import Sound (playSoundFile)

data SoundAsset = Bounce

assetFile :: SoundAsset -> FilePath
assetFile = \case
  Bounce -> "bounce.wav"

findAsset :: FilePath -> IO (Maybe FilePath)
findAsset filename = do
  dataDir <- getDataDir
  let
    path = dataDir </> "assets" </> filename
  exists <- doesFileExist path
  return $ case exists of
    True -> Just path
    False -> Nothing

playSound :: SoundAsset -> IO ()
playSound asset = do
  maybePath <- findAsset file
  case maybePath of
    Just path -> playSoundFile path
    Nothing -> putStrLn $ "Could not play sound " <> file
  where
    file = assetFile asset
