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

  -- * Translation (move/delete)
  Translatable (..),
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
  , ingredientKind :: IngredientKind
  , -- Better: concrete enum type instead of String once we know what we want?
    stats :: Map String Double
  }
  deriving (Eq, Ord)

data Food = Food
  { goodsField :: GoodsField
  , foodKind :: FoodKind
  }
  deriving (Eq, Ord)

data GoodsField = GoodsField
  { asset :: FilePath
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

data IngredientKind
  = Flour
  | Milk
  | Dough
  deriving (Eq, Ord)

data FoodKind
  = Cake
  | Charred
  deriving (Eq, Ord)

flour :: Ingredient
flour =
  Ingredient
    { goodsField =
        GoodsField
          { asset = undefined
          , price = 1
          }
    , ingredientKind = Flour
    , stats = [("Multiplier", 1.25)]
    }

dough :: Ingredient
dough =
  Ingredient
    { goodsField =
        GoodsField
          { asset = undefined
          , price = 1
          }
    , ingredientKind = Dough
    , stats = [("Natural", 1.00)]
    }

milk :: Ingredient
milk =
  Ingredient
    { goodsField =
        GoodsField
          { asset = undefined
          , price = 2
          }
    , ingredientKind = Milk
    , stats = [("Multiplier", 3)]
    }

cake :: Food
cake =
  Food
    { goodsField =
        GoodsField
          { asset = undefined
          , price = 10
          }
    , foodKind = Cake
    }

burnedMess :: Food
burnedMess =
  Food
    { goodsField =
        GoodsField
          { asset = undefined
          , price = 0
          }
    , foodKind = Charred
    }

dynamicResult :: GameState -> [Ingredient] -> Food
dynamicResult _ [x, y]
  | ingredientKind x == Flour && ingredientKind y == Milk = cake
  | otherwise = case stats x !? "Multiplier" of
      Nothing -> burnedMess
      Just _ -> cake
dynamicResult _ _ = burnedMess

class Translatable a where
  translate :: a -> Map Language String

instance Translatable IngredientKind where
  translate Flour = [(German, "Mehl"), (English, "Flour"), (Swedish, "Mjöl")]
  translate Milk = [(German, "Milch"), (English, "Milk"), (Swedish, "Mjölk")]
  translate Dough = [(German, "Teig"), (English, "Dough"), (Swedish, "Dough in swedish")]

instance Translatable FoodKind where
  translate Charred =
    [ (German, "verbrannt")
    , (English, "charred")
    , (Swedish, "svartbränd")
    ]
  translate Cake =
    [ (German, "Kuchen")
    , (English, "Cake")
    , (Swedish, "Tårta")
    ]
