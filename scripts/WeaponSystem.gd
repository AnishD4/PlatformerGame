# WeaponSystem.gd
# Manages weapon pickup, inventory, and equipped weapon
# Attached to: Player (CharacterBody3D node)

extends Node

# ============ WEAPON DATA ============
class Weapon:
	var name: String
	var weapon_type: String  # "melee" or "ranged"
	var damage: float
	var fire_rate: float  # Shots per second
	var range: float  # Effective range in units
	var reload_time: float  # For ranged weapons
	var ammo_capacity: int
	var current_ammo: int
	var is_equipped: bool = false

	func _init(p_name: String, p_type: String, p_damage: float, p_fire_rate: float,
			p_range: float, p_reload: float, p_capacity: int):
		name = p_name
		weapon_type = p_type
		damage = p_damage
		fire_rate = p_fire_rate
		range = p_range
		reload_time = p_reload
		ammo_capacity = p_capacity
		current_ammo = p_capacity

# ============ WEAPON DEFINITIONS ============
var WEAPON_DEFINITIONS = {
	"sword": Weapon.new("Sword", "melee", 25.0, 2.0, 2.5, 0.0, -1),
	"spear": Weapon.new("Spear", "melee", 30.0, 1.5, 3.0, 0.0, -1),
	"axe": Weapon.new("Battle Axe", "melee", 35.0, 1.0, 2.5, 0.0, -1),
	"dagger": Weapon.new("Dagger", "melee", 15.0, 4.0, 1.5, 0.0, -1),
	"longsword": Weapon.new("Longsword", "melee", 28.0, 1.8, 2.8, 0.0, -1),
	"bow": Weapon.new("Bow", "ranged", 50.0, 0.8, 50.0, 1.5, 30),
	"pistol": Weapon.new("Pistol", "ranged", 20.0, 5.0, 30.0, 1.2, 30),
}

# ============ INVENTORY ============
var inventory: Array[Weapon] = []
var current_weapon_index: int = -1
var current_weapon: Weapon = null

# ============ COMBAT STATE ============
var is_reloading: bool = false
var reload_timer: float = 0.0
var last_fire_time: float = 0.0
var can_fire: bool = true

# ============ SIGNALS ============
signal weapon_equipped(weapon: Weapon)
signal weapon_dropped(weapon: Weapon)
signal ammo_changed(ammo: int, max_ammo: int)
signal weapon_fired(weapon: Weapon)
signal weapon_reloading()
signal weapon_reload_complete(weapon: Weapon)

# ============ REFERENCES ============
@onready var player: CharacterBody3D = get_parent()

func _ready():
	pass

func _physics_process(delta: float):
	# Update reload timer
	if is_reloading:
		reload_timer -= delta
		if reload_timer <= 0:
			_reload_complete()

	# Update fire rate cooldown
	if not can_fire:
		last_fire_time -= delta
		if last_fire_time <= 0:
			can_fire = true

func pickup_weapon(weapon_name: String) -> bool:
	"""Add a weapon to inventory"""
	if not WEAPON_DEFINITIONS.has(weapon_name):
		print("[ERROR] Unknown weapon: ", weapon_name)
		return false

	# Create a new weapon instance
	var weapon_def = WEAPON_DEFINITIONS[weapon_name]
	var new_weapon = Weapon.new(weapon_def.name, weapon_def.weapon_type,
							weapon_def.damage, weapon_def.fire_rate,
							weapon_def.range, weapon_def.reload_time, weapon_def.ammo_capacity)

	inventory.append(new_weapon)

	# Auto-equip if no weapon equipped
	if current_weapon == null:
		equip_weapon(inventory.size() - 1)

	print("[WEAPON] %s picked up %s" % [player.name, new_weapon.name])
	return true

func equip_weapon(index: int) -> bool:
	"""Switch to a weapon in inventory"""
	if index < 0 or index >= inventory.size():
		print("[ERROR] Invalid weapon index: ", index)
		return false

	# Unequip current weapon
	if current_weapon != null:
		current_weapon.is_equipped = false

	# Equip new weapon
	current_weapon_index = index
	current_weapon = inventory[index]
	current_weapon.is_equipped = true
	is_reloading = false

	print("[WEAPON] Equipped: %s (Ammo: %d / %d)" % [current_weapon.name, current_weapon.current_ammo, current_weapon.ammo_capacity])
	emit_signal("weapon_equipped", current_weapon)
	return true

func fire_weapon() -> bool:
	"""Fire the currently equipped weapon"""
	if current_weapon == null or not can_fire or is_reloading:
		return false

	# Check ammo for ranged weapons
	if current_weapon.weapon_type == "ranged":
		if current_weapon.current_ammo <= 0:
			print("[AMMO] Out of ammo! Reload with R")
			return false
		current_weapon.current_ammo -= 1
		emit_signal("ammo_changed", current_weapon.current_ammo, current_weapon.ammo_capacity)

	# Fire rate cooldown
	can_fire = false
	last_fire_time = 1.0 / current_weapon.fire_rate

	print("[FIRE] %s fired %s (Ammo: %d)" % [player.name, current_weapon.name, current_weapon.current_ammo])
	emit_signal("weapon_fired", current_weapon)
	return true

func reload_weapon() -> bool:
	"""Reload the current weapon"""
	if current_weapon == null or is_reloading:
		return false

	if current_weapon.weapon_type == "melee":
		return false  # Melee weapons don't reload

	if current_weapon.current_ammo == current_weapon.ammo_capacity:
		print("[RELOAD] Already fully loaded")
		return false

	is_reloading = true
	reload_timer = current_weapon.reload_time
	print("[RELOAD] Reloading %s..." % current_weapon.name)
	emit_signal("weapon_reloading")
	return true

func _reload_complete():
	"""Finish reloading"""
	if current_weapon != null:
		current_weapon.current_ammo = current_weapon.ammo_capacity
		is_reloading = false
		print("[RELOAD] %s reload complete (Ammo: %d)" % [current_weapon.name, current_weapon.current_ammo])
		emit_signal("weapon_reload_complete", current_weapon)
		emit_signal("ammo_changed", current_weapon.current_ammo, current_weapon.ammo_capacity)

func drop_weapon() -> bool:
	"""Drop the current weapon"""
	if current_weapon == null:
		return false

	var dropped_weapon = current_weapon
	inventory.remove_at(current_weapon_index)
	current_weapon = null
	current_weapon_index = -1

	print("[WEAPON] Dropped: %s" % dropped_weapon.name)
	emit_signal("weapon_dropped", dropped_weapon)
	return true

func switch_to_next_weapon() -> bool:
	"""Switch to next weapon in inventory"""
	if inventory.is_empty():
		return false

	var next_index = (current_weapon_index + 1) % inventory.size()
	return equip_weapon(next_index)

def get_current_weapon_name() -> String:
	if current_weapon == null:
		return "None"
	return current_weapon.name

func get_current_ammo() -> int:
	if current_weapon == null or current_weapon.weapon_type == "melee":
		return -1
	return current_weapon.current_ammo

func get_current_ammo_max() -> int:
	if current_weapon == null or current_weapon.weapon_type == "melee":
		return -1
	return current_weapon.ammo_capacity

func is_melee_weapon() -> bool:
	if current_weapon == null:
		return false
	return current_weapon.weapon_type == "melee"

func is_ranged_weapon() -> bool:
	if current_weapon == null:
		return false
	return current_weapon.weapon_type == "ranged"

func get_weapon_count() -> int:
	return inventory.size()

func get_inventory() -> Array[Weapon]:
	return inventory

