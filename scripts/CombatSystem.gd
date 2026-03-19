# CombatSystem.gd
# Handles melee attacks, ranged attacks, and hit detection
# Attached to: Player (CharacterBody3D node)

extends Node3D

# ============ RAYCAST FOR RANGED ATTACKS ============
var raycast: RayCast3D

# ============ MELEE ATTACK STATE ============
var melee_attack_active: bool = false
var melee_attack_cooldown: float = 0.0
var melee_hit_targets: Array[Node3D] = []  # Targets hit in current attack

# ============ SIGNALS ============
signal melee_attack_started()
signal ranged_attack_started()
signal target_hit(target: Node3D, damage: float, is_headshot: bool)

# ============ REFERENCES ============
@onready var player: CharacterBody3D = get_parent()
@onready var weapon_system: Node = player.get_node("WeaponSystem")
@onready var health_system: Node = player.get_node("HealthSystem")
@onready var camera: Camera3D = player.get_node("Head/Camera3D")

func _ready():
	# Create raycast for ranged attacks
	raycast = RayCast3D.new()
	raycast.name = "AttackRaycast"
	add_child(raycast)

	# Connect to weapon signals
	weapon_system.weapon_fired.connect(_on_weapon_fired)

func _input(event: InputEvent):
	# Melee attack
	if event.is_action_pressed("melee"):
		_perform_melee_attack()

	# Ranged attack (fire)
	if event.is_action_pressed("fire"):
		_perform_ranged_attack()

	# Reload
	if event.is_action_pressed("reload"):
		weapon_system.reload_weapon()

func _physics_process(delta: float):
	# Update melee cooldown
	if melee_attack_cooldown > 0:
		melee_attack_cooldown -= delta

func _perform_melee_attack():
	"""Execute a melee attack"""
	if weapon_system.current_weapon == null or weapon_system.current_weapon.weapon_type != "melee":
		return

	if melee_attack_cooldown > 0:
		return  # Still on cooldown

	var weapon = weapon_system.current_weapon
	melee_attack_active = true
	melee_hit_targets.clear()
	melee_attack_cooldown = 1.0 / weapon.fire_rate

	print("[MELEE] %s attacking with %s" % [player.name, weapon.name])
	emit_signal("melee_attack_started")

	# Perform melee hit detection
	_perform_melee_detection(weapon.range, weapon.damage)

func _perform_melee_detection(range: float, damage: float):
	"""Detect melee targets in front of the player"""
	var space_state = get_world_3d().direct_space_state
	var camera_pos = camera.global_position
	var camera_forward = -camera.global_transform.basis.z

	# Create a shape query for melee range
	var query = PhysicsShapeQueryParameters3D.new()
	var shape = SphereShape3D.new()
	shape.radius = range
	query.shape = shape
	query.transform.origin = camera_pos + camera_forward * (range / 2)

	var results = space_state.intersect_shape(query)

	for result in results:
		var collider = result["collider"]
		if collider == player:
			continue  # Don't hit yourself

		# Check if it's another player or bot
		if collider.has_node("HealthSystem"):
			var target_health = collider.get_node("HealthSystem")

			if collider not in melee_hit_targets:
				melee_hit_targets.append(collider)
				target_health.take_damage(damage, player.name)

				# Check for headshot (simple: if above center)
				var is_headshot = collider.position.y < camera_pos.y
				emit_signal("target_hit", collider, damage, is_headshot)

				health_system.add_kill()
				print("[HIT] %s hit %s for %.1f damage (Headshot: %s)" % [player.name, collider.name, damage, is_headshot])

func _perform_ranged_attack():
	"""Execute a ranged attack"""
	if weapon_system.current_weapon == null or weapon_system.current_weapon.weapon_type != "ranged":
		return

	if not weapon_system.fire_weapon():
		return

	var weapon = weapon_system.current_weapon

	print("[RANGED] %s fired %s" % [player.name, weapon.name])
	emit_signal("ranged_attack_started")

	# Perform ranged hit detection
	_perform_ranged_detection(weapon.range, weapon.damage)

func _perform_ranged_detection(range: float, damage: float):
	"""Detect ranged targets using raycast"""
	var space_state = get_world_3d().direct_space_state
	var camera_pos = camera.global_position
	var camera_forward = -camera.global_transform.basis.z

	# Create raycast query
	var query = PhysicsRayQueryParameters3D.create(camera_pos, camera_pos + camera_forward * range)
	query.exclude = [player]  # Don't hit yourself

	var result = space_state.intersect_ray(query)

	if result:
		var target = result["collider"]

		# Check if target has health system (player or bot)
		if target.has_node("HealthSystem"):
			var target_health = target.get_node("HealthSystem")

			# Check for headshot - targets with "Head" node
			var is_headshot = false
			if target.has_node("Head"):
				var hit_point = result["position"]
				var target_head_pos = target.get_node("Head").global_position
				if hit_point.y > target_head_pos.y - 0.3:  # Close to head
					is_headshot = true
					damage *= 2.0  # Headshot multiplier

			target_health.take_damage(damage, player.name)
			health_system.add_kill()

			emit_signal("target_hit", target, damage, is_headshot)
			print("[HIT] %s shot %s for %.1f damage (Headshot: %s)" % [player.name, target.name, damage, is_headshot])

func _on_weapon_fired(weapon):
	"""Called when weapon is fired"""
	_perform_ranged_detection(weapon.range, weapon.damage)

