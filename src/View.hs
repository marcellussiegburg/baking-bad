module View where

import Data.List (intercalate, sortBy)
import Data.Ord (comparing)
import Graphics.Gloss (
  Color,
  Display (..),
  Picture (..),
  black,
  greyN,
  makeColorI,
  orange,
  rectangleSolid,
  rectangleWire,
  white,
 )

import Data.Map qualified as Map

import Model (
  Food (..),
  GameData (..),
  GameState (..),
  GoodsField (..),
  Ingredient (..),
  Language (..),
  Translatable (..),
  flour,
  milk,
 )

-- Graphics
windowWidth :: Int
windowWidth = 1280

windowHeight :: Int
windowHeight = 720

windowPosX :: Int
windowPosX = 10

windowPosY :: Int
windowPosY = 32

window :: Display
window = InWindow "BakingBad" (windowWidth, windowHeight) (windowPosX, windowPosY)

background :: Color
background = black

textLine :: Int -> String -> Picture
textLine row str =
  Translate 0 (-yOffset) $ Scale 0.1 0.1 $ Color white $ Text str
  where
    lineHeight = 20
    yOffset = fromIntegral row * lineHeight

textLines :: [String] -> Picture
textLines strs = Pictures $ zipWith textLine [0 ..] strs

hud :: String -> GameData -> Picture
hud phase gameData =
  Pictures
    $ [ Translate 0 340 $ Color (greyN 0.15) $ rectangleSolid 1280 40
      , Translate (-625) 331 $ Scale 0.18 0.18 $ Color white $ Text phase
      , Translate 450 331 $ Scale 0.18 0.18 $ Color white $ Text fundsText
      ]
      ++ zipWith placeIcon [0 ..] (Map.toList $ inventory gameData)
  where
    fundsText = "Funds: " ++ show (funds gameData)

    placeIcon :: Int -> (Food, Int) -> Picture
    placeIcon i item = Translate (-200 + 80 * fromIntegral i) 340 $ inventoryIcon item

inventoryIcon :: (Food, Int) -> Picture
inventoryIcon (_food, count) =
  Pictures
    [ Color orange $ rectangleSolid 24 24
    , Translate 18 (-6) $ Scale 0.12 0.12 $ Color white $ Text $ "x" ++ show count
    ]

renderer :: GameState -> Picture
renderer TitleScreen = Blank
renderer (Bakery gameData) = gameScreen "Baking" gameData
renderer (Market gameData) = Pictures [marketScreen, gameScreen "Market" gameData]
renderer (Selling gameData) = Pictures [sellingScreen gameData, gameScreen "Selling" gameData]

gameScreen :: String -> GameData -> Picture
gameScreen phase gameData =
  Pictures
    [ hud phase gameData
    , if showDebug gameData
        then Translate (-630) 300 $ textLines $ debugLines phase gameData
        else Blank
    ]

menuBackground :: Picture
menuBackground = Translate 0 (-20) $ Color (greyN 0.2) $ rectangleSolid 700 560

menuBorder :: Picture
menuBorder = Translate 0 (-20) $ Color white $ rectangleWire 700 560

menuHeading :: String -> Picture
menuHeading caption =
  Pictures
    [ Translate (-320) 210 $ Scale 0.3 0.3 $ Color white $ Text caption
    , Color white $ Line [(-330, 195), (330, 195)]
    ]

button :: String -> Picture
button caption =
  Pictures
    [ Color haskellPurple $ rectangleSolid 120 40
    , Color nixLightBlue $ rectangleWire 120 40
    , Translate (-19) (-9) $ Scale 0.18 0.18 $ Color white $ Text caption
    ]

ingredientPlaceholder :: Float -> Picture
ingredientPlaceholder y = Translate (-290) y $ Color orange $ rectangleSolid 40 40

foodGoodsField :: Food -> GoodsField
foodGoodsField Food {goodsField = gf} = gf

