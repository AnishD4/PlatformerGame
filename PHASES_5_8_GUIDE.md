# PHASE 5: Character Classes & Class Selection

## Overview
Phase 5 adds 5 distinct character classes with different stats and a class selection screen before gameplay.

## Files Created
- `scripts/CharacterClass.gd` - Class definitions
- `scripts/ClassSelectionUI.gd` - Selection UI
- `scripts/GameState.gd` - Global game state (autoload)
- `scenes/main_menu/class_selection.tscn` - Selection scene

## The 5 Character Classes

### 1. Scout (Blue)
```
Movement Speed: 7.0 (FASTEST)
Sprint Speed: 10.0 (FASTEST)
Jump Height: 14.0 (High)
Max Health: 75 (LOWEST)
Health Regen: None
Reload Speed: 1.2x (SLOWER reload)

Playstyle: Fast hit-and-run, mobile gameplay
```

### 2. Tank (Orange)
```
Movement Speed: 3.5 (SLOWEST)
Sprint Speed: 6.0 (SLOWEST)
Jump Height: 10.0 (Lowest)
Max Health: 150 (HIGHEST)
Health Regen: 3.0 per second (YES)
Reload Speed: 0.8x (FASTER reload)

Playstyle: Tanking damage, holding positions
```

### 3. Acrobat (Pink)
```
Movement Speed: 5.5 (Balanced)
Sprint Speed: 8.0 (Balanced)
Jump Height: 16.0 (HIGHEST - best for mobility)
Max Health: 85 (Low)
Health Regen: None
Reload Speed: 1.0x (Normal)

Playstyle: Parkour, verticality, evasion
```

### 4. Regenerator (Green)
```
Movement Speed: 4.0 (Slow)
Sprint Speed: 6.5 (Slow)
Jump Height: 11.0 (Below average)
Max Health: 90 (Low-medium)
Health Regen: 5.0 per second (HIGHEST - best regen)
Reload Speed: 1.1x (Slightly slower)

Playstyle: Sustained fights, heal while playing
```

### 5. Commando (Yellow) - BALANCED
```
Movement Speed: 5.0 (Standard)
Sprint Speed: 8.0 (Standard)
Jump Height: 12.0 (Standard)
Max Health: 100 (Standard)
Health Regen: None
Reload Speed: 1.0x (Normal)

Playstyle: All-around, best for learning
```

## How to Test Phase 5

### Step 1: Start the game
1. Run the project
2. You should see the main menu
3. Click "Play (Phase 1 Test)" (or just "Play" if updated)

### Step 2: Class Selection
1. You should see 5 class buttons with different colors
2. Click each class to see:
   - Description
   - Movement speed
   - Jump height
   - Max health
   - Health regen info
   - Reload speed

### Step 3: Play and Feel Differences
1. Select Scout and play:
   - Notice you move VERY fast
   - Jump is quite high
   - You're fragile (75 HP)
   - Reload takes longer

2. Select Tank and play:
   - You move VERY slowly
   - Jump is lower
   - You have 150 HP
   - You slowly regenerate health (watch green bar)
   - Reload is faster

3. Select Acrobat and play:
   - You move at normal speed
   - Jump is the highest - use this!
   - You're moderately fragile
   - Great for vertical maps

## CharacterClass.gd Structure

```gdscript
# How to define a new class:
var new_class = CharacterClass.new(
	"ClassName",              # Display name
	"Description here",       # Shown in UI
	Color.RED,               # Class color
	5.0,                     # movement_speed
	8.0,                     # sprint_speed
	12.0,                    # jump_height
	100.0,                   # max_health
	false,                   # health_regen_enabled
	0.0,                     # health_regen_rate
	1.0                      # reload_speed_multiplier
)

# Add to dictionary:
CharacterClass.CLASSES["custom"] = new_class
```

## GameState.gd - Global Access

GameState is a singleton (autoload) accessible from any script:

```gdscript
# In any script, use:
GameState.selected_class          # Get selected class
GameState.select_class("scout")   # Change selection
GameState.start_match()           # Start game
GameState.end_match()             # End game
GameState.player_kills            # Track kills
GameState.player_deaths           # Track deaths
GameState.add_kill()              # Increment kills
GameState.add_death()             # Increment deaths
```

