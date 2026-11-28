module View where

import Graphics.Gloss (Color, Display (..), Picture (..), black, white)

import Data.Map qualified as Map

import Model (Food (..), GameData (..), GameState (..), Language (..), Translatable (..))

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

renderer :: GameState -> Picture
renderer TitleScreen = Blank
renderer (Bakery d) = gameScreen d
renderer (Market d) = gameScreen d
renderer (Selling d) = gameScreen d

gameScreen :: GameData -> Picture
gameScreen d =
  Pictures
    [ Translate (-630) 335 $ Scale 0.2 0.2 $ Color white $ Text "Bakery:"
    , Translate (-610) 310 $ textLines bakeryLines
    , if showDebug d
        then Translate (-630) debugY $ textLines debugLines
        else Blank
    ]
  where
    bakeryLines = ["Funds: " ++ show (funds d), "Inventory:"] ++ itemLines
    itemLines = map (\(food, n) -> "  - " ++ foodName food ++ " x" ++ show n) $ Map.toList $ inventory d
    foodName food = Map.findWithDefault "?" English $ translate $ foodKind food
    debugLines =
      [ "DEBUG (F1)"
      , "frameCounter: " ++ show (frameCounter d)
      , "funds: " ++ show (funds d)
      ]
    debugY = 310 - 20 * fromIntegral (length bakeryLines + 1)
