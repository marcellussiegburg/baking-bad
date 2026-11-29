module Data.Translation.German (
  german,
) where

import Data.Translation

german :: StringId -> String
german = \case
  Cake -> "Kuchen"
  Charred -> "verbrannt"
  Flour -> "Mehl"
  Milk -> "Milch"
  UiBaking -> "Backen"
  UiBuy -> "kaufen"
  UiFunds -> "Kapital"
  UiMarket -> "Markt"
  UiMarketplace -> "Marktplatz"
  UiSelling -> "Verkaufen"
