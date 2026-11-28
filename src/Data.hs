module Data where

import Data.Map (Map)

data Ingredient = Ingredient
  { asset :: FilePath,
    displayName :: Map Language String,
    dynamicPrice :: GameState -> Double,
    dynamicResult :: GameState -> Ingredient -> Food
  }

data GameState = GameState

data Food = Food
  deriving (Eq, Show)

data Language = German | English | Swedish

data Bakery = Bakery
  { inventory :: [Food],
    funds :: Double
  }
  deriving (Eq, Show)
