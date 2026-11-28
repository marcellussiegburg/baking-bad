module View where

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

import Model (Food, GameData (..), GameState (..))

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
      , Translate 450 331 $ Scale 0.18 0.18 $ Color white $ Text $ "Funds: " ++ show (funds gameData)
      ]
      ++ zipWith placeIcon [0 ..] (Map.toList $ inventory gameData)
  where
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
        then Translate (-630) 300 $ textLines debugLines
        else Blank
    ]
  where
    debugLines =
      [ "DEBUG (F1)"
      , "frameCounter: " ++ show (frameCounter gameData)
      , "funds: " ++ show (funds gameData)
      ]
