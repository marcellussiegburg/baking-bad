module Main (main) where

import Graphics.Gloss.Interface.IO.Game (playIO)
import Sound.ALUT (runALUT, withProgNameAndArgs)

import Assets (SoundAsset (..), playSound)
import Controller (inputHandler, iterator)
import Model (initialGameState)
import View (background, renderer, window)

fps :: Int
fps = 60

gameloop :: IO ()
gameloop =
  playIO
    window
    background
    fps
    initialGameState
    (pure . renderer)
    (\event -> pure . inputHandler event)
    iterator

main :: IO ()
main = do
  withProgNameAndArgs runALUT $ \_progName _targs -> do
    playSound Bounce
    gameloop
