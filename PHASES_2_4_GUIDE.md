# PHASE 2: Health, Damage, Death, Respawn

## Overview
Phase 2 adds a complete health system, damage mechanics, death handling, and instant respawn functionality.

## Files Added/Modified
- `scripts/HealthSystem.gd` - New
- `scripts/SceneBuilder.gd` - Modified to include HealthSystem

## HealthSystem.gd - Key Features

### Health Stats
```gdscript
max_health = 100.0
current_health = 100.0
health_regen_enabled = false
health_regen_rate = 5.0  # Customize based on character class
```

### Main Functions
```gdscript
take_damage(damage_amount: float, damage_source: String = "Unknown")
# Apply damage to player, trigger death if health <= 0

heal(heal_amount: float)
# Heal the player (capped at max_health)

set_respawn_point(new_point: Vector3)
# Set where player respawns

set_max_health(new_max: float)
# Used for character classes with different health values

get_health_percentage() -> float
# Returns 0-1 for UI bars

is_alive() -> bool
# Returns true if not dead
```

### Signals Emitted
- `health_changed(new_health, max_health)` - When health changes
- `player_died(killer_name)` - When player dies
- `player_respawned()` - When player respawns

## Testing Phase 2

### Test 1: Basic Damage
1. Run the game
2. In the console, type: `get_tree().root.get_node("Game/Player/HealthSystem").take_damage(25, "Test")`
3. You should see health decrease in the UI

### Test 2: Death and Respawn
1. Damage player for 100 points (instant death)
2. You should see "DEAD - Respawning..." in red
3. Player should instantly respawn with full health
4. Deaths counter should increase

### Test 3: Heal
1. In console: `get_tree().root.get_node("Game/Player/HealthSystem").heal(50)`
2. Health should increase

## Integration with Other Systems
HealthSystem is already hooked up to:
- **GameUI.gd** - Displays health bar and updates on changes
- **CombatSystem.gd** - Calls take_damage() when weapons hit
- **WeaponSystem.gd** - Tracks kills

## Customization for Character Classes
You'll change these per class in Phase 5:
```gdscript
max_health = 100.0          # Tank: 150, Light: 75
health_regen_enabled = false # Regen class: true
health_regen_rate = 5.0     # Regen class: 10.0
```

---

# PHASE 3: Weapon Pickup System & Melee Weapons

## Overview
Phase 3 implements weapon mechanics: pickup system, inventory management, and melee attack system with hit detection.

## Files Added/Modified
- `scripts/WeaponSystem.gd` - New (Weapon class, pickup, inventory, firing)
- `scripts/WeaponPickup.gd` - New (World pickups)
- `scripts/CombatSystem.gd` - New (Attack detection & hit effects)
- `scripts/SceneBuilder.gd` - Modified to add weapons & pickups

## WeaponSystem.gd - Key Features

### Weapon Class Definition
```gdscript
class Weapon:
	name: String
	weapon_type: String  # "melee" or "ranged"
	damage: float
	fire_rate: float  # Shots per second
	range: float  # Effective range
	reload_time: float  # For ranged weapons
	ammo_capacity: int
	current_ammo: int
```

### Pre-Defined Weapons
```gdscript
"sword": damage=25, fire_rate=2.0, range=2.5
"spear": damage=30, fire_rate=1.5, range=3.0
"axe": damage=35, fire_rate=1.0, range=2.5
"dagger": damage=15, fire_rate=4.0, range=1.5
"longsword": damage=28, fire_rate=1.8, range=2.8
"bow": damage=50, fire_rate=0.8, range=50.0, reload_time=1.5
"pistol": damage=20, fire_rate=5.0, range=30.0, reload_time=1.2
```

### Main Functions
```gdscript
pickup_weapon(weapon_name: String) -> bool
# Add weapon to inventory, auto-equip if empty

equip_weapon(index: int) -> bool
# Switch to weapon in inventory

fire_weapon() -> bool
# Fire equipped weapon (ranged: use ammo, melee: always works)

reload_weapon() -> bool
# Reload ranged weapons

get_current_weapon_name() -> String
# Get equipped weapon name
```

### Signals
- `weapon_equipped(weapon)` - Weapon equipped
- `weapon_dropped(weapon)` - Weapon dropped
- `ammo_changed(current, max)` - Ammo count changed
- `weapon_fired(weapon)` - Weapon fired
- `weapon_reloading()` - Started reloading
- `weapon_reload_complete(weapon)` - Reload finished

## CombatSystem.gd - Key Features

### Attack Types
**Melee:**
- Uses RayCast + shape query for hit detection
- Hits all targets in range cone
- Damage varies by weapon

**Ranged:**
- Uses RayCast from camera forward
- Single target per shot
- Requires ammo (uses WeaponSystem.fire_weapon())

### Headshot Detection
- Ranged weapons: 2x damage multiplier on headshots
- Check if hit position is above target head

### Signals
- `melee_attack_started()`
- `ranged_attack_started()`
- `target_hit(target, damage, is_headshot)`

## WeaponPickup.gd - Key Features

Creates pickupable weapons in the world:
```gdscript
@export var weapon_name: String = "sword"
@export var respawn_after_pickup: bool = true
@export var respawn_delay: float = 5.0
```

Automatically respawns weapons after pickup if enabled.

## Testing Phase 3

### Test 1: Pickup Weapon
1. Run game, move to one of the colored boxes (weapon pickups)
2. You should see pickup message in console
3. UI should show equipped weapon name

### Test 2: Melee Attack
1. Pick up "sword" or "axe"
2. Press right mouse button (melee) near a box
3. You should see "HIT" message if you hit something

### Test 3: Ranged Attack
1. Pick up "bow" or "pistol"
2. Aim at a box with mouse
3. Click left mouse button to fire
4. UI should show ammo count decreasing

### Test 4: Reload
1. Use up ammo (fire several times)
2. Press R to reload
3. UI should show "Reloading..." and ammo should refill

## Integration Points
- Weapons automatically talk to HealthSystem via CombatSystem
- UI updates automatically via signals
- Pickups use Area3D collision detection

---

# PHASE 4: Ranged Weapons, Ammo, Reload System

## Overview
Phase 4 expands weapons with full ammo system, reload mechanics, and ranged weapon polish.

## Already Implemented!
Phases 2-4 are fully implemented in the code. The ammo/reload system is already in:
- `WeaponSystem.gd` - fire_weapon(), reload_weapon(), ammo tracking
- `CombatSystem.gd` - ranged hit detection with headshots
- `GameUI.gd` - ammo display

## Key Features
- Ammo capacity per weapon
- Reload time per weapon
- Ranged weapons require ammo
- Melee weapons unlimited (no ammo)
- Headshot detection: 2x damage
- Fire rate limiting (can't spam)

## Testing Phase 4
1. Pick up "bow" and "pistol"
2. Fire until ammo is empty
3. Press R to reload
4. Try aiming for headshots (above center of target)

---

# PHASE 5: Character Classes

## Overview
Phase 5 adds 5 selectable character classes with different stats, then implements class selection before match starts.

## Implementation Steps

### Step 1: Create CharacterClass.gd

