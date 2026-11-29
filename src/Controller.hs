{-# LANGUAGE OverloadedLists #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE RecordWildCards #-}

module Controller (inputHandler, iterator) where

import Data.Map (
  adjust,
  delete,
  foldrWithKey,
  insertWith,
  keys,
  unionWith,
  update,
  (!?),
 )
import Graphics.Gloss.Interface.IO.Game (
  Event (..),
  Key (..),
  KeyState (..),
  MouseButton (..),
  SpecialKey (..),
 )

import Data.Map qualified as Map

import Layout (calendarArea, isInside, marketCloseArea, shelfAreas)
import Model (
  Dough (..),
  Food (..),
  GameData (..),
  GameState (..),
  GoodsField (..),
  Ingredient (..),
  addIngredient,
  bake,
  emptyDough,
  flour,
  milk,
  useWhisk,
 )

inputHandler :: Event -> GameState -> GameState
inputHandler (EventKey (SpecialKey KeyF1) Down _ _) state =
  modifyGameData (\d -> d {showDebug = not $ showDebug d}) state
inputHandler (EventMotion mousePos) (Bakery state) =
  Bakery $ state {mousePosition = mousePos}
inputHandler (EventKey (SpecialKey KeyF2) Down _ _) state =
  switchState (const TitleScreen) state
inputHandler (EventKey (SpecialKey KeyF3) Down _ _) state =
  switchState Bakery state
inputHandler (EventKey (SpecialKey KeyF4) Down _ _) state =
  switchState Market state
inputHandler (EventKey (SpecialKey KeyF5) Down _ _) state =
  switchState Selling state
inputHandler (EventKey (Char 's') _ _ _) (Selling state) = Selling $ case keys (inventory state) of
  (food : _) -> sell state food
  [] -> state
inputHandler (EventKey (Char 'b') _ _ _) (Bakery state) =
  Bakery $ bakeSomething state
inputHandler (EventKey (Char 'w') _ _ _) (Bakery state) =
  Bakery $ whiskDough state
-- dummies
inputHandler (EventKey (Char 'z') _ _ _) (Market state) =
  Market $ buyIngredient state undefined undefined
inputHandler (EventKey (Char 'm') _ _ _) (Bakery state)
  | Just n <- Map.lookup milk state.stockedIngredients
  , n > 5 =
      Bakery $ selectIngredient state milk 5
  | otherwise =
      Bakery state
inputHandler (EventKey (Char 'f') _ _ _) (Bakery state)
  | Just n <- Map.lookup flour state.stockedIngredients
  , n > 20 =
      Bakery $ selectIngredient state flour 20
  | otherwise =
      Bakery state
inputHandler (EventKey (Char 'x') _ _ _) (Bakery state) =
  Bakery $ clearSelection state
inputHandler (EventKey (Char 'y') _ _ _) (Bakery state) =
  Bakery $ addSelectionToDough state
inputHandler (EventKey (Char 'c') _ _ _) (Bakery state) =
  Bakery $ tossDough state
-- mouse events
inputHandler (EventKey (MouseButton LeftButton) Down _ pos) (Bakery state)
  | isInside pos calendarArea = Selling state
  | any (isInside pos) shelfAreas = Market state
  | otherwise = Bakery state
inputHandler (EventKey (MouseButton LeftButton) Down _ pos) (Selling state)
  | isInside pos marketCloseArea = Bakery state
  | otherwise = Selling state
inputHandler (EventKey (MouseButton LeftButton) Down _ pos) (Market state)
  | isInside pos marketCloseArea = Bakery state
  | otherwise = Market state
inputHandler _e state = state

-- | Apply a change to the game data, whichever phase we are in.
modifyGameData :: (GameData -> GameData) -> GameState -> GameState
modifyGameData _ TitleScreen = TitleScreen
modifyGameData f (Bakery d) = Bakery $ f d
modifyGameData f (Market d) = Market $ f d
modifyGameData f (Selling d) = Selling $ f d

-- TODO: GameState can't get back out of TitleScreen, because the GameData gets lost there
switchState :: (GameData -> GameState) -> GameState -> GameState
switchState _ TitleScreen = TitleScreen
switchState s (Bakery d) = s d
switchState s (Market d) = s d
switchState s (Selling d) = s d

iterator :: Float -> GameState -> IO GameState
iterator _deltaTime TitleScreen = pure TitleScreen
iterator _deltaTime (Bakery state) = do
  pure
    $ Bakery
    $ state
      { frameCounter = frameCounter state + 1
      }
iterator _deltaTime (Market state) = do
  pure
    $ Market
    $ state
      { frameCounter = frameCounter state + 1
      }
iterator _deltaTime (Selling state) = do
  pure
    $ Selling
    $ state
      { frameCounter = frameCounter state + 1
      }

buyIngredient :: GameData -> Ingredient -> Double -> GameData
buyIngredient state@GameData {..} ingredient amount
  | funds < amount * price ingredient.goodsField = state
  | otherwise =
      state
        { funds = funds - amount
        , stockedIngredients = insertWith (+) ingredient amount stockedIngredients
        }

sell :: GameData -> Food -> GameData
sell gameData food =
  gameData
    { inventory =
        update
          (\amount -> if amount < 1 then Nothing else Just $ amount - 1)
          food
          $ inventory gameData
    , funds = funds gameData + price food.goodsField
    }

selectIngredient :: GameData -> Ingredient -> Double -> GameData
selectIngredient state@GameData {..} ingredient amount = case stockedIngredients !? ingredient of
  Nothing -> state
  Just howMuch
    | howMuch < amount ->
        state
          { stockedIngredients = adjust (subtract amount) ingredient stockedIngredients
          , selectedIngredients = insertWith (+) ingredient amount selectedIngredients
          }
    | otherwise ->
        state
          { stockedIngredients = delete ingredient stockedIngredients
          , selectedIngredients = insertWith (+) ingredient howMuch selectedIngredients
          }

addSelectionToDough :: GameData -> GameData
addSelectionToDough state@GameData {..} =
  state
    { currentDough =
        foldrWithKey
          addIngredient
          currentDough
          selectedIngredients
    , selectedIngredients = []
    }

bakeSomething :: GameData -> GameData
bakeSomething state@GameData {..}
  | Dough ingredients _ <- currentDough, null ingredients = state
  | otherwise =
      state
        { currentDough = emptyDough
        , inventory = Map.insertWith (+) (bake currentDough) 1 inventory
        }

whiskDough :: GameData -> GameData
whiskDough state@GameData {} =
  state {currentDough = useWhisk 0.5 state.currentDough}

clearSelection :: GameData -> GameData
clearSelection state@GameData {..} =
  state
    { stockedIngredients = unionWith (+) selectedIngredients stockedIngredients
    , selectedIngredients = []
    }

tossDough :: GameData -> GameData
tossDough state =
  state
    { currentDough = emptyDough
    }
