module Main (main) where

import Graphics.Gloss.Interface.IO.Game (playIO)
import Sound.ALUT (runALUT, withProgNameAndArgs)

import Controller (inputHandler, iterator)
import Model (initialGameState)
import Sound (SoundAsset (..), initialiseSounds)
import View (background, renderer, window)

fps :: Int
fps = 60

main :: IO ()
main = withProgNameAndArgs runALUT $ \_progName _targs -> do
  playSound <- initialiseSounds
  playSound Bounce
  playIO
    window
    background
    fps
    (initialGameState playSound)
    (pure . renderer)
    (\event -> pure . inputHandler event)
    iterator
