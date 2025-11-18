module Game where

import Graphics.Gloss
import Graphics.Gloss.Interface.Pure.Game
import Types

-- | Handle keyboard input
handleInput :: Event -> GameState -> GameState
handleInput event state = case event of
  -- Keyboard presses
  EventKey (SpecialKey KeyUp) Down _ _ -> movePlayer state (0, playerSpeed)
  EventKey (SpecialKey KeyDown) Down _ _ -> movePlayer state (0, -playerSpeed)
  EventKey (SpecialKey KeyLeft) Down _ _ -> movePlayer state (-playerSpeed, 0)
  EventKey (SpecialKey KeyRight) Down _ _ -> movePlayer state (playerSpeed, 0)

  -- WASD keys
  EventKey (Char 'w') Down _ _ -> movePlayer state (0, playerSpeed)
  EventKey (Char 's') Down _ _ -> movePlayer state (0, -playerSpeed)
  EventKey (Char 'a') Down _ _ -> movePlayer state (-playerSpeed, 0)
  EventKey (Char 'd') Down _ _ -> movePlayer state (playerSpeed, 0)

  -- Pause
  EventKey (Char 'p') Down _ _ -> state { gamePaused = not (gamePaused state) }

  _ -> state

-- | Move the player by a delta amount
movePlayer :: GameState -> Position -> GameState
movePlayer state (dx, dy)
  | gamePaused state = state
  | otherwise =
      let player = gamePlayer state
          (x, y) = playerPos player
          newPos = (x + dx, y + dy)
          newPlayer = player { playerPos = newPos }
      in state { gamePlayer = newPlayer }

-- | Update game state over time
update :: Float -> GameState -> GameState
update dt state
  | gamePaused state = state
  | otherwise = state
      { gameEnemies = map (updateEnemy dt (gamePlayer state)) (gameEnemies state)
      }

-- | Update a single enemy (placeholder for now)
updateEnemy :: Float -> Player -> Enemy -> Enemy
updateEnemy _ _ enemy = enemy  -- Will implement AI in Phase 5

-- | Check collision between two positions
collides :: Position -> Position -> Float -> Bool
collides (x1, y1) (x2, y2) radius =
  let dx = x1 - x2
      dy = y1 - y2
  in dx * dx + dy * dy < radius * radius
