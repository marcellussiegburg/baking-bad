module Data.Language.Swedish (
  swedish,
) where

import Data.Language

swedish :: StringId -> String
swedish = \case
  Cake -> "Tårta"
  Charred -> "svartbränd"
  Flour -> "Mjöl"
  Milk -> "Mjölk"
