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
  GoodsField (..),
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
import Graphics.Gloss.Data.Picture (Picture)

import Sound (SoundAsset)
import Sprite (SpriteAsset)

initialGameState :: (SpriteAsset -> Picture) -> (SoundAsset -> IO ()) -> GameState
initialGameState sprite playSound =
  Bakery
    $ GameData
      { funds = 20
      , inventory = []
      , playSound = playSound
      , sprite = sprite
      , stockedIngredients = []
      , selectedIngredients = []
      , doughIngredients = []
      , frameCounter = 0
      , showDebug = False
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
  , playSound :: SoundAsset -> IO ()
  , sprite :: SpriteAsset -> Picture
  , stockedIngredients :: Map Ingredient Double
  , selectedIngredients :: Map Ingredient Double
  , doughIngredients :: Map Ingredient Double
  , frameCounter :: Int
  , showDebug :: Bool
  }

data Language
  = German
  | English
  | Swedish
  deriving (Eq, Ord)

data IngredientKind
  = Flour
  | Milk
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
