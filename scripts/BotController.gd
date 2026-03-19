# BotController.gd
# AI for bot players - uses simple state machine
# Attach to: Bot (CharacterBody3D node)

extends CharacterBody3D

# ============ BOT STATS ============
var bot_name: String = "Bot"
var is_bot: bool = true

# ============ MOVEMENT ============
var movement_speed: float = 4.0
var sprint_speed: float = 7.0
var jump_force: float = 12.0
var gravity: float = 32.0

# ============ AI STATE ============
enum AIState { IDLE, PATROL, CHASE, ATTACK, FLEE, DEAD }
var current_state: AIState = AIState.IDLE
var state_timer: float = 0.0

# ============ CHASE/ATTACK ============
var target: CharacterBody3D = null
var target_distance: float = 0.0
var detection_range: float = 30.0
var attack_range: float = 20.0
var last_attack_time: float = 0.0
var attack_cooldown: float = 1.0

# ============ PATROL ============
var patrol_points: Array[Vector3] = []
var current_patrol_index: int = 0
var patrol_timer: float = 0.0

# ============ REFERENCES ============
@onready var health_system: Node = get_node("HealthSystem")
@onready var weapon_system: Node = get_node("WeaponSystem")
@onready var combat_system: Node3D = get_node("CombatSystem")

func _ready():
	# Generate random patrol points if none provided
	if patrol_points.is_empty():
		_generate_patrol_points()

	# Give bot a random weapon to start
	weapon_system.pickup_weapon("sword")
	if randf() > 0.5:
		weapon_system.pickup_weapon("bow")

func _physics_process(delta: float):
	# Find nearest player
	_update_target()

	# Update AI state
	_update_ai_state(delta)

	# Apply gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Move bot
	move_and_slide()

func _update_target():
	"""Find the nearest player"""
	var game_node = get_tree().root.get_node("Game")
	if not game_node:
		return

	var player = game_node.get_node_or_null("Player")
	if not player or player == self:
		target = null
		return

	# Check if player is alive
	if player.has_node("HealthSystem"):
		var player_health = player.get_node("HealthSystem")
		if player_health.is_alive():
			target_distance = global_position.distance_to(player.global_position)
			target = player
		else:
			target = null
	else:
		target = null

func _update_ai_state(delta: float):
	"""Update bot's AI state and behavior"""
	# Check if dead
	if health_system.is_dead:
		current_state = AIState.DEAD
		return

	# State transitions
	if target and target_distance < detection_range:
		if target_distance < attack_range:
			current_state = AIState.ATTACK
		else:
			current_state = AIState.CHASE
	else:
		current_state = AIState.PATROL

	# Execute current state
	match current_state:
		AIState.PATROL:
			_patrol(delta)
		AIState.CHASE:
			_chase(delta)
		AIState.ATTACK:
			_attack(delta)
		AIState.IDLE:
			_idle(delta)

func _patrol(delta: float):
	"""Wander around patrol points"""
	if patrol_points.is_empty():
		_idle(delta)
		return

	var target_point = patrol_points[current_patrol_index]
	var direction = (target_point - global_position).normalized()
	direction.y = 0

	velocity.x = direction.x * movement_speed
	velocity.z = direction.z * movement_speed

	# Check if reached patrol point
	if global_position.distance_to(target_point) < 2.0:
		current_patrol_index = (current_patrol_index + 1) % patrol_points.size()

func _chase(delta: float):
	"""Chase the target player"""
	if not target:
		return

	var direction = (target.global_position - global_position).normalized()
	direction.y = 0

	# Sprint towards target
	velocity.x = direction.x * sprint_speed
	velocity.z = direction.z * sprint_speed

	# Jump over obstacles occasionally
	if is_on_floor() and randf() > 0.9:
		velocity.y = jump_force

func _attack(delta: float):
	"""Attack the target player"""
	if not target:
		return

	var direction = (target.global_position - global_position).normalized()
	direction.y = 0

	# Move slightly towards target
	velocity.x = direction.x * movement_speed * 0.5
	velocity.z = direction.z * movement_speed * 0.5

	# Attack with equipped weapon
	last_attack_time -= delta
	if last_attack_time <= 0:
		_perform_attack()
		last_attack_time = attack_cooldown

func _idle(delta: float):
	"""Stand still"""
	velocity.x = 0
	velocity.z = 0

func _perform_attack():
	"""Execute attack based on weapon type"""
	if not weapon_system.current_weapon:
		return

	var weapon = weapon_system.current_weapon

	if weapon.weapon_type == "melee":
		# Right mouse button = melee
		Input.action_press("melee")
		await get_tree().process_frame
		Input.action_release("melee")
	else:
		# Left mouse button = ranged
		Input.action_press("fire")
		await get_tree().process_frame
		Input.action_release("fire")

func _generate_patrol_points():
	"""Generate random patrol points around spawn"""
	var spawn_pos = global_position
	for i in range(4):
		var angle = (i / 4.0) * TAU
		var point = spawn_pos + Vector3(cos(angle), 0, sin(angle)) * 20.0
		patrol_points.append(point)

