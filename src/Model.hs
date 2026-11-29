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
  Food (..),
  GoodsField (..),
  Language (..),
  burnedMess,
  cake,
  flour,
  milk,
  Dough (..),
  emptyDough,
  addIngredient,
  bake,
  useWhisk,

  -- * Translation (move/delete)
  Translatable (..),
) where

import Data.Map (Map)
import Graphics.Gloss.Data.Picture (Picture)

import Data.Map qualified as Map

import Sound (SoundAsset)
import Sprite (SpriteAsset)

import Sprite qualified as Sprite

initialGameState :: (SpriteAsset -> Picture) -> (SoundAsset -> IO ()) -> GameState
initialGameState sprite playSound =
  Selling
    $ GameData
      { funds = 20
      , inventory = [(cake, 2), (burnedMess, 1)] -- Temporary / Debug!!!
      , playSound = playSound
      , sprite = sprite
      , stockedIngredients = []
      , selectedIngredients = []
      , currentDough = emptyDough
      , frameCounter = 0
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
  , playSound :: SoundAsset -> IO ()
  , sprite :: SpriteAsset -> Picture
  , stockedIngredients :: Map Ingredient Double
  , selectedIngredients :: Map Ingredient Double
  , currentDough :: Dough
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

data UiText
  = Marketplace
  | SalesCounter
  | BtnBuy
  | BtnSell

instance Translatable UiText where
  translate Marketplace =
    [ (German, "Marketplatz")
    , (English, "Marketplace")
    , (Swedish, "Marknad")
    ]
  translate SalesCounter =
    [ (German, "Verkaufstheke")
    , (English, "Counter")
    , (Swedish, "Försäljingsdisk")
    ]
  translate BtnBuy =
    [ (German, "Kaufen")
    , (English, "Buy")
    , (Swedish, "Köp")
    ]
  translate BtnSell =
    [ (German, "Verkaufen")
    , (English, "Sell")
    , (Swedish, "Sälj")
    ]
