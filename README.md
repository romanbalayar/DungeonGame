# Dungeon Explorer Game

A 2D procedurally generated dungeon exploration game built in Haskell using Gloss.

## Features

- Procedurally generated dungeons (different every time!)
- Player movement and exploration
- Treasure collection
- Enemy AI with A* pathfinding
- Combat system
- Progressive difficulty
- Fog of war and lighting effects

## Building and Running

### Prerequisites

Install system dependencies:
```bash
sudo apt-get install -y libgmp-dev freeglut3-dev libglu1-mesa-dev mesa-common-dev
```

### Build
```bash
cabal build
```

### Run
```bash
cabal run dungeon-game
```

## Controls

- Arrow Keys or WASD - Move player
- ESC - Quit game

## Project Structure

```
app/
  Main.hs           - Entry point
  Game.hs           - Main game logic
  Types.hs          - Data types
  Dungeon.hs        - Dungeon generation
  Pathfinding.hs    - A* algorithm for enemy AI
  Rendering.hs      - Graphics rendering
```

## Development Phases

### Phase 1: Basic Setup
- Simple window with player movement

### Phase 2: Static Dungeon
- Draw walls and floors

### Phase 3: Procedural Generation
- Random dungeon generation algorithms

### Phase 4: Items
- Treasures and collision detection

### Phase 5: Enemies
- Enemy movement with A* pathfinding

### Phase 6: Combat
- Health system and combat mechanics

### Phase 7: Progression
- Multiple levels with increasing difficulty

### Phase 8: Polish
- Fog of war, lighting, and visual effects
