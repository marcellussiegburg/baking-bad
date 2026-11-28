module Controller (inputHandler, iterator) where

import Graphics.Gloss.Interface.IO.Game (Event (..), Key (..), KeyState (..), SpecialKey (..))

import Model (GameData (..), GameState (..))

inputHandler :: Event -> GameState -> GameState
inputHandler (EventKey (SpecialKey KeyF1) Down _ _) state =
  modifyGameData (\d -> d {showDebug = not $ showDebug d}) state
inputHandler _e state = state

-- | Apply a change to the game data, whichever phase we are in.
modifyGameData :: (GameData -> GameData) -> GameState -> GameState
modifyGameData _ TitleScreen = TitleScreen
modifyGameData f (Bakery d) = Bakery $ f d
modifyGameData f (Market d) = Market $ f d
modifyGameData f (Selling d) = Selling $ f d

iterator :: Float -> GameState -> IO GameState
iterator _deltaTime TitleScreen = pure TitleScreen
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
