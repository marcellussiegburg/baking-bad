module Controller (inputHandler, iterator) where

import Graphics.Gloss.Interface.IO.Game (Event)

import Model (GameData (..), GameState (..))

inputHandler :: Event -> GameState -> GameState
inputHandler _e as = as

iterator :: Float -> GameState -> IO GameState
iterator _deltaTime TitleScreen = pure $ TitleScreen
iterator _deltaTime (Bakery state) = do
  pure
    $ Bakery
    $ state
      { frameCounter = frameCounter state + 1
      }
iterator _deltaTime (Market state) = do
  pure
    $ Market
    $ state
      { frameCounter = frameCounter state + 1
      }
iterator _deltaTime (Selling state) = do
  pure
    $ Selling
    $ state
      { frameCounter = frameCounter state + 1
      }
