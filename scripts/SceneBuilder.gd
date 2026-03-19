# SceneBuilder.gd
# Builds the basic game scene for testing Phase 1
# This script creates nodes programmatically

extends Node

func _ready():
	# Create the main game scene structure
	_build_game_scene()

func _build_game_scene():
	# Get the root node
	var root = get_tree().root
	var game_node = Node3D.new()
	game_node.name = "Game"
	root.add_child(game_node)

	# Create GameManager
	var game_manager = Node.new()
	game_manager.name = "GameManager"
	game_manager.set_script(load("res://scripts/GameManager.gd"))
	game_node.add_child(game_manager)

	# Create Player
	var player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(load("res://scripts/PlayerController.gd"))
	game_node.add_child(player)

	# Create Head node (for mouse look rotation)
	var head = Node3D.new()
	head.name = "Head"
	player.add_child(head)

	# Create Camera3D
	var camera = Camera3D.new()
	camera.name = "Camera3D"
	head.add_child(camera)

	# Create CollisionShape3D for player
	var collision_shape = CollisionShape3D.new()
	collision_shape.name = "CollisionShape3D"
	var capsule_shape = CapsuleShape3D.new()
	capsule_shape.radius = 0.4
	capsule_shape.height = 2.0
	collision_shape.shape = capsule_shape
	player.add_child(collision_shape)

	# Create HealthSystem for player
	var health_system = Node.new()
	health_system.name = "HealthSystem"
	health_system.set_script(load("res://scripts/HealthSystem.gd"))
	player.add_child(health_system)

	# Apply character class stats
	var selected_class = CharacterClass.get_class(GameState.selected_class)
	player.movement_speed = selected_class.movement_speed
	player.sprint_speed = selected_class.sprint_speed
	player.jump_force = selected_class.jump_height
	health_system.max_health = selected_class.max_health
	health_system.current_health = selected_class.max_health
	health_system.health_regen_enabled = selected_class.health_regen_enabled
	health_system.health_regen_rate = selected_class.health_regen_rate

	print("[CLASS] Applied class stats: %s" % GameState.selected_class)

	# Create WeaponSystem for player
	var weapon_system = Node.new()
	weapon_system.name = "WeaponSystem"
	weapon_system.set_script(load("res://scripts/WeaponSystem.gd"))
	player.add_child(weapon_system)

	# Create CombatSystem for player
	var combat_system = Node3D.new()
	combat_system.name = "CombatSystem"
	combat_system.set_script(load("res://scripts/CombatSystem.gd"))
	player.add_child(combat_system)

	# Create UI Layer
	var ui_layer = CanvasLayer.new()
	ui_layer.name = "UI"
	ui_layer.set_script(load("res://scripts/GameUI.gd"))
	game_node.add_child(ui_layer)

	# Create Scoreboard Layer
	var scoreboard_layer = CanvasLayer.new()
	scoreboard_layer.name = "ScoreboardUI"
	scoreboard_layer.set_script(load("res://scripts/ScoreboardUI.gd"))
	game_node.add_child(scoreboard_layer)

	# Create BotSpawner
	var bot_spawner = Node.new()
	bot_spawner.name = "BotSpawner"
	bot_spawner.set_script(load("res://scripts/BotSpawner.gd"))
	game_node.add_child(bot_spawner)

	# Create a simple test environment
	_create_test_environment(game_node)

	print("✓ Game scene created successfully")

func _create_test_environment(game_node: Node3D):
	# Create floor (ground plane)
	var ground = CSGBox3D.new()
	ground.name = "Ground"
	ground.size = Vector3(100, 1, 100)
	ground.position.y = -1

	var ground_static = StaticBody3D.new()
	ground_static.name = "GroundBody"
	ground_static.add_child(ground)

	var ground_collision = CollisionShape3D.new()
	var ground_shape = BoxShape3D.new()
	ground_shape.size = Vector3(100, 1, 100)
	ground_collision.shape = ground_shape
	ground_static.add_child(ground_collision)

	game_node.add_child(ground_static)

	# Create some simple test obstacles
	_create_test_box(game_node, Vector3(5, 1, 0), Vector3(2, 2, 2), "TestBox1")
	_create_test_box(game_node, Vector3(-5, 1, 0), Vector3(2, 2, 2), "TestBox2")
	_create_test_box(game_node, Vector3(0, 1, 5), Vector3(2, 2, 2), "TestBox3")
	_create_test_box(game_node, Vector3(0, 1, -5), Vector3(2, 2, 2), "TestBox4")

	# Create weapon pickups
	_create_weapon_pickup(game_node, Vector3(10, 2, 0), "sword", "SwordPickup")
	_create_weapon_pickup(game_node, Vector3(-10, 2, 0), "bow", "BowPickup")
	_create_weapon_pickup(game_node, Vector3(0, 2, 10), "pistol", "PistolPickup")
	_create_weapon_pickup(game_node, Vector3(0, 2, -10), "axe", "AxePickup")

func _create_test_box(parent: Node3D, position: Vector3, size: Vector3, name: String):
	var box = CSGBox3D.new()
	box.size = size

	var body = StaticBody3D.new()
	body.name = name
	body.position = position
	body.add_child(box)

	var collision = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = size
	collision.shape = box_shape
	body.add_child(collision)

	parent.add_child(body)

func _create_weapon_pickup(parent: Node3D, position: Vector3, weapon_name: String, node_name: String):
	"""Create a weapon pickup in the world"""
	var pickup = Area3D.new()
	pickup.name = node_name
	pickup.position = position
	pickup.set_script(load("res://scripts/WeaponPickup.gd"))
	pickup.set_meta("weapon_name", weapon_name)

	# Create visual representation
	var visual = CSGBox3D.new()
	visual.size = Vector3(0.5, 0.5, 0.5)
	pickup.add_child(visual)

	# Create collision shape for pickup
	var collision = CollisionShape3D.new()
	var sphere_shape = SphereShape3D.new()
	sphere_shape.radius = 0.5
	collision.shape = sphere_shape
	pickup.add_child(collision)

	# Set export variable
	pickup.weapon_name = weapon_name

	parent.add_child(pickup)








