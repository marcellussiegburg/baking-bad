{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedLists #-}

module Model (
  -- * General game data
  GameState (..),
  GameData (..),
  initialGameState,

  -- * Specific Game Data
  Ingredient (..),
  Food (..),
  Language (..),
  burnedMess,
  cake,
  flour,
  milk,
  dynamicResult,
) where

import Data.Map (Map, (!?))

initialGameState :: GameState
initialGameState =
  Bakery
    $ GameData
      { funds = 20
      , inventory = []
      , stockedIngredients = []
      , selectedIngredients = []
      , frameCounter = 0
      }

data Ingredient = Ingredient
  { goodsField :: GoodsField
  , -- Better: concrete enum type instead of String once we know what we want?
    stats :: Map String Double
  }
  deriving (Eq, Ord)

newtype Food = Food
  { goodsField :: GoodsField
  }
  deriving (Eq, Ord)

data GoodsField = GoodsField
  { asset :: FilePath
  , displayName :: Map Language String
  , price :: Double
  }
  deriving (Eq, Ord)

data GameState
  = TitleScreen
  | Bakery GameData
  | Market GameData
  | Selling GameData

data GameData = GameData
  { funds :: Double
  , inventory :: Map Food Int
  , stockedIngredients :: Map Ingredient Int
  , selectedIngredients :: [Ingredient]
  , frameCounter :: Int
  }

data Language
  = German
  | English
  | Swedish
  deriving (Eq, Ord)

flour :: Ingredient
flour =
  Ingredient
    { goodsField =
        GoodsField
          { asset = undefined
          , displayName =
              [ (German, "Mehl")
              , (English, "Flour")
              , (Swedish, "Mjöl")
              ]
          , price = 1
          }
    , stats = [("Multiplier", 1.25)]
    }

milk :: Ingredient
milk =
  Ingredient
    { goodsField =
        GoodsField
          { asset = undefined
          , displayName =
              [ (German, "Milch")
              , (English, "Milk")
              , (Swedish, "Mjölk")
              ]
          , price = 2
          }
    , stats = [("Multiplier", 3)]
    }

cake :: Food
cake =
  Food
    { goodsField =
        GoodsField
          { asset = undefined
          , displayName =
              [ (German, "Kuchen")
              , (English, "Cake")
              , (Swedish, "Tårta")
              ]
          , price = 10
          }
    }

burnedMess :: Food
burnedMess =
  Food
    { goodsField =
        GoodsField
          { asset = undefined
          , displayName =
              [ (German, "verbrannt")
              , (English, "charred")
              , (Swedish, "svartbränd")
              ]
          , price = 0
          }
    }

dynamicResult :: GameState -> [Ingredient] -> Food
dynamicResult _ [x, y]
  | x == milk && y == flour = cake
  | otherwise = case stats x !? "Multiplier" of
      Nothing -> burnedMess
      Just _ -> cake
dynamicResult _ _ = burnedMess