ingredientGoodsField :: Ingredient -> GoodsField
ingredientGoodsField Ingredient {goodsField = gf} = gf

asIcon :: GameData -> Food -> Picture
asIcon gameData food = Scale 0.08 0.08 $ sprite gameData icon
  where
    icon = asset $ foodGoodsField food

marketIngredients :: [Ingredient]
marketIngredients = [flour, milk]

-- marketscreen listing the ingredients for sale
marketScreen :: Picture
marketScreen =
  Pictures
    $ [ menuBackground
      , menuBorder
      , menuHeading "Marketplace"
      ]
      ++ zipWith marketRow [0 ..] marketIngredients

marketRow :: Int -> Ingredient -> Picture
marketRow i ingredient =
  Pictures
    [ ingredientPlaceholder y
    , Translate (-250) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text name
    , Translate (-20) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text $ show cost
    , Translate 230 y buyButton
    ]
  where
    y = 140 - 70 * fromIntegral i
    name = englishName $ ingredientKind ingredient
    cost = price $ ingredientGoodsField ingredient

buyButton :: Picture
buyButton = button "Buy"

sellButton :: Picture
sellButton = button "Sell"

sellingRow :: GameData -> Int -> Food -> Picture
sellingRow gameData index food =
  Pictures
    [ Translate (-290) y $ asIcon gameData food
    , Translate (-250) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text name
    , Translate (-20) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text $ show cost
    , Translate 230 y sellButton
    ]
  where
    y = 140 - 70 * fromIntegral index
    name = englishName $ foodKind food
    cost = price $ foodGoodsField food

sellingRows :: GameData -> Map.Map Food Int -> Picture
sellingRows gameData inventory = Pictures $ zipWith (sellingRow gameData) [0 ..] sortedFoods
  where
    sortedFoods = map fst $ sortBy (comparing snd) (Map.toList inventory)

sellingScreen :: GameData -> Picture
sellingScreen gameData =
  Pictures
    [ menuBackground
    , menuBorder
    , menuHeading "Selling"
    , sellingRows gameData (inventory gameData)
    ]

-- haskell and nix color theme
haskellPurple, nixLightBlue :: Color
haskellPurple = makeColorI 94 80 134 255 -- #5E5086
nixLightBlue = makeColorI 126 186 228 255 -- #7EBAE4

-- using englishName as a placeholder, can be replaced with language settings once that is
-- added

englishName :: Translatable a => a -> String
englishName x = Map.findWithDefault "?" English $ translate x

-- Everything in the game data, one line per field.
debugLines :: String -> GameData -> [String]
debugLines phase gameData =
  [ "DEBUG (F1)"
  , "phase: " ++ phase
  , "frameCounter: " ++ show (frameCounter gameData)
  , "funds: " ++ show (funds gameData)
  , "inventory: " ++ commaList (map foodEntry $ Map.toList $ inventory gameData)
  , "stockedIngredients: "
      ++ commaList (map stockEntry $ Map.toList $ stockedIngredients gameData)
  , "selectedIngredients: "
      ++ commaList (map ingredientEntry $ Map.toList $ selectedIngredients gameData)
  , "currentDough: " ++ "some dough" -- fix this to actually display the dough!
  ]
  where
    foodEntry (food, count) = englishName (foodKind food) ++ " x" ++ show count
    stockEntry (ingredient, count) =
      englishName (ingredientKind ingredient) ++ " x" ++ show count ++ " " ++ statsText ingredient
    ingredientEntry (ingredient, count) =
      englishName (ingredientKind ingredient) ++ " x" ++ show count ++ " " ++ statsText ingredient

    statsText :: Ingredient -> String
    statsText ingredient =
      "{"
        ++ intercalate ", " (map statEntry $ Map.toList (ingredientStats ingredient))
        ++ "}"
    statEntry (key, value) = show key ++ ": " ++ show value

    commaList [] = "(none)"
    commaList entries = intercalate ", " entries
