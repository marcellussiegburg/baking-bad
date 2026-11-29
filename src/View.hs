{-# LANGUAGE OverloadedRecordDot #-}

module View where

import Data.List (intercalate)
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

import qualified Data.Translation as T (StringId(..))

import Model (
  Food (foodKind),
  GameData (..),
  GameState (..),
  GoodsField (..),
  Ingredient (..),
  flour,
  foodName,
  ingredientName,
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
    fundsText = (gameData.translate T.Funds) ++ ": " ++ show (funds gameData)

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
renderer (Bakery gameData) = gameScreen (gameData.translate T.Baking) gameData
renderer (Market gameData) =
  Pictures
    [ marketScreen gameData.translate
    , gameScreen (gameData.translate T.Buying) gameData
    ]
renderer (Selling gameData) = gameScreen (gameData.translate T.Selling) gameData

gameScreen :: String -> GameData -> Picture
gameScreen phase gameData =
  Pictures
    [ hud phase gameData
    , if showDebug gameData
        then Translate (-630) 300 $ textLines $ debugLines phase gameData
        else Blank
    , -- Offset from cursor tip
      Translate (-40) (-50)
        $ uncurry Translate (mousePosition gameData)
        $ Scale 0.2 0.2
        $ Color (greyN 0.2)
        $ Text selectInfo
    ]
  where
    selectInfo =
      intercalate ", "
        $ map
          ( \(i, a) ->
              ingredientName (gameData.translate) (ingredientKind i)
                ++ " ("
                ++ show a
                ++ ")"
          )
        $ Map.toList
        $ selectedIngredients gameData

-- marketscreen listing the ingredients for sale
marketScreen :: (T.StringId -> String) -> Picture
marketScreen translate =
  Pictures
    $ [ Translate 0 (-20) $ Color (greyN 0.2) $ rectangleSolid 700 560
      , Translate 0 (-20) $ Color white $ rectangleWire 700 560
      , Translate (-320) 210 $ Scale 0.3 0.3 $ Color white $ Text $ translate T.Marketplace
      , Color white $ Line [(-330, 195), (330, 195)]
      ]
      ++ zipWith (marketRow translate) [0 ..] marketIngredients

marketIngredients :: [Ingredient]
marketIngredients = [flour, milk]

marketRow :: (T.StringId -> String) -> Int -> Ingredient -> Picture
marketRow translate i ingredient =
  Pictures
    [ Translate (-290) y $ Color orange $ rectangleSolid 40 40
    , Translate (-250) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text name
    , Translate (-20) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text $ show cost
    , Translate 230 y $ buyButton translate
    ]
  where
    y = 140 - 70 * fromIntegral i
    name = ingredientName translate (ingredientKind ingredient)
    cost = price $ goodsField ingredient

-- button doesnt do anything as of right now, its just drawn.
buyButton :: (T.StringId -> String) -> Picture
buyButton translate =
  Pictures
    [ Color haskellPurple $ rectangleSolid 120 40
    , Color nixLightBlue $ rectangleWire 120 40
    , Translate (-19) (-9) $ Scale 0.18 0.18 $ Color white $ Text $ translate T.BtnBuy
    ]

-- haskell and nix color theme
haskellPurple, nixLightBlue :: Color
haskellPurple = makeColorI 94 80 134 255 -- #5E5086
nixLightBlue = makeColorI 126 186 228 255 -- #7EBAE4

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
    translate = gameData.translate
    foodEntry (food, count) = foodName translate (foodKind food) ++ " x" ++ show count
    stockEntry (ingredient, count) =
      ingredientName translate (ingredientKind ingredient)
        ++ " x"
        ++ show count
        ++ " "
        ++ statsText ingredient
    ingredientEntry (ingredient, count) =
      ingredientName translate (ingredientKind ingredient)
        ++ " x"
        ++ show count
        ++ " "
        ++ statsText ingredient

    statsText :: Ingredient -> String
    statsText ingredient =
      "{"
        ++ intercalate ", " (map statEntry $ Map.toList (ingredientStats ingredient))
        ++ "}"
    statEntry (key, value) = show key ++ ": " ++ show value

    commaList [] = "(none)"
    commaList entries = intercalate ", " entries