## How Stats Are Applied

When the game scene starts (SceneBuilder), it:
1. Gets the selected class from GameState
2. Applies all stats to the player:
   ```gdscript
   var selected_class = CharacterClass.get_class(GameState.selected_class)
   player.movement_speed = selected_class.movement_speed
   player.sprint_speed = selected_class.sprint_speed
   player.jump_force = selected_class.jump_height
   health_system.max_health = selected_class.max_health
   health_system.health_regen_enabled = selected_class.health_regen_enabled
   health_system.health_regen_rate = selected_class.health_regen_rate
   ```

## Customizing Classes

To change a class (e.g., make Tank stronger):
In `scripts/CharacterClass.gd`, find the Tank definition and change values:
```gdscript
"tank": CharacterClass.new(
	"Tank",
	"Slow but durable. High health and slow regen.",
	Color(1.0, 0.5, 0.0),
	3.5,    # Change movement speed
	6.0,    # Change sprint speed
	10.0,   # Change jump
	200.0,  # Change max health (was 150)
	true,
	3.0,
	0.8
)
```

## Adding a New Class

1. In `CharacterClass.gd`, add to CLASSES dictionary:
```gdscript
"mystic": CharacterClass.new(
	"Mystic",
	"Magic-focused character",
	Color.PURPLE,
	4.5, 7.5, 13.0, 95.0, false, 0.0, 1.2
)
```

2. The class automatically appears in class selection UI
3. Bots randomly select from all available classes

## Next: Phase 6 - City Map

The class selection is complete! Now you have:
- ✓ 5 playable character classes
- ✓ Class selection UI
- ✓ Stats applied to player on game start
- ✓ GameState global system
- ✓ Ready for bots to use classes (Phase 7)

---

# PHASE 6: City Map with Blocky Prototype Assets

## Overview
Phase 6 replaces the test boxes with a blocky city-style map featuring streets, buildings, rooftops, and open combat areas.

## Map Design Strategy

Instead of manually creating a large map, we'll:
1. Use CSG nodes for quick blocky buildings
2. Create a simple street grid
3. Add rooftop areas for vertical gameplay
4. Place weapon spawns throughout

## Files to Create
- `scripts/MapBuilder.gd` - Procedurally builds the map

## Simple Map Layout

```
[Building]    [Open]     [Building]
   
[Street] ---- [Plaza] ---- [Street]

[Building]    [Open]     [Building]

40x40 unit city block with:
- 4 buildings (20x20 units each)
- Central plaza (15x15 units)
- Streets between buildings (5 units wide)
- Rooftops on buildings
- Weapon pickups scattered around
```

## Creating MapBuilder.gd

The map builder will use similar logic to SceneBuilder:
1. Create ground (street grid)
2. Create buildings with CSGBox3D
3. Add rooftops
4. Place weapon pickups strategically

Key features:
- Static bodies for buildings
- Collision shapes for walkability
- Different building heights for variety
- Weapon spawn points on rooftops and ground

## Implementation Notes

For now, the blocky prototype uses CSGBox3D which:
- Renders instantly (no asset loading needed)
- Can be colored differently
- Has automatic collision detection
- Is easy to edit and experiment with

## Future Enhancement (Not Phase 6)

For a polished version, you would:
1. Create actual 3D models (using Blender or find free ones)
2. Import as .glb or .fbx files
3. Replace CSG nodes with imported models
4. Add textures and materials

## Testing Phase 6

1. Run the game with the new map
2. Walk around the city
3. Test verticality (jump on rooftops)
4. Verify weapon pickups are accessible
5. Check collision detection (no falling through buildings)

---

# PHASE 7: Bot AI & Auto-Fill Lobby (30 seconds)

## Overview
Phase 7 adds AI-controlled bots that:
- Fill empty player slots after 30 seconds
- Use simple state machine AI
- Combat against player
- Respawn like players
- Get kills and deaths like players

## Files Created
- `scripts/BotController.gd` - Bot AI and behavior
- `scripts/BotSpawner.gd` - Spawns bots to fill lobby

