module Sound (
  initialiseSounds,
  SoundAsset (..),
) where

import Control.Concurrent (forkIO, threadDelay)
import Data.Functor (void)
import Data.IORef (IORef, newIORef, readIORef, writeIORef)
import Sound.ALUT
import System.FilePath ((</>))
import System.IO.Unsafe (unsafePerformIO)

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
    bufferFrom p = createBuffer (File $ dataDir </> "assets" </> p)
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
