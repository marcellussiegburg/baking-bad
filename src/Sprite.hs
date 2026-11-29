module Sprite (
  initialiseSprites,
  SpriteAsset (..),
) where

import Control.Exception
import Graphics.Gloss.Data.Bitmap
import Graphics.Gloss.Data.Picture
import System.FilePath ((<.>), (</>))

import Paths_baking_bad

data SpriteAsset
  = Asbestos
  | Baguette
  | Banana
  | Bowl
  | Bread
  | Burned
  | Butter
  | Cake
  | Candle
  | Chocolate
  | Coffee
  | Cookie
  | Cupcake
  | Egg
  | Flour
  | Heat
  | Milk
  | Mix
  | Mixer
  | Oil
  | Roller
  | Sprinkles
  | Sugar
  | Water
  | Working
  | Yeast
  deriving (Eq, Ord, Show)

initialiseSprites :: IO (SpriteAsset -> Picture)
initialiseSprites = do
  dataDir <- getDataDir
  let
    picFrom p =
      let
        path = dataDir </> "gfx" </> "sprites" </> p <.> "bmp"
      in
        try (loadBMP path) >>= \case
          Left (_ :: SomeException) -> error $ "Sprite " ++ path ++ " does not exist"
          Right x -> pure x
<<<<<<< HEAD
  asbestos <- picFrom "asbestos"
=======
  asbest <- picFrom "asbestos"
>>>>>>> selling_screen
  baguette <- picFrom "baguette"
  banana <- picFrom "banana"
  bowl <- picFrom "bowl"
  bread <- picFrom "bread"
  burned <- picFrom "burned"
  butter <- picFrom "butter"
  cake <- picFrom "cake"
  candle <- picFrom "candle"
  chocolate <- picFrom "chocolate"
  coffee <- picFrom "coffee"
  cookie <- picFrom "cookie"
  cupcake <- picFrom "cupcake"
  egg <- picFrom "egg"
  flour <- picFrom "flour"
  heat <- picFrom "heat"
  milk <- picFrom "milk"
  mix <- picFrom "mix"
  mixer <- picFrom "mixer"
  oil <- picFrom "oil"
  roller <- picFrom "roller"
  sprinkles <- picFrom "sprinkles"
  sugar <- picFrom "suggar"
  water <- picFrom "water"
  working <- picFrom "working"
  yeast <- picFrom "yeast"
  pure $ \case
    Asbestos -> asbestos
    Baguette -> baguette
    Banana -> banana
    Bowl -> bowl
    Bread -> bread
    Burned -> burned
    Butter -> butter
    Cake -> cake
    Candle -> candle
    Chocolate -> chocolate
    Coffee -> coffee
    Cookie -> cookie
    Cupcake -> cupcake
    Egg -> egg
    Flour -> flour
    Heat -> heat
    Milk -> milk
    Mix -> mix
    Mixer -> mixer
    Oil -> oil
    Roller -> roller
    Sprinkles -> sprinkles
    Sugar -> sugar
    Water -> water
    Working -> working
    Yeast -> yeast
