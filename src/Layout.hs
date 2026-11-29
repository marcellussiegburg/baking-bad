module Layout (
  Area (..),
  calendarArea,
  isInside,
) where

data Area = Area
  { areaCenter :: (Float, Float)
  , areaSize :: (Float, Float)
  }

calendarArea :: Area
calendarArea = Area (500, 200) (110, 130)

-- is the point inside the area?
isInside :: (Float, Float) -> Area -> Bool
isInside (px, py) area =
  abs (px - cx) <= w / 2 && abs (py - cy) <= h / 2
  where
    (cx, cy) = areaCenter area
    (w, h) = areaSize area
