module Main where

import Graphics.Gloss
import Graphics.Gloss.Interface.Pure.Game
import Types
import Game
import Rendering

-- | Window configuration
window :: Display
window = InWindow "Dungeon Explorer" (800, 600) (100, 100)

-- | Background color
background :: Color
background = black

-- | Frames per second
fps :: Int
fps = 60

-- | Main entry point
main :: IO ()
main = play
  window          -- Window display mode
  background      -- Background color
  fps             -- Frames per second
  initialState    -- Initial game state
  render          -- Render function
  handleInput     -- Input handling function
  update          -- Update function
