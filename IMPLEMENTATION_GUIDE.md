# Implementation Guide - Phase by Phase

## IMPORTANT: First Steps

Before you can run the game, install system dependencies:

```bash
sudo apt-get update && sudo apt-get install -y libgmp-dev freeglut3-dev libglu1-mesa-dev mesa-common-dev
```

Then build and run:
```bash
cd "CS357 final project"
cabal build
cabal run dungeon-game
```

## Phase 1: Basic Movement (COMPLETED)

**What's implemented:**
- Window opens with Gloss
- Player appears as a blue circle
- Arrow keys and WASD move the player
- Simple floor tiles displayed
- UI shows health, score, and level

**Files:**
- `app/Main.hs` - Entry point
- `app/Types.hs` - Data structures
- `app/Game.hs` - Input handling and movement
- `app/Rendering.hs` - Drawing functions

**Test it:**
```bash
cabal run dungeon-game
```
Use arrow keys or WASD to move the blue circle around!

---

## Phase 2: Static Dungeon with Walls

**Goal:** Add proper walls and collision detection

**What to implement:**

### 2.1 Update dungeon generation in `Types.hs`:
```haskell
-- Replace emptyDungeon with a proper room
emptyDungeon :: [[Tile]]
emptyDungeon =
  [ [ if row == 0 || row == 19 || col == 0 || col == 19
      then Wall
      else if (row == 5 && col > 5 && col < 15) ||
              (row == 15 && col > 5 && col < 15)
      then Wall
      else Floor
    | col <- [0..19]
    ]
  | row <- [0..19]
  ]
```

### 2.2 Add collision detection in `Game.hs`:
```haskell
-- Update movePlayer to check collisions
movePlayer :: GameState -> Position -> GameState
movePlayer state (dx, dy)
  | gamePaused state = state
  | otherwise =
      let player = gamePlayer state
          (x, y) = playerPos player
          newPos = (x + dx, y + dy)
      in if canMoveTo (gameDungeon state) newPos
         then state { gamePlayer = player { playerPos = newPos } }
         else state

-- Add helper function
canMoveTo :: [[Tile]] -> Position -> Bool
canMoveTo dungeon (x, y) =
  let col = floor ((x + 300) / tileSize)
      row = floor ((300 - y) / tileSize)
  in row >= 0 && row < 20 &&
     col >= 0 && col < 20 &&
     dungeon !! row !! col /= Wall
```

**Test:** Build and run - you shouldn't be able to walk through walls!

---

## Phase 3: Procedural Dungeon Generation

**Goal:** Generate random dungeons that are different each time

### 3.1 Cellular Automata Algorithm

This creates organic, cave-like dungeons.

**Update `Dungeon.hs`:**
```haskell
import System.Random

-- Initialize with random walls
initializeCave :: Int -> Int -> Float -> StdGen -> [[Bool]]
initializeCave width height wallChance gen =
  let randoms = randomRs (0, 1) gen :: [Float]
  in chunksOf width $ map (< wallChance) $ take (width * height) randoms

-- Helper to split list into chunks
chunksOf :: Int -> [a] -> [[a]]
chunksOf _ [] = []
chunksOf n xs = take n xs : chunksOf n (drop n xs)

-- Apply cellular automata rules
stepCave :: [[Bool]] -> [[Bool]]
stepCave cave =
  [ [ countWallNeighbors cave row col >= 5
    | (col, _) <- zip [0..] row'
    ]
  | (row, row') <- zip [0..] cave
  ]

-- Count wall neighbors
countWallNeighbors :: [[Bool]] -> Int -> Int -> Int
countWallNeighbors cave row col =
  length [ () | dr <- [-1..1], dc <- [-1..1]
              , not (dr == 0 && dc == 0)
              , let r = row + dr
              , let c = col + dc
              , r >= 0 && r < length cave
              , c >= 0 && c < length (head cave)
              , cave !! r !! c
              ]

-- Convert to Tile grid
generateCellularAutomata :: Int -> Int -> StdGen -> [[Tile]]
generateCellularAutomata width height gen =
  let initial = initializeCave width height 0.45 gen
      step1 = stepCave initial
      step2 = stepCave step1
      step3 = stepCave step2
      step4 = stepCave step3
  in map (map (\isWall -> if isWall then Wall else Floor)) step4
```

**Update `Types.hs` to use random generation:**
```haskell
import System.Random
import Dungeon

-- Update emptyDungeon
emptyDungeon :: [[Tile]]
emptyDungeon = generateCellularAutomata 20 20 (mkStdGen 42)
```

### 3.2 Make it truly random

**Update `Main.hs`:**
```haskell
import System.Random

main :: IO ()
main = do
  gen <- getStdGen  -- Get random generator
  let dungeon = generateCellularAutomata 20 20 gen
      initial = initialState { gameDungeon = dungeon }
  play window background fps initial render handleInput update
```

