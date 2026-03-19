# HealthSystem.gd
# Manages player health, damage, death, and respawn
# Attached to: Player (CharacterBody3D node)

extends Node

# ============ HEALTH STATS ============
var max_health: float = 100.0
var current_health: float = 100.0
var health_regen_enabled: bool = false
var health_regen_rate: float = 5.0  # Health per second

# ============ DEATH & RESPAWN ============
var is_dead: bool = false
var deaths: int = 0
var kills: int = 0

# ============ RESPAWN SETTINGS ============
var respawn_point: Vector3 = Vector3(0, 5, 0)
var respawn_delay: float = 0.1  # Instant respawn
var respawn_timer: float = 0.0

# ============ SIGNALS ============
signal health_changed(new_health: float, max_health: float)
signal player_died(killer_name: String)
signal player_respawned()

# ============ REFERENCES ============
@onready var player_controller: CharacterBody3D = get_parent()

func _ready():
	current_health = max_health
	emit_signal("health_changed", current_health, max_health)

func _physics_process(delta: float):
	# Update respawn timer
	if is_dead:
		respawn_timer -= delta
		if respawn_timer <= 0:
			_respawn()

	# Regenerate health if enabled
	if health_regen_enabled and not is_dead and current_health < max_health:
		current_health += health_regen_rate * delta
		if current_health > max_health:
			current_health = max_health
		emit_signal("health_changed", current_health, max_health)

func take_damage(damage_amount: float, damage_source: String = "Unknown"):
	"""Apply damage to the player"""
	if is_dead:
		return

	current_health -= damage_amount
	emit_signal("health_changed", current_health, max_health)

	print("[DAMAGE] %s took %.1f damage from %s (Health: %.1f)" % [player_controller.name, damage_amount, damage_source, current_health])

	if current_health <= 0:
		_die(damage_source)

func heal(heal_amount: float):
	"""Heal the player"""
	if is_dead:
		return

	current_health += heal_amount
	if current_health > max_health:
		current_health = max_health

	emit_signal("health_changed", current_health, max_health)
	print("[HEAL] %s healed for %.1f (Health: %.1f)" % [player_controller.name, heal_amount, current_health])

func _die(killer_name: String = "Unknown"):
	"""Handle player death"""
	is_dead = true
	deaths += 1

	print("[DEATH] %s was killed by %s" % [player_controller.name, killer_name])
	emit_signal("player_died", killer_name)

	# Start respawn timer
	respawn_timer = respawn_delay

func _respawn():
	"""Respawn the player"""
	is_dead = false
	current_health = max_health
	respawn_timer = 0

	# Move player to respawn point
	player_controller.position = respawn_point
	player_controller.velocity = Vector3.ZERO

	print("[RESPAWN] %s respawned at %s" % [player_controller.name, respawn_point])
	emit_signal("player_respawned")
	emit_signal("health_changed", current_health, max_health)

func set_respawn_point(new_point: Vector3):
	"""Set where the player respawns"""
	respawn_point = new_point

func set_max_health(new_max: float):
	"""Change max health (for character classes)"""
	max_health = new_max
	current_health = min(current_health, max_health)
	emit_signal("health_changed", current_health, max_health)

func get_health_percentage() -> float:
	"""Returns 0-1 for health bar UI"""
	return current_health / max_health

func is_alive() -> bool:
	"""Returns true if player is not dead"""
	return not is_dead

# ============ STAT GETTERS ============
func get_current_health() -> float:
	return current_health

func get_max_health() -> float:
	return max_health

func get_kills() -> int:
	return kills

func get_deaths() -> int:
	return deaths

func add_kill():
	"""Called when this player kills someone"""
	kills += 1
	print("[KILL] %s now has %d kills" % [player_controller.name, kills])

