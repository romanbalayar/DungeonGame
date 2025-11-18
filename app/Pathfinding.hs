module Pathfinding where

import Types
import Data.Maybe (listToMaybe)
import qualified Data.Set as Set
import qualified Data.Map as Map

-- | A* pathfinding algorithm
-- This is a placeholder - will be fully implemented in Phase 5
astar :: [[Tile]]       -- The dungeon grid
      -> Position       -- Start position
      -> Position       -- Goal position
      -> Maybe [Position]  -- Path from start to goal
astar dungeon start goal =
  -- TODO: Implement A* algorithm
  -- For now, return a simple direct path
  Nothing

-- | Calculate heuristic (Manhattan distance)
heuristic :: Position -> Position -> Float
heuristic (x1, y1) (x2, y2) = abs (x1 - x2) + abs (y1 - y2)

-- | Get neighbors of a position in the grid
neighbors :: [[Tile]] -> Position -> [Position]
neighbors dungeon (x, y) =
  [ (nx, ny)
  | (dx, dy) <- [(-1, 0), (1, 0), (0, -1), (0, 1)]  -- 4 directions
  , let nx = x + dx * tileSize
  , let ny = y + dy * tileSize
  , isWalkable dungeon (nx, ny)
  ]

-- | Check if a position is walkable (not a wall)
isWalkable :: [[Tile]] -> Position -> Bool
isWalkable dungeon (x, y) =
  let col = floor ((x + 300) / tileSize)
      row = floor ((300 - y) / tileSize)
  in row >= 0 && row < length dungeon &&
     col >= 0 && col < length (head dungeon) &&
     dungeon !! row !! col /= Wall

-- | Reconstruct path from came-from map
reconstructPath :: Map.Map Position Position -> Position -> Position -> [Position]
reconstructPath cameFrom start current
  | current == start = [start]
  | otherwise = case Map.lookup current cameFrom of
      Just prev -> reconstructPath cameFrom start prev ++ [current]
      Nothing -> []
