module Main (main) where

-- Gloss

-- OpenAL

import Control.Concurrent
import Control.Monad (void)
import Data (Bakery (..), Food (..))
import Data.IORef
-- External Files

import Data.Maybe
import Graphics.Gloss
import Graphics.Gloss.Interface.IO.Game
import Sound.ALUT
import System.Directory (doesFileExist)
import System.FilePath ((</>))
import System.IO.Unsafe

-- State
data GameState = GameState
  { debug :: !String,
    framecounter :: !Int,
    bakery :: !Bakery,
    showDebug :: !Bool
  }

-- File Management
findAsset :: FilePath -> IO (Maybe FilePath)
findAsset filename = do
  let paths = map (\dirpath -> dirpath </> filename) ["./assets", "/share/glossy-ball-demo/assets"]
  exists <- mapM doesFileExist paths
  return $ listToMaybe [path | (path, True) <- zip paths exists]

-- Graphics
windowWidth :: Int
windowWidth = 1280

windowHeight :: Int
windowHeight = 720

windowPosX :: Int
windowPosX = 10

windowPosY :: Int
windowPosY = 32

window :: Display
window = InWindow "BakingBad" (windowWidth, windowHeight) (windowPosX, windowPosY)

background :: Color
background = black

fps :: Int
fps = 60

initialGameState :: GameState
initialGameState =
  GameState
    { debug = "",
      framecounter = 0,
      bakery =
        Bakery
          { inventory = [Food, Food],
            funds = 100
          },
      showDebug = False
    }

textLine :: Int -> String -> Picture
textLine row str =
  Translate 0 (-yOffset) $ Scale 0.1 0.1 $ Color white $ Text str
  where
    lineHeight = 20
    yOffset = fromIntegral row * lineHeight

textLines :: [String] -> Picture
textLines strs = Pictures $ zipWith textLine [0 ..] strs

renderer :: GameState -> Picture
renderer state =
  Pictures
    [ Translate (-630) 335 $ Scale 0.2 0.2 $ Color white $ Text "Bakery:",
      Translate (-610) 310 $ textLines bakeryLines,
      if showDebug state
        then Translate (-630) debugY $ textLines debugLines
        else Blank
    ]
  where
    bakeryLines = ["Funds: " ++ show (funds $ bakery state), "Inventory:"] ++ itemLines
    itemLines = map (\food -> "  - " ++ show food) $ inventory $ bakery state
    debugLines =
      [ "DEBUG (F1)",
        "framecounter: " ++ show (framecounter state),
        "debug: " ++ debug state,
        "bakery: " ++ show (bakery state)
      ]
    debugY = 310 - 20 * fromIntegral (length bakeryLines + 1)

inputHandler :: Event -> GameState -> GameState
inputHandler (EventKey (SpecialKey KeyF1) Down _ _) state =
  state {showDebug = not $ showDebug state}
inputHandler _e state = state

iterator :: Float -> GameState -> IO GameState
iterator _deltaTime state = do
  return
    state
      { framecounter = framecounter state + 1
      }

gameloop :: IO ()
gameloop =
  playIO
    window
    background
    fps
    initialGameState
    (return . renderer)
    (\event gs -> return $ inputHandler event gs)
    iterator

-- Sound
soundBuffer :: IORef (Maybe Sound.ALUT.Buffer)
{-# NOINLINE soundBuffer #-}
soundBuffer = unsafePerformIO $ newIORef Nothing

waitUntilSoundPlaybackFinished :: Source -> IO ()
waitUntilSoundPlaybackFinished source = do
  state <- get (sourceState source)
  case state of
    Playing -> do
      threadDelay 10000 -- 10ms
      waitUntilSoundPlaybackFinished source
    _ -> return ()

playFile :: FilePath -> IO ()
playFile fileName = do
  mBuf <- readIORef soundBuffer
  buf <- case mBuf of
    Just b -> return b
    Nothing -> do
      b <- createBuffer (File fileName)
      writeIORef soundBuffer (Just b)
      return b
  source <- genObjectName
  buffer source $= Just buf
  Sound.ALUT.play [source]
  void $ forkIO $ do
    -- threadDelay 1000000 -- 1s
    waitUntilSoundPlaybackFinished source
    deleteObjectNames [source]

main :: IO ()
main = do
  withProgNameAndArgs runALUT $ \_progName _targs -> do
    maybePath <- findAsset "bounce.wav"
    case maybePath of
      Just path -> playFile path
      Nothing -> putStrLn "Some error string"
    gameloop
