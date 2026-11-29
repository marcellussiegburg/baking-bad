module Data.Language.English (
  english,
) where

import Data.Language

english :: StringId -> String
english = \case
  Cake -> "cake"
  Charred -> "charred"
  Flour -> "flour"
  Milk -> "milk"