**Test:** Each time you run the game, you should see a different dungeon!

---

## Phase 4: Treasures and Collision

**Goal:** Add collectible treasures that increase score

### 4.1 Place treasures in dungeon

**Update `Dungeon.hs`:**
```haskell
-- Add treasures to random floor tiles
addTreasures :: [[Tile]] -> Int -> StdGen -> [[Tile]]
addTreasures dungeon count gen =
  let floors = [(r, c) | r <- [0..length dungeon - 1]
                       , c <- [0..length (head dungeon) - 1]
                       , dungeon !! r !! c == Floor]
      treasureIndices = take count $ randomRs (0, length floors - 1) gen
      treasurePositions = map (floors !!) treasureIndices
  in placeTreasures dungeon treasurePositions

placeTreasures :: [[Tile]] -> [(Int, Int)] -> [[Tile]]
placeTreasures = foldl placeTreasure
  where
    placeTreasure dungeon (r, c) =
      let (before, row:after) = splitAt r dungeon
          (left, _:right) = splitAt c row
      in before ++ [left ++ [Treasure] ++ right] ++ after
```

### 4.2 Collect treasures

**Update `Game.hs`:**
```haskell
-- Check for treasure collection in update
update :: Float -> GameState -> GameState
update dt state
  | gamePaused state = state
  | otherwise =
      let state' = checkTreasureCollection state
      in state' { gameEnemies = map (updateEnemy dt (gamePlayer state')) (gameEnemies state') }

checkTreasureCollection :: GameState -> GameState
checkTreasureCollection state =
  let player = gamePlayer state
      (px, py) = playerPos player
      col = floor ((px + 300) / tileSize)
      row = floor ((300 - py) / tileSize)
      dungeon = gameDungeon state
  in if row >= 0 && row < 20 && col >= 0 && col < 20 &&
        dungeon !! row !! col == Treasure
     then state { gamePlayer = player { playerScore = playerScore player + 10 }
                , gameDungeon = removeTreasure dungeon row col
                }
     else state

removeTreasure :: [[Tile]] -> Int -> Int -> [[Tile]]
removeTreasure dungeon r c =
  let (before, row:after) = splitAt r dungeon
      (left, _:right) = splitAt c row
  in before ++ [left ++ [Floor] ++ right] ++ after
```

**Test:** Walk over yellow treasure circles - your score should increase!

---

## Phase 5: Enemy AI with A* Pathfinding

**Goal:** Enemies that intelligently chase the player

### 5.1 Implement A* in `Pathfinding.hs`:

```haskell
import qualified Data.PSQueue as PSQ
import qualified Data.Set as Set
import qualified Data.Map as Map

-- Full A* implementation
astar :: [[Tile]] -> Position -> Position -> Maybe [Position]
astar dungeon start goal
  | start == goal = Just [start]
  | otherwise = go (PSQ.singleton start 0) Set.empty (Map.singleton start 0) Map.empty
  where
    go openSet closedSet gScore cameFrom =
      case PSQ.minView openSet of
        Nothing -> Nothing
        Just (current PSQ.:-> _, openSet')
          | current == goal -> Just $ reconstructPath cameFrom start goal
          | Set.member current closedSet -> go openSet' closedSet gScore cameFrom
          | otherwise ->
              let closedSet' = Set.insert current closedSet
                  neighs = neighbors dungeon current
                  (openSet'', gScore', cameFrom') =
                    foldl (processNeighbor current) (openSet', gScore, cameFrom) neighs
              in go openSet'' closedSet' gScore' cameFrom'

    processNeighbor current (oSet, gSc, cFrom) neighbor =
      let tentativeG = Map.findWithDefault (1/0) current gSc + 1
          neighborG = Map.findWithDefault (1/0) neighbor gSc
      in if tentativeG < neighborG
         then let fScore = tentativeG + heuristic neighbor goal
                  oSet' = PSQ.insert neighbor fScore oSet
                  gSc' = Map.insert neighbor tentativeG gSc
                  cFrom' = Map.insert neighbor current cFrom
              in (oSet', gSc', cFrom')
         else (oSet, gSc, cFrom)
```

Note: You'll need to add `psqueues` to your dependencies in `dungeon-game.cabal`

### 5.2 Add enemies that use pathfinding

**Update `Types.hs`:**
```haskell
-- Add enemies to initial state
initialState :: GameState
initialState = GameState
  { -- ... other fields ...
  , gameEnemies = [ Enemy (100, 100) 50 Nothing
                  , Enemy (-100, -100) 50 Nothing
                  ]
  }
```

