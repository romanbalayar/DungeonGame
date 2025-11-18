module Rendering where

import Graphics.Gloss
import Types

-- | Render the entire game state
render :: GameState -> Picture
render state = pictures
  [ renderDungeon (gameDungeon state)
  , renderPlayer (gamePlayer state)
  , renderEnemies (gameEnemies state)
  , renderUI state
  ]

-- | Render the dungeon tiles
renderDungeon :: [[Tile]] -> Picture
renderDungeon dungeon = pictures
  [ translate x y (renderTile tile)
  | (row, rowIdx) <- zip dungeon [0..]
  , (tile, colIdx) <- zip row [0..]
  , let x = fromIntegral colIdx * tileSize - 300
  , let y = 300 - fromIntegral rowIdx * tileSize
  ]

-- | Render a single tile
renderTile :: Tile -> Picture
renderTile Floor = color (greyN 0.3) $ rectangleSolid tileSize tileSize
renderTile Wall = color (greyN 0.1) $ rectangleSolid tileSize tileSize
renderTile Treasure = pictures
  [ color (greyN 0.3) $ rectangleSolid tileSize tileSize
  , color yellow $ circleSolid (tileSize / 4)
  ]
renderTile Empty = blank

-- | Render the player
renderPlayer :: Player -> Picture
renderPlayer player =
  let (x, y) = playerPos player
  in translate x y $ color blue $ circleSolid (tileSize / 3)

-- | Render all enemies
renderEnemies :: [Enemy] -> Picture
renderEnemies enemies = pictures
  [ translate x y $ color red $ circleSolid (tileSize / 3)
  | enemy <- enemies
  , let (x, y) = enemyPos enemy
  ]

-- | Render UI elements (health, score, level)
renderUI :: GameState -> Picture
renderUI state = pictures
  [ translate (-380) 280 $ scale 0.15 0.15 $ color white $
      text ("Health: " ++ show (playerHealth (gamePlayer state)))
  , translate (-380) 260 $ scale 0.15 0.15 $ color white $
      text ("Score: " ++ show (playerScore (gamePlayer state)))
  , translate (-380) 240 $ scale 0.15 0.15 $ color white $
      text ("Level: " ++ show (gameLevel state))
  ]
