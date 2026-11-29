module Layout (
  Area (..),
  calendarArea,
  isInside,
  shelfX,
  shelfWidth,
  topShelfY,
  bottomShelfY,
  shelfAreas,
) where

data Area = Area
  { areaCenter :: (Float, Float)
  , areaSize :: (Float, Float)
  }

calendarArea :: Area
calendarArea = Area (500, 200) (110, 130)

-- shelves: board centre x, board width, and the height of each board
shelfX, shelfWidth, topShelfY, bottomShelfY :: Float
shelfX = -360
shelfWidth = 420
topShelfY = 195
bottomShelfY = 60

{- | Clickable area of one shelf board. It stops at the top of the board, where
the ingredients stand, so it never overlaps them, and reaches a bit below the
board so it is not too thin to click.
-}
shelfAreaAt :: Float -> Area
shelfAreaAt y = Area (shelfX, y - 9) (shelfWidth, 30)

shelfAreas :: [Area]
shelfAreas = map shelfAreaAt [topShelfY, bottomShelfY]

-- is the point inside the area?
isInside :: (Float, Float) -> Area -> Bool
isInside (px, py) area =
  abs (px - cx) <= w / 2 && abs (py - cy) <= h / 2
  where
    (cx, cy) = areaCenter area
    (w, h) = areaSize area
