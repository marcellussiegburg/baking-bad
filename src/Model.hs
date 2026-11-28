module Model (
  -- * General game data
  GameState (..),
  initialGameState,

  -- * Specific Game Data
  Ingredient (..),
  Food (..),
  Language (..),
) where

import Data.Map (Map)

data GameState = GameState
  { debug :: !String
  , framecounter :: !Int
  }

initialGameState :: GameState
initialGameState =
  GameState
    { debug = ""
    , framecounter = 0
    }

data Ingredient = Ingredient
  { asset :: !FilePath
  , displayName :: !(Map Language String)
  , dynamicPrice :: GameState -> Double
  , dynamicResult :: GameState -> Ingredient -> Food
  }

data Food = Food

data Language = German | English | Swedish
