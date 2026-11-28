module View where

import Graphics.Gloss (Color, Display (..), Picture (..), black)

import Model (GameState)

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

renderer :: GameState -> Picture
renderer _ = Blank
