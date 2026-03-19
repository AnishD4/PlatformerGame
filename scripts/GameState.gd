# GameState.gd
# Global game state - use via GameState.selected_class, etc.
# Add to autoload in Project Settings -> Autoload

extends Node

# ============ GAME STATE ============
var selected_class: String = "commando"  # Default class
var player_kills: int = 0
var player_deaths: int = 0
var match_active: bool = false
var current_match_time: float = 0.0

# ============ PLAYER REFERENCE ============
var current_player: CharacterBody3D = null

# ============ SIGNALS ============
signal class_selected(class_name: String)
signal game_started()
signal game_ended()

func _ready():
	print("[GAMESTATE] Global game state initialized")

func select_class(class_key: String):
	"""Select a character class"""
	selected_class = class_key
	print("[CLASS] Selected: %s" % class_key)
	emit_signal("class_selected", class_key)

func start_match():
	"""Start a new match"""
	match_active = true
	current_match_time = 0.0
	player_kills = 0
	player_deaths = 0
	print("[MATCH] Match started")
	emit_signal("game_started")

func end_match():
	"""End the current match"""
	match_active = false
	print("[MATCH] Match ended - Kills: %d, Deaths: %d" % [player_kills, player_deaths])
	emit_signal("game_ended")

func add_kill():
	"""Increment kill count"""
	player_kills += 1

func add_death():
	"""Increment death count"""
	player_deaths += 1

func reset():
	"""Reset all game state"""
	selected_class = "commando"
	player_kills = 0
	player_deaths = 0
	match_active = false
	current_match_time = 0.0

