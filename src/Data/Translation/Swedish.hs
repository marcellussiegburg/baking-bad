module Data.Translation.Swedish (
  swedish,
) where

import Data.Translation

swedish :: StringId -> String
swedish = \case
  Cake -> "Tårta"
  Charred -> "svartbränd"
  Flour -> "Mjöl"
  Milk -> "Mjölk"
  Marketplace -> "Marknad"
  Salescounter -> "Försäljningsdisk"
  BtnBuy -> "Köp"
  BtnSell -> "Sälj"
  Baking -> "Bakning"
  Selling -> "Försäljning"
  Buying -> "Inköp"
  Funds -> "Pengar"
