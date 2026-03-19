# ClassSelectionUI.gd
# Class selection screen - runs before the game
# Attach to: CanvasLayer in class selection scene

extends CanvasLayer

# ============ UI ELEMENTS ============
var class_buttons: Dictionary = {}
var description_label: Label
var stats_label: Label
var selected_class_key: String = "commando"

func _ready():
	_create_ui()
	GameState.connect("class_selected", _on_class_selected)

func _create_ui():
	"""Create the class selection UI"""
	# Background
	var bg = ColorRect.new()
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	bg.color = Color(0.1, 0.1, 0.1, 0.9)
	add_child(bg)

	# Title
	var title = Label.new()
	title.text = "SELECT CHARACTER CLASS"
	title.anchor_left = 0.5
	title.anchor_top = 0.05
	title.offset_left = -150
	title.offset_right = 150
	title.add_theme_font_size_override("font_size", 32)
	add_child(title)

	# Class buttons container
	var button_container = HBoxContainer.new()
	button_container.anchor_left = 0.1
	button_container.anchor_top = 0.2
	button_container.anchor_right = 0.9
	button_container.anchor_bottom = 0.2
	button_container.offset_bottom = 100
	button_container.add_theme_constant_override("separation", 10)
	add_child(button_container)

	# Create button for each class
	var classes = CharacterClass.get_all_classes()
	for class_key in classes.keys():
		var char_class = classes[class_key]
		var button = Button.new()
		button.text = char_class.class_name
		button.custom_minimum_size = Vector2(150, 60)
		button.modulate = char_class.class_color
		button.pressed.connect(func(): _select_class(class_key))
		button_container.add_child(button)
		class_buttons[class_key] = button

	# Description area
	var desc_container = VBoxContainer.new()
	desc_container.anchor_left = 0.1
	desc_container.anchor_top = 0.35
	desc_container.anchor_right = 0.9
	desc_container.anchor_bottom = 0.7
	desc_container.offset_right = 0
	desc_container.offset_bottom = 0
	add_child(desc_container)

	var desc_title = Label.new()
	desc_title.text = "Description:"
	desc_title.add_theme_font_size_override("font_size", 18)
	desc_container.add_child(desc_title)

	description_label = Label.new()
	description_label.text = "Select a class above"
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.add_theme_font_size_override("font_size", 14)
	desc_container.add_child(description_label)

	# Stats display
	stats_label = Label.new()
	stats_label.text = ""
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.add_theme_font_size_override("font_size", 12)
	desc_container.add_child(stats_label)

	# Play Button
	var play_button = Button.new()
	play_button.text = "PLAY WITH THIS CLASS"
	play_button.anchor_left = 0.35
	play_button.anchor_top = 0.78
	play_button.anchor_right = 0.65
	play_button.anchor_bottom = 0.78
	play_button.offset_right = 0
	play_button.offset_bottom = 50
	play_button.custom_minimum_size = Vector2(200, 50)
	play_button.pressed.connect(_on_play_pressed)
	add_child(play_button)

	# Default selection
	_select_class("commando")

func _select_class(class_key: String):
	"""Select a class"""
	selected_class_key = class_key
	GameState.select_class(class_key)

	# Highlight selected button
	for key in class_buttons.keys():
		if key == class_key:
			class_buttons[key].modulate.a = 1.0
		else:
			class_buttons[key].modulate.a = 0.5

	# Update description
	_update_description(class_key)

func _update_description(class_key: String):
	"""Update the description and stats display"""
	var char_class = CharacterClass.get_class(class_key)

	description_label.text = char_class.class_description

	# Create stats display
	var stats_text = "\n[STATS]\n"
	stats_text += "Movement Speed: %.1f\n" % char_class.movement_speed
	stats_text += "Sprint Speed: %.1f\n" % char_class.sprint_speed
	stats_text += "Jump Height: %.1f\n" % char_class.jump_height
	stats_text += "Max Health: %.0f\n" % char_class.max_health

	if char_class.health_regen_enabled:
		stats_text += "Health Regen: %.1f/sec\n" % char_class.health_regen_rate
	else:
		stats_text += "Health Regen: None\n"

	stats_text += "Reload Speed: %.1fx" % (1.0 / char_class.reload_speed_multiplier)

	stats_label.text = stats_text

func _on_play_pressed():
	"""Start the game with selected class"""
	GameState.start_match()
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")

func _on_class_selected(class_name: String):
	"""Called when class is selected via GameState"""
	pass

