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
  red,
  white,
 )

import Data.Map qualified as Map

import Layout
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
import Sprite (SpriteAsset (..))

import Data.Translation qualified as T
import Model qualified as M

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

drawSprite :: GameData -> SpriteAsset -> (Float, Float) -> Float -> Picture
drawSprite gameData asset (x, y) size =
  Translate x y $ Scale s s $ sprite gameData asset
  where
    s = size / 512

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

-- colors
wallColor, woodColor, shadedWoodColor :: Color
wallColor = makeColorI 205 205 205 255
woodColor = makeColorI 150 110 70 255
shadedWoodColor = makeColorI 110 72 40 255

-- placeholder calendar
calendar :: Picture
calendar =
  Pictures
    [ box white (x, y) (w, h)
    , box red (x, y + h / 2 - 12) (w, 24)
    , box (greyN 0.85) (x, y - 10) (40, 40)
    ]
  where
    (x, y) = areaCenter calendarArea
    (w, h) = areaSize calendarArea

-- tools
tools :: GameData -> Picture
tools gameData = Pictures $ zipWith tool [0 ..] [(Mixer, 0), (Kneading, 0)]
  where
    tool :: Int -> (SpriteAsset, Float) -> Picture
    tool i (asset, dy) = drawSprite gameData asset (x, tableTop - 20 + dy) 100
      where
        x = 150 + 110 * fromIntegral i

-- kitchen table
tableTop, tableHeight, tableBottom :: Float
tableTop = -100
tableHeight = 160
tableBottom = tableTop - tableHeight

-- shelf for ingredients
shelf :: GameData -> Picture
shelf gameData =
  Pictures
    $ [shelfBoard topShelfY, shelfBoard bottomShelfY]
      ++ zipWith (ingredientIcon topShelfY) [0 ..] top
      ++ zipWith (ingredientIcon bottomShelfY) [0 ..] bottom
  where
    (top, bottom) = splitAt perShelf (Map.toList (stockedIngredients gameData))

    ingredientIcon :: Float -> Int -> (Ingredient, Double) -> Picture
    ingredientIcon boardY i (ing, _amount) =
      drawSprite gameData (ingredientSprite (ingredientKind ing)) (x, boardY + 51) 90
      where
        x = -500 + 70 * fromIntegral i

shelfBoard :: Float -> Picture
shelfBoard y =
  Pictures
    [ box woodColor (shelfX, y) (shelfWidth, 12)
    , box shadedWoodColor (shelfX, y - 8) (shelfWidth, 4)
    ]

-- how many ingredients fit on shelf
perShelf :: Int
perShelf = 5

-- mapping ingredients to sprites
ingredientSprite :: M.IngredientKind -> SpriteAsset
ingredientSprite M.Flour = Flour
ingredientSprite M.Milk = Milk

box :: Color -> (Float, Float) -> (Float, Float) -> Picture
box c (x, y) (w, h) = Translate x y $ Color c $ rectangleSolid w h

bakingScreen :: GameData -> Picture
bakingScreen gameData =
  Pictures
    [ box wallColor (0, -20) (1280, 680)
    , calendar
    , shelf gameData
    , box woodColor (0, tableTop - tableHeight / 2) (1280, tableHeight)
    , box shadedWoodColor (0, tableBottom) (1280, 16)
    , tools gameData
    , drawSprite gameData Bowl (-60, tableTop + 60) 260
    ]

renderer :: GameState -> Picture
renderer TitleScreen = Blank
renderer (Bakery gameData) =
  Pictures
    [ bakingScreen gameData
    , gameScreen (gameData.translate T.UiBaking) gameData
    ]
renderer (Market gameData) =
  Pictures
    [ marketScreen gameData.translate
    , closeButton marketCloseArea
    , gameScreen (gameData.translate T.UiMarket) gameData
    ]
renderer (Selling gameData) = gameScreen (gameData.translate T.UiSelling) gameData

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
              ingredientName (translate gameData) (ingredientKind i)
                ++ " ("
                ++ show a
                ++ ")"
          )
        $ Map.toList
        $ selectedIngredients gameData

-- red square for closing the market screen
closeButton :: Area -> Picture
closeButton area =
  Pictures
    [ box red (x, y) (w, h)
    , Color white $ Line [(x - d, y - d), (x + d, y + d)]
    , Color white $ Line [(x - d, y + d), (x + d, y - d)]
    ]
  where
    (x, y) = areaCenter area
    (w, h) = areaSize area
    d = w / 4

-- marketscreen listing the ingredients for sale
marketScreen :: (T.StringId -> String) -> Picture
marketScreen translate =
  Pictures
    $ [ Translate 0 (-20) $ Color (greyN 0.2) $ rectangleSolid 700 560
      , Translate 0 (-20) $ Color white $ rectangleWire 700 560
      , Translate (-320) 210 $ Scale 0.3 0.3 $ Color white $ Text $ translate T.UiMarketplace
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
    , Translate 230 y buyButton
    ]
  where
    y = 140 - 70 * fromIntegral i
    name = ingredientName translate (ingredientKind ingredient)
    cost = price $ goodsField ingredient

-- button doesnt do anything as of right now, its just drawn.
buyButton :: Picture
buyButton =
  Pictures
    [ Color haskellPurple $ rectangleSolid 120 40
    , Color nixLightBlue $ rectangleWire 120 40
    , Translate (-19) (-9) $ Scale 0.18 0.18 $ Color white $ Text "Buy"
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
