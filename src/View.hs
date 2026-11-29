{-# LANGUAGE OverloadedRecordDot #-}

module View where

import Data.List (intercalate)
import Graphics.Gloss (
  Color,
  Display (..),
  Picture (..),
  black,
  greyN,
  orange,
  rectangleSolid,
  white,
 )

import Data.Map qualified as Map

import Model (
  Food (..),
  GameData (..),
  GameState (..),
  Ingredient (..),
  Language (..),
  Translatable (..),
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
renderer (Market gameData) = gameScreen "Market" gameData
renderer (Selling gameData) = gameScreen "Selling" gameData

gameScreen :: String -> GameData -> Picture
gameScreen phase gameData =
  Pictures
    [ hud phase gameData
    , if showDebug gameData
        then Translate (-630) 300 $ textLines $ debugLines phase gameData
        else Blank
    ]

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
    -- english name since the game has no language setting yet
    name :: Translatable a => a -> String
    name x = Map.findWithDefault "?" English $ translate x

    foodEntry (food, count) = name (foodKind food) ++ " x" ++ show count
    stockEntry (ingredient, count) =
      name (ingredientKind ingredient) ++ " x" ++ show count ++ " " ++ statsText ingredient
    ingredientEntry (ingredient, amount) =
      name (ingredientKind ingredient) ++ " (" ++ show amount ++ ") " ++ statsText ingredient

    statsText :: Ingredient -> String
    statsText ingredient =
      "{"
        ++ intercalate ", " (map statEntry $ Map.toList (ingredientStats ingredient))
        ++ "}"
    statEntry (key, value) = show key ++ ": " ++ show value

    commaList [] = "(none)"
    commaList entries = intercalate ", " entries
