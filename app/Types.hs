module Types where

import Graphics.Gloss

-- | Position in 2D space
type Position = (Float, Float)

-- | The player character
data Player = Player
  { playerPos :: Position
  , playerHealth :: Int
  , playerScore :: Int
  } deriving (Show)

-- | Tile types in the dungeon
data Tile
  = Floor
  | Wall
  | Treasure
  | Empty
  deriving (Eq, Show)

-- | Enemy with position and state
data Enemy = Enemy
  { enemyPos :: Position
  , enemyHealth :: Int
  , enemyTarget :: Maybe Position  -- Current target position
  } deriving (Show)

-- | The entire game state
data GameState = GameState
  { gamePlayer :: Player
  , gameDungeon :: [[Tile]]        -- 2D grid of tiles
  , gameEnemies :: [Enemy]
  , gameLevel :: Int
  , gamePaused :: Bool
  } deriving (Show)

-- | Constants
tileSize :: Float
tileSize = 30.0

playerSpeed :: Float
playerSpeed = 5.0

-- | Initial game state
initialState :: GameState
initialState = GameState
  { gamePlayer = Player
      { playerPos = (0, 0)
      , playerHealth = 100
      , playerScore = 0
      }
  , gameDungeon = emptyDungeon
  , gameEnemies = []
  , gameLevel = 1
  , gamePaused = False
  }

-- | Create an empty dungeon (just for Phase 1)
emptyDungeon :: [[Tile]]
emptyDungeon = replicate 20 (replicate 20 Floor)
