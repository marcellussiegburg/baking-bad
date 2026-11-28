module Controller (inputHandler, iterator) where

import Graphics.Gloss.Interface.IO.Game (Event)

import Model (GameState (..))

inputHandler :: Event -> GameState -> GameState
inputHandler _e as = as

iterator :: Float -> GameState -> IO GameState
iterator _deltaTime state = do
  return
    state
      { framecounter = framecounter state + 1
      }
