# GameUI.gd
# Manages all in-game UI elements (health bar, stamina bar, ammo, weapon name, etc.)
# Attach to: CanvasLayer in the game scene

extends CanvasLayer

# ============ UI ELEMENTS ============
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var health_label: Label
var stamina_label: Label
var weapon_label: Label
var ammo_label: Label
var crosshair: Label
var debug_label: Label

# ============ REFERENCES ============
@onready var game_node = get_tree().root.get_node("Game")
var player: CharacterBody3D
var player_health: Node
var player_weapon: Node
var player_controller: CharacterBody3D

func _ready():
	# Wait for player to be created
	await get_tree().process_frame

	# Get player reference
	player = game_node.get_node("Player")
	player_health = player.get_node("HealthSystem")
	player_weapon = player.get_node("WeaponSystem")
	player_controller = player

	# Create UI elements
	_create_ui()

	# Connect signals
	if player_health:
		player_health.health_changed.connect(_on_health_changed)
		player_health.player_died.connect(_on_player_died)
		player_health.player_respawned.connect(_on_player_respawned)

	if player_weapon:
		player_weapon.weapon_equipped.connect(_on_weapon_equipped)
		player_weapon.ammo_changed.connect(_on_ammo_changed)

func _create_ui():
	"""Create all UI elements"""
	# Health Bar Container
	var health_container = VBoxContainer.new()
	health_container.anchor_left = 0.01
	health_container.anchor_top = 0.01
	health_container.anchor_right = 0.01
	health_container.anchor_bottom = 0.01
	health_container.offset_right = 200
	health_container.offset_bottom = 100
	add_child(health_container)

	# Health Label
	health_label = Label.new()
	health_label.text = "Health: 100 / 100"
	health_label.add_theme_font_size_override("font_size", 16)
	health_container.add_child(health_label)

	# Health Bar
	health_bar = ProgressBar.new()
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.custom_minimum_size = Vector2(200, 20)
	health_container.add_child(health_bar)

	# Stamina Label
	stamina_label = Label.new()
	stamina_label.text = "Stamina: 5.0 / 5.0"
	stamina_label.add_theme_font_size_override("font_size", 14)
	health_container.add_child(stamina_label)

	# Stamina Bar
	stamina_bar = ProgressBar.new()
	stamina_bar.max_value = 5.0
	stamina_bar.value = 5.0
	stamina_bar.custom_minimum_size = Vector2(200, 15)
	stamina_bar.modulate = Color.YELLOW
	health_container.add_child(stamina_bar)

	# Weapon Info Container
	var weapon_container = VBoxContainer.new()
	weapon_container.anchor_left = 0.01
	weapon_container.anchor_top = 0.2
	weapon_container.anchor_right = 0.01
	weapon_container.anchor_bottom = 0.2
	weapon_container.offset_right = 250
	weapon_container.offset_bottom = 100
	add_child(weapon_container)

	# Weapon Label
	weapon_label = Label.new()
	weapon_label.text = "Weapon: None"
	weapon_label.add_theme_font_size_override("font_size", 16)
	weapon_container.add_child(weapon_label)

	# Ammo Label
	ammo_label = Label.new()
	ammo_label.text = "Ammo: --"
	ammo_label.add_theme_font_size_override("font_size", 14)
	weapon_container.add_child(ammo_label)

	# Crosshair (centered)
	crosshair = Label.new()
	crosshair.text = "+"
	crosshair.anchor_left = 0.5
	crosshair.anchor_top = 0.5
	crosshair.anchor_right = 0.5
	crosshair.anchor_bottom = 0.5
	crosshair.offset_left = -10
	crosshair.offset_top = -10
	crosshair.offset_right = 10
	crosshair.offset_bottom = 10
	crosshair.add_theme_font_size_override("font_size", 24)
	add_child(crosshair)

	# Debug Label
	debug_label = Label.new()
	debug_label.text = "Press C to toggle debug info"
	debug_label.anchor_left = 0.01
	debug_label.anchor_top = 0.95
	debug_label.anchor_right = 0.3
	debug_label.anchor_bottom = 0.95
	debug_label.offset_bottom = 20
	debug_label.add_theme_font_size_override("font_size", 12)
	add_child(debug_label)

func _physics_process(delta: float):
	"""Update UI every frame"""
	if player_health:
		stamina_bar.max_value = player_controller.max_stamina
		stamina_bar.value = player_controller.current_stamina
		stamina_label.text = "Stamina: %.1f / %.1f" % [player_controller.current_stamina, player_controller.max_stamina]

func _on_health_changed(new_health: float, max_health: float):
	"""Called when player health changes"""
	health_bar.max_value = max_health
	health_bar.value = new_health
	health_label.text = "Health: %.0f / %.0f" % [new_health, max_health]

func _on_player_died(killer_name: String):
	"""Called when player dies"""
	health_label.text = "DEAD - Respawning..."
	health_label.add_theme_color_override("font_color", Color.RED)

func _on_player_respawned():
	"""Called when player respawns"""
	health_label.add_theme_color_override("font_color", Color.WHITE)

func _on_weapon_equipped(weapon):
	"""Called when weapon is equipped"""
	weapon_label.text = "Weapon: %s" % weapon.name
	_update_ammo_display()

func _on_ammo_changed(current: int, max_ammo: int):
	"""Called when ammo changes"""
	_update_ammo_display()

func _update_ammo_display():
	"""Update ammo label based on current weapon"""
	if player_weapon.current_weapon == null:
		ammo_label.text = "Ammo: --"
		return

	var weapon = player_weapon.current_weapon
	if weapon.weapon_type == "melee":
		ammo_label.text = "Melee (No Ammo)"
	else:
		ammo_label.text = "Ammo: %d / %d" % [weapon.current_ammo, weapon.ammo_capacity]

func _input(event: InputEvent):
	"""Handle input for UI"""
	if event is InputEventKey and event.pressed and event.keycode == KEY_C:
		debug_label.visible = not debug_label.visible

