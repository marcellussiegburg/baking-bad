module Layout (
  Area (..),
  calendarArea,
) where

data Area = Area
  { areaCenter :: (Float, Float)
  , areaSize :: (Float, Float)
  }

calendarArea :: Area
calendarArea = Area (500, 200) (110, 130)
