module Sound (playSoundFile) where

import Control.Concurrent (forkIO, threadDelay)
import Data.Functor (void)
import Data.IORef (IORef, newIORef, readIORef, writeIORef)
import Sound.ALUT
import System.IO.Unsafe (unsafePerformIO)

{-# NOINLINE soundBuffer #-}
soundBuffer :: IORef (Maybe Buffer)
soundBuffer = unsafePerformIO $ newIORef Nothing

waitUntilSoundPlaybackFinished :: Source -> IO ()
waitUntilSoundPlaybackFinished source = do
  state <- get (sourceState source)
  case state of
    Playing -> do
      threadDelay 10000 -- 10ms
      waitUntilSoundPlaybackFinished source
    _ -> return ()

playSoundFile :: FilePath -> IO ()
playSoundFile fileName = do
  mBuf <- readIORef soundBuffer
  buf <- case mBuf of
    Just b -> return b
    Nothing -> do
      b <- createBuffer (File fileName)
      writeIORef soundBuffer (Just b)
      return b
  source <- genObjectName
  buffer source $= Just buf
  Sound.ALUT.play [source]
  void $ forkIO $ do
    waitUntilSoundPlaybackFinished source
    deleteObjectNames [source]
