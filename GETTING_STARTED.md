# COMPLETE GETTING STARTED GUIDE
## 3D First-Person Combat Game in Godot Engine

---

## TABLE OF CONTENTS
1. [Project Setup](#project-setup)
2. [Understanding the Architecture](#architecture)
3. [How to Run the Game](#how-to-run)
4. [Scene Structure](#scene-structure)
5. [Script Organization](#scripts)
6. [Testing Checklist](#testing)
7. [Customization Guide](#customization)
8. [Troubleshooting](#troubleshooting)

---

## PROJECT SETUP

### System Requirements
- Windows, Mac, or Linux
- Godot Engine 4.2+
- (No external assets needed - everything is procedurally generated)

### Step 1: Download Godot
1. Go to https://godotengine.org/download
2. Download Godot 4.2 (or latest 4.x version)
3. Extract and run `Godot_v4.x.x_win64.exe` (or your OS equivalent)

### Step 2: Open the Project
1. In Godot, select "Import" or "Open"
2. Navigate to: `C:\Users\anish\IdeaProjects\PlatformerGame`
3. Click "Select Folder"
4. Godot will import the project automatically

### Step 3: Wait for Import
- First time might take 30-60 seconds
- You'll see "Importing resources..."
- Once done, you'll see the file tree on the left

### Step 4: Verify Structure
In the left panel, you should see:
```
res://
├── scripts/          (All .gd files)
├── scenes/           (All .tscn files)
├── assets/           (Folders for future content)
├── project.godot     (Config file)
└── *.md files        (Documentation)
```

If any folders are missing, create them manually:
- Right-click in the file tree
- Select "New Folder"
- Name it

---

## ARCHITECTURE

### How the Game Works

**Game Flow:**
```
Main Menu
    ↓
Class Selection
    ↓
Game Scene Created
    ├─ SceneBuilder.gd (creates all nodes)
    ├─ Creates Player with all systems
    ├─ Creates Test Environment
    └─ Creates BotSpawner (waits 30 sec)
    ↓
Game Running
    ├─ Player controls character
    ├─ Bots spawn and fight
    ├─ UI shows health, stamina, ammo
    ├─ Scoreboard tracks kills/deaths
    └─ Timer counts down
    ↓
Match Ends (after 10 minutes)
```

### Core Systems

**PlayerController.gd**
- Handles movement (WASD)
- Camera control (mouse look)
- Jump and gravity
- Sprint and stamina management

**HealthSystem.gd**
- Health tracking
- Damage application
- Death and respawn
- Health regeneration (for some classes)

**WeaponSystem.gd**
- Weapon inventory
- Pickup and equip
- Fire rate management
- Ammo and reload

**CombatSystem.gd**
- Melee hit detection
- Ranged hit detection
- Headshot damage multiplier
- Damage application to targets

**CharacterClass.gd**
- Defines 5 character classes
- Stores stats (speed, health, etc.)
- Applied when game starts

**BotController.gd**
- Bot AI state machine
- Patrol, chase, attack logic
- Uses same health and weapon systems

**BotSpawner.gd**
- Spawns bots after 30 seconds
- Fills empty player slots
- Assigns random classes

**GameUI.gd**
- Health bar display
- Stamina bar display
- Weapon name and ammo
- Crosshair and debug info

**ScoreboardUI.gd**
- Toggle with TAB key
- Shows kills and deaths
- Real-time updates

**GameManager.gd**
- Match timer
- Game state (active/ended)
- Called in later phases

---

## HOW TO RUN THE GAME

### Method 1: Quick Play (Recommended)
1. In Godot editor, press **F5** (or click the play button)
2. Game will launch in a window
3. You'll see the main menu

### Method 2: Run from Terminal
```powershell
cd C:\Users\anish\IdeaProjects\PlatformerGame
godot --path . --run
```

### What You Should See

**Main Menu:**
- Title: "3D COMBAT GAME"
- "Play (Phase 1 Test)" button
- "Instructions"
- "Quit" button

**When You Click Play:**
- Class Selection screen appears
- 5 colored buttons for different classes
- Click any class to see stats
- Click "PLAY WITH THIS CLASS"

**In Game:**
- First-person view
- Test map with 4 boxes
- Ground to walk on
- Health/Stamina bars in top-left
- Instructions say WASD, Mouse, Space, Shift

---

## SCENE STRUCTURE

### How Scenes are Built

Unlike typical Godot projects that use visual scene editor, this project **builds scenes programmatically** using `SceneBuilder.gd`.

**Why?**
- Faster to develop
- Easier for beginners to understand
- No confusing scene tree editor
- Code is the source of truth

### Main Menu Scene Structure
```
MainMenu (Control)
└── ColorRect (background)
└── MainMenuUI (CanvasLayer)
    └── VBoxContainer
        ├── Label (title)
        ├── Button (Play)
        ├── Label (Instructions)
        └── Button (Quit)
```

### Game Scene Structure (created at runtime)
```
Game (Node3D)
├── GameManager (Node)
├── Player (CharacterBody3D)
│   ├── Head (Node3D)
│   │   └── Camera3D
│   ├── CollisionShape3D
│   ├── HealthSystem (Node)
│   ├── WeaponSystem (Node)
│   └── CombatSystem (Node3D)
├── GroundBody (StaticBody3D)
│   ├── Ground (CSGBox3D)
│   └── CollisionShape3D
├── TestBox1-4 (StaticBody3D)
├── Weapon Pickups (Area3D)
├── BotSpawner (Node)
├── UI (CanvasLayer)
└── ScoreboardUI (CanvasLayer)
```

### Understanding Node Types

**CharacterBody3D:**
- Represents the player
- Can move with `move_and_slide()`
- Handles collision automatically
- Used for player AND bots

**StaticBody3D:**
- Represents static objects (walls, ground)
- Doesn't move
- Other bodies can collide with it
- Used for buildings and ground

**Area3D:**
- Trigger volume - overlaps with other bodies
- Used for weapon pickups
- Emits signals when something enters/exits

**Node3D:**
- 3D root node
- Containers for other 3D objects
- Has position, rotation, scale

**CanvasLayer:**
- Renders 2D UI on top of 3D world
- Used for HUD and menus

---

## SCRIPT ORGANIZATION

### Folder Structure
```
scripts/
├── PlayerController.gd        (Player movement)
├── HealthSystem.gd            (Health and damage)
├── WeaponSystem.gd            (Weapons and inventory)
├── WeaponPickup.gd            (Pickup objects)
├── CombatSystem.gd            (Combat and hit detection)
├── CharacterClass.gd          (Class definitions)
├── BotController.gd           (Bot AI)
├── BotSpawner.gd             (Bot spawner)
├── GameManager.gd             (Match state)
├── GameUI.gd                  (In-game HUD)
├── ScoreboardUI.gd            (Scoreboard display)
├── MainMenu.gd                (Main menu)
├── ClassSelectionUI.gd        (Class selection)
├── GameState.gd               (Global state)
└── SceneBuilder.gd            (Scene creation)
```

### How Scripts Connect

```
GameState (Global)
├─ Tracks selected class
├─ Emits signals when game starts
└─ Accessed from anywhere

SceneBuilder.gd
├─ Runs at game startup
├─ Creates Player
├─ Creates all player systems
├─ Creates environment
└─ Creates UI layers

PlayerController.gd
├─ Reads input (WASD, mouse)
├─ Moves the character
└─ Updates stamina

HealthSystem.gd
├─ Tracks health
├─ Emits signals to GameUI
└─ Calls respawn when dead

WeaponSystem.gd
├─ Manages inventory
├─ Emits signals to GameUI
└─ Handles reload timers

CombatSystem.gd
├─ Listens to fire input
├─ Performs raycast hit detection
├─ Calls take_damage on targets
└─ Applies headshot multiplier

GameUI.gd
├─ Listens to health signal
├─ Updates health bar
├─ Listens to ammo signal
└─ Updates ammo display

ScoreboardUI.gd
├─ Listens to TAB input
├─ Fetches health systems from all bots
└─ Displays kills and deaths

BotSpawner.gd
├─ Waits 30 seconds
├─ Creates BotController nodes
└─ Assigns random classes

BotController.gd
├─ Implements same systems as player
├─ Has AI state machine
└─ Uses HealthSystem and WeaponSystem
```

---

## TESTING CHECKLIST

### Phase 1 Testing (Movement & Camera)
- [ ] Main menu loads without errors
- [ ] Can click "Play" button
- [ ] Game scene loads
- [ ] Can see a simple environment
- [ ] Can move with WASD
- [ ] Can look around with mouse
- [ ] Can jump with SPACE
- [ ] Can sprint with SHIFT
- [ ] Sprint stops after 5 seconds
- [ ] Stamina regenerates

### Phase 2 Testing (Health & Damage)
- [ ] Health bar shows 100/100
- [ ] Stamina bar shows 5.0/5.0
- [ ] In console, type: `get_tree().root.get_node("Game/Player/HealthSystem").take_damage(25, "Test")`
- [ ] Health bar decreases to 75/100
- [ ] Damage yourself for 100 points total
- [ ] See "DEAD - Respawning..." in red
- [ ] Player respawns with full health instantly

### Phase 3 Testing (Weapons)
- [ ] Walk to colored boxes (weapon pickups)
- [ ] See pickup message in console
- [ ] UI shows weapon name
- [ ] Right-click near a box to melee attack
- [ ] See "HIT" message if you connect

### Phase 4 Testing (Ranged Weapons)
- [ ] Pick up "bow" or "pistol"
- [ ] Ammo shows in UI (e.g., "30 / 30")
- [ ] Left-click to fire
- [ ] Ammo count decreases
- [ ] Fire until empty
- [ ] Press R to reload
- [ ] See "Ammo: 30 / 30" after reload

### Phase 5 Testing (Classes)
- [ ] Class selection screen appears
- [ ] Can click each class button
- [ ] Description and stats update
- [ ] Click "PLAY WITH THIS CLASS"
- [ ] Play as Scout - you're much faster
- [ ] Play as Tank - you move slowly but have 150 HP

### Phase 6 Testing (Map)
- (Map will be replaced with city buildings)
- [ ] Can walk around the map
- [ ] Can jump on buildings/rooftops
- [ ] Collisions work (don't fall through)
- [ ] Weapon pickups spread throughout

### Phase 7 Testing (Bots)
- [ ] Play for 30 seconds
- [ ] First bot spawns
- [ ] Every second, new bots spawn
- [ ] Bot patrol if you're far away
- [ ] Bot chases when you're close
- [ ] Bot attacks in melee range
- [ ] Can kill bots
- [ ] Bots respawn

### Phase 8 Testing (UI & Polish)
- [ ] Timer shows 10:00 at start
- [ ] Timer counts down each second
- [ ] Timer turns red when < 1 minute
- [ ] Press TAB to open scoreboard
- [ ] Scoreboard shows kills/deaths
- [ ] Scoreboard sorted by kills (highest first)
- [ ] Match ends when timer reaches 0:00

---

## CUSTOMIZATION GUIDE

### Change Player Speed
In `scripts/PlayerController.gd`, find:
```gdscript
var movement_speed: float = 5.0
var sprint_speed: float = 8.0
```

Change the numbers. Higher = faster.

### Change Jump Height
In `scripts/PlayerController.gd`:
```gdscript
var jump_force: float = 12.0
```

Higher = jumpier.

### Change Sprint Duration
In `scripts/PlayerController.gd`:
```gdscript
var max_stamina: float = 5.0
```

This is in seconds. Change to 8.0 for 8-second sprints.

### Change Mouse Sensitivity
In `scripts/PlayerController.gd`, find `_input()`:
```gdscript
head.rotate_y(-event.relative.x * 0.003)
camera.rotate_x(-event.relative.y * 0.003)
```

The `0.003` is sensitivity. Lower = slower, higher = faster.

### Change Weapon Damage
In `scripts/WeaponSystem.gd`, find `WEAPON_DEFINITIONS`:
```gdscript
"sword": Weapon.new("Sword", "melee", 25.0, ...)  # 25.0 is damage
```

Change the number (third parameter).

### Change Character Class Stats
In `scripts/CharacterClass.gd`, find the class (e.g., "scout"):
```gdscript
"scout": CharacterClass.new(
	"Scout",
	"Description",
	Color(0.3, 0.7, 1.0),
	7.0,    # movement_speed - change this
	10.0,   # sprint_speed
	14.0,   # jump_height
	75.0,   # max_health
	false,  # health_regen
	0.0,    # regen_rate
	1.2     # reload_multiplier
)
```

### Change Bot Difficulty
In `scripts/BotController.gd`:
```gdscript
var detection_range: float = 30.0    # How far they see
var attack_range: float = 20.0       # How close to attack
var attack_cooldown: float = 1.0     # Time between attacks
var movement_speed: float = 4.0      # How fast they move
```

### Add More Test Objects to Map
In `scripts/SceneBuilder.gd`, find `_create_test_environment()`:
```gdscript
_create_test_box(game_node, Vector3(5, 1, 0), Vector3(2, 2, 2), "TestBox1")
```

Add more lines with different positions:
```gdscript
_create_test_box(game_node, Vector3(15, 1, 15), Vector3(3, 4, 2), "TallBuilding")
```

---

## TROUBLESHOOTING

### "Godot can't find the project"
**Solution:**
1. Make sure `project.godot` file exists in the folder
2. Try "Import" instead of "Open" in Godot
3. Select the folder containing project.godot

### Game loads but no menu appears
**Solution:**
1. Check the bottom panel in Godot for error messages (red text)
2. Click "Output" tab to see logs
3. Look for errors about missing scripts

### Movement feels weird or controls unresponsive
**Solution:**
1. Click in the game window to focus it
2. Make sure mouse is captured (cursor should be locked)
3. If keys don't respond, check project.godot input mappings

### Player falls through ground
**Solution:**
1. In SceneBuilder, make sure GroundBody has:
   - CSGBox3D (visual representation)
   - CollisionShape3D (physics)
2. Check that collision layers aren't misconfigured

### Weapons don't work
**Solution:**
1. Make sure you picked up a weapon first
2. Pick them up from the colored boxes
3. Check that CombatSystem is attached to player
4. In console, check for "FIRE" or "HIT" messages

### Bots don't spawn
**Solution:**
1. Wait at least 30 seconds from game start
2. Check BotSpawner script is attached
3. Look for "[BOTSPAWNER]" messages in console

### FPS is low / game is slow
**Solution:**
1. Lower the physics frame rate in project.godot
2. Reduce number of bots in BotSpawner.gd
3. Check if running other heavy applications
4. In Godot, try smaller window resolution

### Can't see the scoreboard
**Solution:**
1. Make sure you pressed TAB (not just T)
2. Check that ScoreboardUI script is attached
3. Press TAB again to close (might be off-screen)

### Classes don't seem different
**Solution:**
1. Try Scout - should be MUCH faster
2. Try Tank - should be MUCH slower
3. Try Acrobat - should jump higher
4. Check console for "[CLASS] Applied class stats" message

---

## NEXT STEPS

### What to Do Now

1. **Run Phase 1 First**
   - Test movement, camera, sprint
   - Get comfortable with the project

2. **Read Phase Guides**
   - Open `PHASE_1_GUIDE.md`
   - Then `PHASES_2_4_GUIDE.md`
   - Then `PHASES_5_8_GUIDE.md`

3. **Test Each System**
   - Follow the testing checklist above
   - Customize values to your taste

4. **Make It Your Own**
   - Change colors of classes
   - Adjust weapon damage
   - Modify character stats

### Common Customization Projects

**Make it harder:**
- Reduce bot detection_range to 20
- Increase player health to 150 max
- Reduce bot spawn count to 3

**Make it easier:**
- Increase player speed
- Reduce enemy damage
- Increase bot detection_range

**Make it different:**
- Add new character class
- Change weapon stats
- Add new map decorations

### Learning Resources

**Godot Docs:** https://docs.godotengine.org/

**GDScript Basics:**
- Variables: `var name: Type = value`
- Functions: `func name(param: Type) -> ReturnType:`
- Classes: `class ClassName:`
- Signals: `signal name_changed(value)`

**3D Game Development:**
- CharacterBody3D for moving objects
- StaticBody3D for terrain/buildings
- RayCast3D for hit detection
- CSGBox3D for quick geometry

---

## SUPPORT & FEEDBACK

If you run into issues:
1. Check the console (Output panel in Godot)
2. Look for [ERROR], [DAMAGE], [FIRE], etc. messages
3. Try the Troubleshooting section above
4. Re-read the relevant phase guide

The code includes many `print()` statements for debugging:
- `[DAMAGE]` - When damage is dealt
- `[FIRE]` - When weapons fire
- `[CLASS]` - When class is applied
- `[BOTSPAWNER]` - When bots spawn
- `[RESPAWN]` - When player respawns

These messages help you understand what's happening!

---

## CONGRATULATIONS!

You now have a complete, playable 3D first-person combat game!

The foundation is solid and designed for expansion. You can:
- Add more weapons
- Create larger maps
- Improve bot AI
- Add game modes
- Add multiplayer
- Polish graphics and sound

This project demonstrates core game development concepts:
- Game architecture
- Input handling
- Physics and collision
- State machines (bot AI)
- Signal-based communication
- UI systems
- Game state management

**Happy game developing!** 🎮

