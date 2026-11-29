{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedLists #-}

module Model (
  -- * General game data
  GameState (..),
  GameData (..),
  initialGameState,

  -- * Specific Game Data
  StatKey (..),
  Ingredient (..),
  IngredientKind (..),
  Food (..),
  GoodsField (..),
  burnedMess,
  cake,
  flour,
  milk,
  Dough (..),
  emptyDough,
  addIngredient,
  bake,
  useWhisk,
  ingredientName,
  foodName,
) where

import Data.Map (Map)
import Graphics.Gloss.Data.Picture (Picture)

import Data.Map qualified as Map

-- import Data.Translation.English
import Data.Translation.German
-- import Data.Translation.Swedish
import Sound (SoundAsset)
import Sprite (SpriteAsset)

import Data.Translation qualified as T
import Sprite qualified

initialGameState :: (SpriteAsset -> Picture) -> (SoundAsset -> IO ()) -> GameState
initialGameState sprite playSound =
  Bakery
    $ GameData
      { funds = 20
      , inventory = [(cake, 2), (burnedMess, 1)]
      , translate = german
      , playSound = playSound
      , sprite = sprite
      , stockedIngredients = [(flour, 500), (milk, 1000)]
      , selectedIngredients = []
      , currentDough = emptyDough
      , frameCounter = 0
      , mousePosition = (0, 0)
      , showDebug = False
      }

data StatKey
  = Weight
  | Sweetness
  | FatContent
  | GlutenStrength
  | Aeration
  deriving (Eq, Ord, Show)

data Ingredient = Ingredient
  { goodsField :: GoodsField
  , ingredientKind :: IngredientKind
  , ingredientStats :: Map StatKey Double
  }
  deriving (Eq, Ord, Show)

data Dough = Dough
  { doughIngredients :: Map Ingredient Double
  , doughStats :: Map StatKey Double
  }
  deriving (Eq, Ord, Show)

ingredientName :: (T.StringId -> String) -> IngredientKind -> String
ingredientName translate = \case
  Flour -> translate T.Flour
  Milk -> translate T.Milk

emptyDough :: Dough
emptyDough = Dough Map.empty Map.empty

addIngredient :: Ingredient -> Double -> Dough -> Dough
addIngredient ing amount dough =
  dough
    { doughIngredients = Map.insertWith (+) ing amount (doughIngredients dough)
    , doughStats = Map.unionWith (+) (doughStats dough) scaledStats
    }
  where
    scaledStats = Map.map (* amount) (ingredientStats ing)

useWhisk :: Double -> Dough -> Dough
useWhisk minutes dough =
  dough {doughStats = Map.insertWith (+) Aeration aerationGain (doughStats dough)}
  where
    isBlocked = Map.member flour (doughIngredients dough)
    aerationGain = if isBlocked then 0 else min 1 (minutes * 0.2)

bake :: Dough -> Food
bake dough = classification {stats = doughStats dough}
  where
    classification = if aeration > 0.5 then cake else burnedMess
    aeration = Map.findWithDefault 0 Aeration (doughStats dough)

data Food = Food
  { goodsField :: GoodsField
  , foodKind :: FoodKind
  , stats :: Map StatKey Double
  }
  deriving (Eq, Ord, Show)

foodName :: (T.StringId -> String) -> FoodKind -> String
foodName translate = \case
  Cake -> translate T.Cake
  Charred -> translate T.Charred

data GoodsField = GoodsField
  { asset :: SpriteAsset
  , price :: Double
  }
  deriving (Eq, Ord, Show)

data GameState
  = TitleScreen
  | Bakery GameData
  | Market GameData
  | Selling GameData

data GameData = GameData
  { funds :: Double
  , inventory :: Map Food Int
  , translate :: T.StringId -> String
  , playSound :: SoundAsset -> IO ()
  , sprite :: SpriteAsset -> Picture
  , stockedIngredients :: Map Ingredient Double
  , selectedIngredients :: Map Ingredient Double
  , currentDough :: Dough
  , frameCounter :: Int
  , mousePosition :: (Float, Float)
  , showDebug :: Bool
  }

data IngredientKind
  = Flour
  | Milk
  deriving (Eq, Ord, Show)

data FoodKind
  = Cake
  | Charred
  deriving (Eq, Ord, Show)

flour :: Ingredient
flour =
  Ingredient
    { goodsField =
        GoodsField
          { asset = Sprite.Flour
          , price = 1
          }
    , ingredientKind = Flour
    , ingredientStats = [(Weight, 1), (GlutenStrength, 0)]
    }

milk :: Ingredient
milk =
  Ingredient
    { goodsField =
        GoodsField
          { asset = Sprite.Milk
          , price = 2
          }
    , ingredientKind = Milk
    , ingredientStats = [(Weight, 1)]
    }

cake :: Food
cake =
  Food
    { goodsField =
        GoodsField
          { asset = Sprite.Cake
          , price = 10
          }
    , foodKind = Cake
    , stats = []
    }

burnedMess :: Food
burnedMess =
  Food
    { goodsField =
        GoodsField
          { asset = Sprite.Burned
          , price = 0
          }
    , foodKind = Charred
    , stats = []
    }
