# WeaponPickup.gd
# Allows players to pick up weapons from the world
# Attach to: Area3D nodes with weapon models

extends Area3D

@export var weapon_name: String = "sword"
@export var respawn_after_pickup: bool = true
@export var respawn_delay: float = 5.0

var is_available: bool = true
var respawn_timer: float = 0.0

# ============ REFERENCES ============
var pickup_visual: Node3D

func _ready():
	# Connect to body_entered signal
	body_entered.connect(_on_body_entered)

	# Store reference to visual
	pickup_visual = get_child(0)

func _physics_process(delta: float):
	# Handle respawn timer
	if not is_available:
		respawn_timer -= delta
		if respawn_timer <= 0:
			_respawn_weapon()

func _on_body_entered(body: Node3D):
	"""Called when a CharacterBody3D enters this pickup area"""
	if not is_available:
		return

	# Check if it's the player
	if not body.has_node("WeaponSystem"):
		return

	var weapon_system = body.get_node("WeaponSystem")

	# Attempt to pick up weapon
	if weapon_system.pickup_weapon(weapon_name):
		is_available = false

		# Hide visual
		if pickup_visual:
			pickup_visual.visible = false

		# Set up respawn if enabled
		if respawn_after_pickup:
			respawn_timer = respawn_delay

		print("[PICKUP] %s picked up weapon from %s" % [body.name, name])

func _respawn_weapon():
	"""Respawn the weapon"""
	is_available = true
	respawn_timer = 0

	if pickup_visual:
		pickup_visual.visible = true

	print("[RESPAWN] Weapon respawned: %s" % name)

func is_weapon_available() -> bool:
	return is_available