**Update `Game.hs`:**
```haskell
import Pathfinding

updateEnemy :: Float -> Player -> Enemy -> Enemy
updateEnemy dt player enemy =
  let path = astar dungeon (enemyPos enemy) (playerPos player)
      dungeon = -- need to pass dungeon here
  in case path of
       Just (next:_) -> moveEnemyToward enemy next
       _ -> enemy

moveEnemyToward :: Enemy -> Position -> Enemy
moveEnemyToward enemy target =
  let (ex, ey) = enemyPos enemy
      (tx, ty) = target
      dx = tx - ex
      dy = ty - ey
      dist = sqrt (dx*dx + dy*dy)
      speed = 2.0
      newPos = if dist > speed
               then (ex + speed * dx / dist, ey + speed * dy / dist)
               else target
  in enemy { enemyPos = newPos }
```

**Test:** Enemies (red circles) should chase you through the dungeon!

---

## Phase 6: Combat System

**Goal:** Enemies can hurt you, you can fight back

### 6.1 Damage from enemies

**Update `Game.hs`:**
```haskell
update :: Float -> GameState -> GameState
update dt state
  | gamePaused state = state
  | otherwise =
      let state' = checkTreasureCollection state
          state'' = checkEnemyCollisions state'
      in state'' { gameEnemies = map (updateEnemy dt (gamePlayer state'')) (gameEnemies state'') }

checkEnemyCollisions :: GameState -> GameState
checkEnemyCollisions state =
  let player = gamePlayer state
      playerP = playerPos player
      hitByEnemy = any (\e -> collides playerP (enemyPos e) 20) (gameEnemies state)
  in if hitByEnemy
     then state { gamePlayer = player { playerHealth = max 0 (playerHealth player - 1) } }
     else state
```

### 6.2 Attack enemies

**Add to `Types.hs`:**
```haskell
data GameState = GameState
  { -- ... existing fields ...
  , gameAttacking :: Bool
  }
```

**Update `Game.hs`:**
```haskell
-- Add attack key
EventKey (Char ' ') Down _ _ -> state { gameAttacking = True }
EventKey (Char ' ') Up _ _ -> state { gameAttacking = False }

-- In update:
checkPlayerAttack :: GameState -> GameState
checkPlayerAttack state
  | not (gameAttacking state) = state
  | otherwise =
      let player = gamePlayer state
          playerP = playerPos player
          (aliveEnemies, deadEnemies) = partition
            (\e -> not $ collides playerP (enemyPos e) 40)
            (gameEnemies state)
      in state { gameEnemies = aliveEnemies
               , gamePlayer = player { playerScore = playerScore player + length deadEnemies * 50 }
               }
```

---

## Phase 7: Level Progression

**Goal:** Complete levels and increase difficulty

**Update `Game.hs`:**
```haskell
checkLevelComplete :: GameState -> IO GameState
checkLevelComplete state
  | length (gameEnemies state) == 0 = do
      gen <- newStdGen
      let nextLevel = gameLevel state + 1
          dungeon = generateCellularAutomata 20 20 gen
          enemyCount = 2 + nextLevel
          enemies = [ Enemy (randomPos gen i) (50 + nextLevel * 10) Nothing
                    | i <- [0..enemyCount-1] ]
      return state { gameLevel = nextLevel
                   , gameDungeon = dungeon
                   , gameEnemies = enemies
                   }
  | otherwise = return state
```

---

## Phase 8: Visual Polish

### 8.1 Fog of War

Only show tiles near the player:

```haskell
renderDungeon :: Player -> [[Tile]] -> Picture
renderDungeon player dungeon = pictures
  [ if inView playerP (x, y)
    then translate x y (renderTile tile)
    else translate x y (color (greyN 0.1) $ rectangleSolid tileSize tileSize)
  | -- ... rest of rendering code ...
  ]
  where
    playerP = playerPos player
    inView (px, py) (x, y) =
      let dx = px - x
          dy = py - y
      in dx*dx + dy*dy < 150*150  -- Visibility radius
```

### 8.2 Lighting Effects

Add a gradient around the player:

```haskell
renderLighting :: Player -> Picture
renderLighting player =
  let (x, y) = playerPos player
  in translate x y $ pictures
       [ color (withAlpha 0.3 yellow) $ circleSolid (50)
       , color (withAlpha 0.2 yellow) $ circleSolid (100)
       , color (withAlpha 0.1 yellow) $ circleSolid (150)
       ]
```

---

## Tips for Success

1. **Build frequently:** After each small change, run `cabal build` to catch errors early
2. **Test in GHCi:** Load your modules and test functions interactively
3. **Read error messages:** Haskell's errors are helpful - they tell you exactly what's wrong
4. **Start simple:** Get each phase working before moving to the next
5. **Use the learning guide:** Reference LEARNING_GUIDE.md for Haskell concepts

## Next Steps

1. Install system dependencies (see top of this file)
2. Build and run Phase 1 to see it work
3. Implement Phase 2 (walls and collision)
4. Work through each phase sequentially
5. Customize and add your own features!

Good luck with your CS357 project!
