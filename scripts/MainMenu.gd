# MainMenu.gd
# Simple main menu for Phase 1 testing
# Attached to: MainMenuUI (CanvasLayer node)

extends CanvasLayer

func _ready():
	# Create a simple UI for testing
	var vbox = VBoxContainer.new()
	vbox.anchor_left = 0.5
	vbox.anchor_top = 0.5
	vbox.anchor_right = 0.5
	vbox.anchor_bottom = 0.5
	vbox.offset_left = -100
	vbox.offset_top = -60
	vbox.add_theme_constant_override("separation", 20)
	add_child(vbox)

	# Title
	var title = Label.new()
	title.text = "3D COMBAT GAME"
	title.add_theme_font_size_override("font_size", 32)
	vbox.add_child(title)

	# Play Button
	var play_button = Button.new()
	play_button.text = "Play (Phase 1 Test)"
	play_button.custom_minimum_size = Vector2(200, 40)
	play_button.pressed.connect(_on_play_pressed)
	vbox.add_child(play_button)

	# Instructions
	var instructions = Label.new()
	instructions.text = "WASD - Move\nMouse - Look Around\nSPACE - Jump\nSHIFT - Sprint (5s max)\nESC - Exit"
	instructions.add_theme_font_size_override("font_size", 14)
	vbox.add_child(instructions)

	# Quit Button
	var quit_button = Button.new()
	quit_button.text = "Quit"
	quit_button.custom_minimum_size = Vector2(200, 40)
	quit_button.pressed.connect(_on_quit_pressed)
	vbox.add_child(quit_button)

func _on_play_pressed():
	# Load the class selection scene
	get_tree().change_scene_to_file("res://scenes/main_menu/class_selection.tscn")

func _on_quit_pressed():
	get_tree().quit()

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().quit()


