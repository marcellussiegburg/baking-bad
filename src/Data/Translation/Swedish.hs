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
  UiBaking -> error "UiBaking is not defined for language swedish."
  UiBuy -> error "UiBuy is not defined for language swedish."
  UiFunds -> error "UiFunds is not defined for language swedish."
  UiMarket -> error "UiMarket is not defined for language swedish."
  UiMarketplace -> error "UiMarketplace is not defined for language swedish."
  UiSelling -> error "UiSelling is not defined for language swedish."
