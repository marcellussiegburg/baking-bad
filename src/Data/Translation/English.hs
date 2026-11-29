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
  UiBaking -> "Baking"
  UiBuy -> "Buy"
  UiFunds -> "Funds"
  UiMarket -> "Market"
  UiMarketplace -> "Marketplace"
  UiSelling -> "Selling"
