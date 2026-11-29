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
  Salescounter -> "Försäljingsdisk"
  BtnBuy -> "Köp"
  BtnSell -> "Sälj"
  Baking -> "Bakna??"
  Selling -> "??"
  Buying -> "Köpa"
  Funds -> "??"