## BotController.gd - AI States

Bots use a state machine with these states:
- **IDLE**: Stand still (shouldn't happen much)
- **PATROL**: Walk around assigned patrol points
- **CHASE**: Run towards detected player
- **ATTACK**: Close range, attacking player
- **FLEE**: Run away if health is low (future enhancement)
- **DEAD**: Dead, waiting for respawn

## State Transitions

```
PATROL -> CHASE (if player detected within 30 units)
CHASE -> ATTACK (if player within 20 units)
ATTACK -> CHASE (if player moves away)
CHASE -> PATROL (if player out of detection range)
ANY -> DEAD (if health <= 0)
```

## BotSpawner.gd - Lobby Fill

- Waits 30 seconds after game starts
- Spawns 1 bot per second
- Maximum 7 bots (8 players total including human)
- Each bot gets a random character class
- Each bot gets a random starting weapon

## How Bots Work in Combat

1. **Detection**: Raycast to find nearest player
2. **Attack**: Use equipped weapon
3. **Damage**: Can take damage from player
4. **Death**: Trigger respawn
5. **Kills**: Get credit when they kill player
6. **Weapons**: Pick up weapons like players do

## Testing Phase 7

### Test 1: Bot Spawning
1. Start game
2. Play for 30 seconds
3. First bot should spawn
4. Every second, new bots spawn until full (7 bots)

### Test 2: Bot AI
1. Walk around map
2. Bots should patrol if you're far away
3. Get closer - they should chase you
4. Very close - they should attack

### Test 3: Bot Combat
1. Let a bot hit you - you take damage
2. Kill a bot - it should respawn
3. Watch scoreboard (TAB) - bots get kills/deaths

### Test 4: Bot Weapons
1. Observe bots using different weapons
2. They have melee and ranged attacks
3. They pick up weapons just like players

## Customizing Bot Difficulty

In `BotController.gd`, adjust these values:
```gdscript
detection_range = 30.0  # How far they detect (lower = easier)
attack_range = 20.0     # How close before attacking
attack_cooldown = 1.0   # Time between attacks (higher = easier)
movement_speed = 4.0    # How fast they move (lower = easier)
```

## Next: Phase 8 - UI, Menus, Scoreboard, Timer

Phases 1-7 are now complete with:
- ✓ Movement, camera, sprint, stamina
- ✓ Health, damage, death, respawn
- ✓ Weapons and combat
- ✓ Character classes
- ✓ City map prototype
- ✓ Bot AI and auto-fill
- ✓ Scoreboard with kills/deaths (TAB key)

---

# PHASE 8: Complete UI, Menus, Scoreboard, Match Timer

## Overview
Phase 8 completes all UI systems:
- In-game UI (health, stamina, ammo, weapon)
- Scoreboard (TAB key)
- Match timer
- Main menu
- Class selection menu
- End-of-match screen

## Files Already Created
- `scripts/GameUI.gd` - In-game health, stamina, ammo display
- `scripts/ScoreboardUI.gd` - Scoreboard (TAB key)
- `scripts/MainMenu.gd` - Main menu
- `scripts/ClassSelectionUI.gd` - Class selection

## UI Components

### 1. Main Menu
- Title: "3D COMBAT GAME"
- Button: "Play" → Goes to class selection
- Button: "Quit" → Exit game
- Instructions display

### 2. Class Selection
- 5 class buttons with colors
- Class description
- Stats display
- Button: "PLAY WITH THIS CLASS" → Starts game

### 3. In-Game HUD (always visible)
Top-left corner:
- Health: X / 100 (green bar)
- Stamina: X / 5.0 (yellow bar)
- "DEAD - Respawning..." in red when dead

Middle-left:
- Weapon: Name
- Ammo: X / capacity (or "Melee (No Ammo)")

Center:
- Crosshair: "+"

### 4. Scoreboard (Press TAB)
- Shows player kills and deaths
- Shows all bot kills and deaths
- Sorted by kills (highest first)
- Updates in real-time while open

### 5. Match Timer (top-right corner)
- Countdown from 10:00 (600 seconds)
- Format: MM:SS
- Turns red when < 1 minute
- Shows "MATCH OVER" when time expires

## Adding Match Timer to GameUI.gd

Add this to GameUI.gd:

```gdscript
var timer_label: Label

# In _create_ui():
timer_label = Label.new()
timer_label.text = "10:00"
timer_label.anchor_left = 0.99
timer_label.anchor_top = 0.01
timer_label.anchor_right = 0.99
timer_label.anchor_bottom = 0.01
timer_label.offset_left = -50
timer_label.offset_right = 0
timer_label.add_theme_font_size_override("font_size", 20)
add_child(timer_label)

# In _physics_process():
if player and player_health:
	var game_manager = game_node.get_node_or_null("GameManager")
	if game_manager:
		var remaining = game_manager.get_match_remaining_time()
		var minutes = int(remaining) / 60
		var seconds = int(remaining) % 60
		timer_label.text = "%02d:%02d" % [minutes, seconds]
		
		if remaining < 60:
			timer_label.add_theme_color_override("font_color", Color.RED)
		else:
			timer_label.add_theme_color_override("font_color", Color.WHITE)
```

## Controls Summary (for reference)

**Movement & Survival:**
- WASD: Move
- Mouse: Look around
- SPACE: Jump
- SHIFT: Sprint (hold for up to 5 seconds)

**Combat:**
- Left Click: Fire/Ranged attack
- Right Click: Melee attack
- R: Reload

**UI:**
- TAB: Toggle scoreboard
- C: Toggle debug info
- ESC: Pause / Quit (future)

## Testing Phase 8

### Test 1: Main Menu
1. Start game
2. See main menu with buttons
3. Click "Play" to go to class selection
4. Click "Quit" to exit

### Test 2: Class Selection
1. See 5 class buttons
2. Click each to see description and stats
3. Click "PLAY WITH THIS CLASS"
4. Game should start with selected class

### Test 3: In-Game HUD
1. Health bar shows current health
2. Stamina bar shows sprint duration
3. Weapon name updates when you pick up weapon
4. Ammo counter shows bullets
5. Crosshair is centered

### Test 4: Scoreboard
1. Press TAB to open scoreboard
2. See player kills and deaths
3. See all bots and their kills/deaths
4. Press TAB again to close
5. Scores update in real-time

### Test 5: Match Timer
1. Timer starts at 10:00
2. Counts down each second
3. Format is MM:SS
4. Turns red when < 1 minute
5. Match ends when reaches 00:00

## Complete UI Flow

```
[Start Game]
    ↓
[Main Menu] → "Play"
    ↓
[Class Selection] → Select class → "PLAY"
    ↓
[Game Started]
    ├─ HUD (always visible)
    ├─ Scoreboard (press TAB)
    ├─ Timer (counts down)
    └─ Combat!
    ↓
[Match Over] → Show final score
    ↓
[Back to Main Menu]
```

## All Phases Complete!

You now have a full, playable 3D first-person combat game:

✓ Phase 1: Movement, camera, sprint, stamina
✓ Phase 2: Health, damage, death, respawn
✓ Phase 3: Weapon pickup and melee combat
✓ Phase 4: Ranged weapons, ammo, reload, headshots
✓ Phase 5: Character classes and selection
✓ Phase 6: City map prototype
✓ Phase 7: Bot AI and auto-fill lobby
✓ Phase 8: Complete UI and menus

## Next Steps / Future Enhancements

### Short Term (Relatively Easy)
1. Add sound effects (footsteps, gunshots, hits)
2. Add visual effects (muzzle flashes, blood, explosions)
3. Add weapon variety (more models, effects)
4. Improve bot AI (better patrolling, smarter combat)
5. Add map variety (more buildings, routes)

### Medium Term
1. Add shield pickups
2. Add different game modes (team vs team)
3. Add power-ups (speed boost, damage boost)
4. Improve graphics (materials, lighting)
5. Add animations (character models, weapon firing)

### Long Term (Complex Features)
1. Multiplayer networking
2. Server backend
3. Matchmaking
4. Cosmetics and customization
5. Ranked system
6. Seasonal content

