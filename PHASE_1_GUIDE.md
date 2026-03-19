# PHASE 1: Project Setup, Input System, Player Movement, Camera & Sprint

## Overview
Phase 1 establishes the foundation for the entire game with player movement, camera controls, and a sprint system with stamina management.

## What You Now Have

### 1. **Project Structure**
```
PlatformerGame/
├── project.godot           # Project configuration with input mappings
├── scripts/
│   ├── PlayerController.gd  # Player movement, camera, sprint logic
│   ├── GameManager.gd       # Game state management
│   └── SceneBuilder.gd      # Scene creation script
├── scenes/
│   ├── main_menu/
│   │   └── main_menu.tscn  # Main menu scene
│   └── game/
│       └── game.tscn        # Game scene
└── assets/                  # (Prepared for future content)
```

### 2. **Input Mappings** (Already configured in project.godot)
- **move_forward** → W
- **move_backward** → S
- **move_left** → A
- **move_right** → D
- **jump** → SPACE
- **sprint** → LEFT SHIFT
- **fire** → Left Mouse Button (for future phases)
- **reload** → R (for future phases)
- **melee** → Right Mouse Button (for future phases)

### 3. **Player Controller Script (PlayerController.gd)**
**Key Features:**
- WASD movement in all directions
- Mouse look with camera rotation (pitch & yaw)
- Jumping with gravity physics
- Sprint system with 5-second maximum duration
- Stamina regeneration when not sprinting
- First-person perspective with head + camera separation

**Important Stats (Customizable):**
```gdscript
movement_speed = 5.0      # Walk speed
sprint_speed = 8.0        # Sprint speed
jump_force = 12.0         # Jump height
max_stamina = 5.0         # Max sprint duration
stamina_drain_rate = 1.0  # Stamina depletes this fast
stamina_regen_rate = 2.0  # Stamina regenerates this fast
```

### 4. **Scene Structure**

**Player Node Tree:**
```
Player (CharacterBody3D)
├── PlayerController.gd (script)
├── Head (Node3D)
│   └── Camera3D
└── CollisionShape3D (Capsule shape)
```

**Game Node Tree:**
```
Game (Node3D)
├── GameManager (Node)
│   └── GameManager.gd (script)
├── Player (CharacterBody3D)
│   ├── [As above]
├── GroundBody (StaticBody3D)
│   ├── Ground (CSGBox3D - visual)
│   └── CollisionShape3D
└── TestBox1-4 (StaticBody3D for testing)
    ├── CSGBox3D (visual)
    └── CollisionShape3D
```

## How to Test Phase 1

### Step 1: Open Godot
1. Download Godot 4.x from https://godotengine.org/download
2. Open the project folder: `C:\Users\anish\IdeaProjects\PlatformerGame`
3. Godot will recognize the project by the `project.godot` file

### Step 2: Run the Project
1. Click "Play" (F5) or press the play button
2. You should see the main menu

### Step 3: Test Player Movement
1. Click "Play (Phase 1 Test)" button
2. The game will load and create the scene automatically
3. You should see a simple test environment with boxes and a ground plane
4. Mouse cursor should lock to window (press Escape if needed)

### Step 4: Test Controls
Try these controls in order:

**Movement:**
- Press W, A, S, D to move in all directions
- The camera should follow your mouse movement
- Look around with mouse - move mouse to rotate view
- Mouse sensitivity is set to 0.003 (adjustable in PlayerController.gd)

**Jumping:**
- Press SPACE while on the ground
- You should jump up and fall back down with gravity

**Sprint:**
- Press and hold LEFT SHIFT while moving
- Character moves faster (8 units/s instead of 5 units/s)
- You can only sprint for 5 seconds max
- When stamina runs out, you'll automatically stop sprinting
- Stamina regenerates at 2x the drain rate when not sprinting

**Visual Feedback (Coming in Phase 2):**
- Currently there's no visual stamina bar yet
- In the console (bottom of Godot), you can see game logs

### Step 5: Debug Information
Open the Script Editor in Godot and add this to the Player scene to see debug info:

In `scripts/PlayerController.gd`, add to `_physics_process`:
```gdscript
# Debug output (optional, remove after testing)
if frame_count % 60 == 0:  # Print every 60 frames
    print("Stamina: %.2f / %.2f | Speed: %.2f" % [current_stamina, max_stamina, velocity.length()])
```

### Step 6: Verify Everything Works
Checklist:
- ✓ Main menu loads
- ✓ Game starts when "Play" is clicked
- ✓ Can move with WASD
- ✓ Camera looks around with mouse
- ✓ Can jump with SPACE
- ✓ Can sprint with SHIFT (moves faster)
- ✓ Sprint stops after ~5 seconds
- ✓ Can't sprint continuously
- ✓ Stamina regenerates after not sprinting
- ✓ Collides with boxes and ground

## Phase 1 Script Details

### PlayerController.gd Functions
```gdscript
get_current_stamina() -> float
# Returns current stamina value (0.0 - 5.0)

get_max_stamina() -> float
# Returns max stamina (always 5.0)

get_stamina_percentage() -> float
# Returns 0-1 value for UI bars (will use this in Phase 2)

is_moving() -> bool
# Returns true if player is pressing any movement keys
```

## Customization Guide

### To Change Movement Speed
In `scripts/PlayerController.gd`, line ~8:
```gdscript
var movement_speed: float = 5.0   # Change this number (units/second)
var sprint_speed: float = 8.0     # Change this number
```

### To Change Jump Height
In `scripts/PlayerController.gd`, line ~9:
```gdscript
var jump_force: float = 12.0  # Increase for higher jumps
```

### To Change Sprint Duration
In `scripts/PlayerController.gd`, line ~14:
```gdscript
var max_stamina: float = 5.0  # Change duration in seconds
```

### To Change Mouse Sensitivity
In `scripts/PlayerController.gd`, in `_input()` function:
```gdscript
head.rotate_y(-event.relative.x * 0.003)  # 0.003 = sensitivity
camera.rotate_x(-event.relative.y * 0.003)
```
Increase the value for faster mouse, decrease for slower

### To Add More Test Objects
In `scripts/SceneBuilder.gd`:
```gdscript
_create_test_box(game_node, Vector3(X, Y, Z), Vector3(WIDTH, HEIGHT, DEPTH), "Name")
```

## Troubleshooting

### Scene doesn't load / Error about missing script
**Solution:** Make sure scripts are in `res://scripts/` folder and paths in scenes match exactly

### Player falls through ground
**Solution:** Check that GroundBody has both CSGBox3D (visual) and CollisionShape3D (physics)

### Can't look around with mouse
**Solution:** 
- Click in the game window to focus it
- Check that `Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)` is in PlayerController.gd

### Movement feels slow/fast
**Solution:** Adjust `movement_speed` and `sprint_speed` in PlayerController.gd

### Mouse sensitivity too high/low
**Solution:** Adjust the 0.003 value in the `_input()` function of PlayerController.gd

## Next Steps
After verifying Phase 1 works:
1. You can customize movement speeds, jump height, and sprint duration
2. You're ready for Phase 2: Health, Damage, Death, and Respawn

## Summary
You now have:
- ✓ Complete input system (WASD, mouse, jump, sprint)
- ✓ First-person camera with mouse look
- ✓ Gravity and jumping physics
- ✓ Sprint system with stamina management
- ✓ Collision system working
- ✓ Test environment to verify everything

The code is structured to easily add weapons, health, damage, and AI in future phases!

