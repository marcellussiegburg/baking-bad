module Data.Translation.English (
  english,
) where

import Data.Translation

english :: StringId -> String
english = \case
  Cake -> "cake"
  Charred -> "charred"
  Flour -> "flour"
  Milk -> "milk"
  Marketplace -> "Marketplace"
  Salescounter -> "Counter"
  BtnBuy -> "buy"
  BtnSell -> "sell"
  Baking -> "Baking"
  Selling -> "Selling"
  Buying -> "Buying"
  Funds -> "Funds"
