module Sound (
  initialiseSounds,
  SoundAsset (..),
) where

import Control.Concurrent (forkIO, threadDelay)
import Control.Exception
import Data.Functor (void)
import Sound.ALUT
import System.FilePath ((</>))

import Paths_baking_bad

data SoundAsset = Bounce

waitUntilSoundPlaybackFinished :: Source -> IO ()
waitUntilSoundPlaybackFinished source = do
  state <- get (sourceState source)
  case state of
    Playing -> do
      threadDelay 10000 -- 10ms
      waitUntilSoundPlaybackFinished source
    _ -> return ()

initialiseSounds :: IO (SoundAsset -> IO ())
initialiseSounds = do
  dataDir <- getDataDir
  let
    bufferFrom p =
      let
        path = dataDir </> "sfx" </> p
      in
        try (createBuffer (File $ path)) >>= \case
          Left (_ :: SomeException) -> error $ "Sound " ++ path ++ " could not be found"
          Right x -> pure x
  bounce <- bufferFrom "bounce.wav"
  pure . playSound $ \case
    Bounce -> bounce

playSound :: (SoundAsset -> Buffer) -> SoundAsset -> IO ()
playSound toBuffer sound = do
  let
    buf = toBuffer sound
  source <- genObjectName
  buffer source $= Just buf
  Sound.ALUT.play [source]
  void $ forkIO $ do
    waitUntilSoundPlaybackFinished source
    deleteObjectNames [source]
