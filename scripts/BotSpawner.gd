# BotSpawner.gd
# Spawns bots to fill empty player slots
# Attach to: BotSpawner (Node) in the game scene

extends Node

# ============ BOT SETTINGS ============
var max_bots: int = 7  # Max 8 players total, 1 is the human player
var current_bots: Array[CharacterBody3D] = []
var spawn_points: Array[Vector3] = [
	Vector3(10, 2, 10),
	Vector3(-10, 2, 10),
	Vector3(10, 2, -10),
	Vector3(-10, 2, -10),
	Vector3(20, 2, 0),
	Vector3(-20, 2, 0),
	Vector3(0, 2, 20),
	Vector3(0, 2, -20),
]

var spawn_timer: float = 30.0  # Spawn bots after 30 seconds
var spawn_interval: float = 1.0  # Spawn one bot per second
var spawn_counter: float = 0.0

# ============ GAME STATE ============
var match_started: bool = false

# ============ REFERENCES ============
@onready var game_node = get_tree().root.get_node("Game")

func _ready():
	GameState.connect("game_started", _on_game_started)
	print("[BOTSPAWNER] Bot spawner initialized")

func _physics_process(delta: float):
	if not match_started:
		return

	# Check if we need more bots
	if current_bots.size() < max_bots:
		spawn_timer -= delta

		if spawn_timer <= 0:
			spawn_counter -= delta
			if spawn_counter <= 0:
				_spawn_bot()
				spawn_counter = spawn_interval

func _spawn_bot():
	"""Spawn a single bot"""
	if current_bots.size() >= max_bots:
		return

	# Choose spawn point
	var spawn_index = current_bots.size() % spawn_points.size()
	var spawn_pos = spawn_points[spawn_index]

	# Create bot
	var bot = CharacterBody3D.new()
	bot.name = "Bot_%d" % (current_bots.size() + 1)
	bot.position = spawn_pos
	bot.set_script(load("res://scripts/BotController.gd"))

	# Add required components
	var head = Node3D.new()
	head.name = "Head"
	bot.add_child(head)

	var camera = Camera3D.new()
	camera.name = "Camera3D"
	head.add_child(camera)

	var collision_shape = CollisionShape3D.new()
	collision_shape.name = "CollisionShape3D"
	var capsule_shape = CapsuleShape3D.new()
	capsule_shape.radius = 0.4
	capsule_shape.height = 2.0
	collision_shape.shape = capsule_shape
	bot.add_child(collision_shape)

	var health_system = Node.new()
	health_system.name = "HealthSystem"
	health_system.set_script(load("res://scripts/HealthSystem.gd"))
	bot.add_child(health_system)

	var weapon_system = Node.new()
	weapon_system.name = "WeaponSystem"
	weapon_system.set_script(load("res://scripts/WeaponSystem.gd"))
	bot.add_child(weapon_system)

	var combat_system = Node3D.new()
	combat_system.name = "CombatSystem"
	combat_system.set_script(load("res://scripts/CombatSystem.gd"))
	bot.add_child(combat_system)

	# Add to scene
	game_node.add_child(bot)
	current_bots.append(bot)

	# Apply random class
	var classes = CharacterClass.get_class_names()
	var random_class = classes[randi() % classes.size()]
	var char_class = CharacterClass.get_class(random_class)

	bot.movement_speed = char_class.movement_speed
	bot.sprint_speed = char_class.sprint_speed
	bot.jump_force = char_class.jump_height
	health_system.max_health = char_class.max_health
	health_system.current_health = char_class.max_health
	health_system.health_regen_enabled = char_class.health_regen_enabled
	health_system.health_regen_rate = char_class.health_regen_rate

	print("[BOTSPAWNER] Spawned %s with class %s" % [bot.name, random_class])

func _on_game_started():
	"""Called when game starts"""
	match_started = true
	spawn_timer = 30.0
	print("[BOTSPAWNER] Game started, bots will spawn in 30 seconds")

func remove_bot(bot: CharacterBody3D):
	"""Remove a bot from the arena"""
	if bot in current_bots:
		current_bots.erase(bot)
		bot.queue_free()

