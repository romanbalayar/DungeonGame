# Haskell Learning Guide for Dungeon Game

This guide will help you understand the Haskell concepts used in this project, from basic to advanced.

## Part 1: Haskell Basics

### 1.1 Functions and Types

In Haskell, everything is a function. Type signatures tell you what a function does:

```haskell
-- Type signature: function takes Int and returns Int
add :: Int -> Int -> Int
add x y = x + y

-- Using it
result = add 5 3  -- returns 8
```

### 1.2 Data Types

We define custom data types to represent our game entities:

```haskell
-- Simple type alias
type Position = (Float, Float)

-- Record type with named fields
data Player = Player
  { playerPos :: Position
  , playerHealth :: Int
  } deriving (Show)

-- Creating a player
myPlayer = Player { playerPos = (0, 0), playerHealth = 100 }

-- Accessing fields
pos = playerPos myPlayer  -- (0, 0)
```

### 1.3 Pattern Matching

Pattern matching lets you handle different cases:

```haskell
-- Pattern match on tile type
renderTile :: Tile -> Picture
renderTile Floor = color gray $ rectangleSolid 30 30
renderTile Wall = color black $ rectangleSolid 30 30
renderTile Treasure = color yellow $ circleSolid 10
```

### 1.4 List Comprehensions

A powerful way to create lists:

```haskell
-- Create a 10x10 grid of Floor tiles
grid = [ [ Floor | col <- [0..9] ] | row <- [0..9] ]

-- With conditions
evenNumbers = [ x | x <- [1..100], x `mod` 2 == 0 ]
```

## Part 2: Game Programming Concepts

### 2.1 Immutability

In Haskell, data is immutable. To "change" something, you create a new version:

```haskell
-- Wrong (doesn't work in Haskell):
-- player.health = player.health - 10

-- Correct:
newPlayer = player { playerHealth = playerHealth player - 10 }
```

### 2.2 Pure Functions

Functions don't have side effects - same input always gives same output:

```haskell
-- Pure function
movePlayer :: Player -> Position -> Player
movePlayer player (dx, dy) =
  let (x, y) = playerPos player
  in player { playerPos = (x + dx, y + dy) }
```

### 2.3 State Management

The GameState holds everything about your game:

```haskell
data GameState = GameState
  { gamePlayer :: Player
  , gameDungeon :: [[Tile]]
  , gameEnemies :: [Enemy]
  }

-- Update state
newState = state { gamePlayer = newPlayer }
```

## Part 3: Gloss Library

### 3.1 The Game Loop

Gloss provides a simple game loop:

```haskell
play :: Display           -- Window
     -> Color             -- Background
     -> Int               -- FPS
     -> state             -- Initial state
     -> (state -> Picture)            -- Render function
     -> (Event -> state -> state)     -- Input handler
     -> (Float -> state -> state)     -- Update function
     -> IO ()
```

### 3.2 Rendering with Pictures

```haskell
-- Basic shapes
circle = circleSolid 10
square = rectangleSolid 20 20

-- Combining pictures
combined = pictures [circle, square]

-- Transforming pictures
moved = translate 100 50 circle
colored = color red square
```

### 3.3 Input Handling

```haskell
handleInput :: Event -> GameState -> GameState
handleInput (EventKey (SpecialKey KeyUp) Down _ _) state =
  movePlayer state (0, 5)
handleInput _ state = state  -- Ignore other events
```

## Part 4: Advanced Concepts (Later Phases)

### 4.1 Random Generation (Phase 3)

```haskell
import System.Random

-- Generate random dungeon
generateDungeon :: StdGen -> [[Tile]]
generateDungeon gen =
  let (value, newGen) = random gen  -- Get random value
  in -- use value to create dungeon
```

### 4.2 A* Pathfinding (Phase 5)

A* finds the shortest path using:
- **g-score**: Distance from start
- **h-score**: Estimated distance to goal (heuristic)
- **f-score**: g + h (priority)

```haskell
-- Pseudocode for A*
1. Start with start node in open set
2. While open set not empty:
   a. Pick node with lowest f-score
   b. If it's the goal, reconstruct path
   c. For each neighbor:
      - Calculate tentative g-score
      - If better than known, update
3. Return path or Nothing
```

### 4.3 Monads and IO (Advanced)

```haskell
-- IO monad for side effects
main :: IO ()
main = do
  putStrLn "Starting game..."
  play window background fps initialState render handleInput update
```

## Part 5: Project Structure

```
app/
├── Main.hs          - Entry point, sets up Gloss
├── Types.hs         - Data types (Player, Enemy, GameState)
├── Game.hs          - Game logic (update, input handling)
├── Rendering.hs     - Drawing functions
├── Dungeon.hs       - Procedural generation algorithms
└── Pathfinding.hs   - A* algorithm for enemy AI
```

## Part 6: How to Learn

### Step 1: Understand the existing code
- Read through Types.hs - understand the data structures
- Look at Rendering.hs - see how pictures are drawn
- Study Game.hs - see how state is updated

### Step 2: Make small changes
- Change the player's color (in Rendering.hs)
- Adjust the player's speed (in Types.hs)
- Add a new key binding (in Game.hs)

### Step 3: Implement new features
Follow the phases in order:
1. Phase 1 is done - basic movement works
2. Phase 2 - Add proper walls and collision
3. Phase 3 - Implement one dungeon generation algorithm
4. Phase 4 - Add treasures
5. Phase 5 - Implement A* pathfinding
6. Phase 6 - Add combat
7. Phase 7 - Multiple levels
8. Phase 8 - Visual effects

## Resources

- Learn You a Haskell: http://learnyouahaskell.com/
- Gloss Documentation: https://hackage.haskell.org/package/gloss
- Haskell Wiki: https://wiki.haskell.org/
- Real World Haskell: http://book.realworldhaskell.org/

## Common Haskell Syntax

```haskell
-- Comments
{- Multi-line
   comments -}

-- Let bindings (local variables)
let x = 5
    y = 10
in x + y

-- Where clause
area = r * r
  where r = 5

-- Lambda functions
(\x -> x + 1)

-- Function composition
(f . g) x = f (g x)

-- Map, filter, fold
map (+1) [1,2,3]           -- [2,3,4]
filter even [1,2,3,4]      -- [2,4]
foldl (+) 0 [1,2,3,4]      -- 10
```

## Debugging Tips

1. Use `deriving (Show)` on your types to print them
2. Add `trace` from `Debug.Trace` to print values:
   ```haskell
   import Debug.Trace
   f x = trace ("x = " ++ show x) (x + 1)
   ```
3. Check types with `:t` in GHCi:
   ```
   ghci> :t playerPos
   playerPos :: Player -> Position
   ```
4. Load your file in GHCi to test functions:
   ```
   ghci> :load app/Types.hs
   ghci> :load app/Game.hs
   ghci> let player = Player (0,0) 100 0
   ghci> playerPos player
   (0.0, 0.0)
   ```
