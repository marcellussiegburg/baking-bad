module Layout (
  Area (..),
  calendarArea,
  isInside,
  shelfX,
  shelfWidth,
  topShelfY,
  bottomShelfY,
  shelfAreas,
  marketCloseArea,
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

-- area for the two shelves
shelfAreaAt :: Float -> Area
shelfAreaAt y = Area (shelfX, y - 9) (shelfWidth, 30)

shelfAreas :: [Area]
shelfAreas = map shelfAreaAt [topShelfY, bottomShelfY]

-- x to close tha market
marketCloseArea :: Area
marketCloseArea = Area (322, 232) (36, 36)

-- is the point inside the area?
isInside :: (Float, Float) -> Area -> Bool
isInside (px, py) area =
  abs (px - cx) <= w / 2 && abs (py - cy) <= h / 2
  where
    (cx, cy) = areaCenter area
    (w, h) = areaSize area
