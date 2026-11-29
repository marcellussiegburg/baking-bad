{-# LANGUAGE OverloadedRecordDot #-}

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
  rectangleSolid,
  rectangleWire,
  red,
  white,
 )

import Data.Map qualified as Map

import Layout
import Model (
  Food (..),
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

import Data.Translation qualified as T (StringId (..))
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
    fundsText = gameData.translate T.Funds ++ ": " ++ show (funds gameData)

    placeIcon :: Int -> (Food, Int) -> Picture
    placeIcon i item = Translate (-200 + 80 * fromIntegral i) 340 $ inventoryIcon gameData item

inventoryIcon :: GameData -> (Food, Int) -> Picture
inventoryIcon gameData (food, count) =
  Pictures
    [ asIcon gameData food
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
    , gameScreen T.Baking gameData
    ]
renderer (Market gameData) =
  Pictures
    [ bakingScreen gameData
    , marketScreen gameData
    , gameScreen T.Buying gameData
    , closeButton marketCloseArea
    ]
renderer (Selling gameData) =
  Pictures
    [ bakingScreen gameData
    , sellingScreen gameData
    , gameScreen T.Selling gameData
    ]

gameScreen :: T.StringId -> GameData -> Picture
gameScreen phaseId gameData =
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
    phase = gameData.translate phaseId
    selectInfo =
      intercalate ", "
        $ map
          ( \(i, a) ->
              ingredientName gameData.translate (ingredientKind i)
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

menuBackground :: Picture
menuBackground = Translate 0 (-20) $ Color (greyN 0.2) $ rectangleSolid 700 560

menuBorder :: Picture
menuBorder = Translate 0 (-20) $ Color white $ rectangleWire 700 560

menuHeading :: (T.StringId -> String) -> T.StringId -> Picture
menuHeading translate caption =
  Pictures
    [ Translate (-320) 210 $ Scale 0.3 0.3 $ Color white $ Text $ translate caption
    , Color white $ Line [(-330, 195), (330, 195)]
    ]

button :: T.StringId -> (T.StringId -> String) -> Picture
button label translate =
  Pictures
    [ Color haskellPurple $ rectangleSolid 120 40
    , Color nixLightBlue $ rectangleWire 120 40
    , Translate (-19) (-9) $ Scale 0.18 0.18 $ Color white $ Text $ translate label
    ]

-- haskell and nix color theme
haskellPurple, nixLightBlue :: Color
haskellPurple = makeColorI 94 80 134 255 -- #5E5086
nixLightBlue = makeColorI 126 186 228 255 -- #7EBAE4

foodGoodsField :: Food -> GoodsField
foodGoodsField Food {goodsField = gf} = gf

ingredientGoodsField :: Ingredient -> GoodsField
ingredientGoodsField Ingredient {goodsField = gf} = gf

asIcon :: GameData -> Food -> Picture
asIcon gameData food = Scale 0.08 0.08 $ sprite gameData icon
  where
    icon = asset $ foodGoodsField food

ingredientIcon' :: GameData -> Ingredient -> Picture
ingredientIcon' gameData ingredient = Scale 0.08 0.08 $ sprite gameData icon
  where
    icon = asset ingredient.goodsField

marketIngredients :: [Ingredient]
marketIngredients = [flour, milk]

-- marketscreen listing the ingredients for sale
marketScreen :: GameData -> Picture
marketScreen gameData =
  Pictures
    $ [ menuBackground
      , menuBorder
      , menuHeading gameData.translate T.Marketplace
      , closeButton marketCloseArea
      ]
      ++ zipWith (marketRow gameData) [0 ..] marketIngredients

marketRow :: GameData -> Int -> Ingredient -> Picture
marketRow gameData i ingredient =
  Pictures
    [ Translate (-290) y $ ingredientIcon' gameData ingredient
    , Translate (-250) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text name
    , Translate (-20) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text $ show cost
    , Translate 230 y $ buyButton gameData.translate
    ]
  where
    y = 140 - 70 * fromIntegral i
    name = ingredientName gameData.translate (ingredientKind ingredient)
    cost = price ingredient.goodsField

sellButton :: (T.StringId -> String) -> Picture
sellButton = button T.BtnSell

buyButton :: (T.StringId -> String) -> Picture
buyButton = button T.BtnBuy

-- button doesn't do anything as of right now, its just drawn.
sellingRow :: GameData -> Int -> Food -> Picture
sellingRow gameData index food =
  Pictures
    [ Translate (-290) y $ asIcon gameData food
    , Translate (-250) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text name
    , Translate (-20) (y - 10) $ Scale 0.2 0.2 $ Color white $ Text $ show cost
    , Translate 230 y $ sellButton gameData.translate
    ]
  where
    y = 140 - 70 * fromIntegral index
    name = foodName gameData.translate food.foodKind
    cost = price $ foodGoodsField food

sellingRows :: GameData -> Picture
sellingRows gameData =
  Pictures $ zipWith (sellingRow gameData) [0 ..] sortedFoods
  where
    sortedFoods = map fst $ sortBy (comparing snd) (Map.toList gameData.inventory)

sellingScreen :: GameData -> Picture
sellingScreen gameData =
  Pictures
    [ menuBackground
    , menuBorder
    , closeButton marketCloseArea
    , menuHeading gameData.translate T.Selling
    , sellingRows gameData
    ]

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
