# GameManager.gd
# Main game manager script
# Attached to: GameManager (Node3D node in the game scene)

extends Node

# ============ GAME STATE ============
var current_match_time: float = 0.0
var match_duration: float = 600.0  # 10 minutes in seconds
var is_match_active: bool = true

# ============ PLAYER TRACKING ============
var players: Array[Node] = []
var player_count: int = 0
var max_players: int = 8

# ============ REFERENCES ============
@onready var player: CharacterBody3D = get_tree().root.get_node("Game/Player")

func _ready():
	print("Game Manager initialized")
	# Will be expanded in later phases

func _physics_process(delta: float):
	if is_match_active:
		current_match_time += delta

		# Check if match is over
		if current_match_time >= match_duration:
			_end_match()

func _end_match():
	is_match_active = false
	print("Match ended!")
	# Will be expanded in later phases

func get_match_time() -> float:
	return current_match_time

func get_match_remaining_time() -> float:
	return max(0, match_duration - current_match_time)

