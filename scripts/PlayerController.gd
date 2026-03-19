# PlayerController.gd
# Main script for player movement, sprint, and stamina system
# Attached to: Player (CharacterBody3D node)

extends CharacterBody3D

# ============ MOVEMENT STATS ============
var movement_speed: float = 5.0  # Base walking speed
var sprint_speed: float = 8.0    # Sprint speed
var jump_force: float = 12.0     # Jump velocity
var gravity: float = 32.0        # Gravity force

# ============ SPRINT & STAMINA ============
var max_stamina: float = 5.0         # Max sprint duration in seconds
var current_stamina: float = 5.0     # Current stamina
var stamina_drain_rate: float = 1.0  # How fast stamina drains per second while sprinting
var stamina_regen_rate: float = 2.0  # How fast stamina regenerates per second

# ============ INPUT ============
var input_direction: Vector3 = Vector3.ZERO
var is_sprinting: bool = false

# ============ REFERENCES ============
@onready var camera: Camera3D = $Camera3D
@onready var head: Node3D = $Head

func _ready():
	# Lock mouse to window and hide cursor
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	current_stamina = max_stamina

func _physics_process(delta: float):
	# Handle input
	_handle_input()

	# Update stamina
	_update_stamina(delta)

	# Apply gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Get movement direction
	input_direction = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	input_direction = input_direction.normalized()

	# Calculate speed based on sprint
	var current_speed = sprint_speed if is_sprinting else movement_speed

	# Apply movement
	var move_direction = (transform.basis * Vector3(input_direction.x, 0, input_direction.y)).normalized()
	velocity.x = move_direction.x * current_speed
	velocity.z = move_direction.z * current_speed

	# Handle jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_force

	# Move the player
	move_and_slide()

func _handle_input():
	# Sprint
	if Input.is_action_pressed("sprint"):
		if current_stamina > 0:
			is_sprinting = true
		else:
			is_sprinting = false
	else:
		is_sprinting = false

func _update_stamina(delta: float):
	if is_sprinting and current_stamina > 0:
		# Drain stamina while sprinting
		current_stamina -= stamina_drain_rate * delta
		if current_stamina < 0:
			current_stamina = 0
	else:
		# Regenerate stamina while not sprinting
		if current_stamina < max_stamina:
			current_stamina += stamina_regen_rate * delta
			if current_stamina > max_stamina:
				current_stamina = max_stamina

func _input(event: InputEvent):
	# Handle mouse look with the camera
	if event is InputEventMouseMotion:
		# Rotate head left/right (yaw)
		head.rotate_y(-event.relative.x * 0.003)
		# Rotate camera up/down (pitch)
		camera.rotate_x(-event.relative.y * 0.003)
		# Clamp camera to prevent over-rotation
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

# ============ PUBLIC FUNCTIONS ============
func get_current_stamina() -> float:
	return current_stamina

func get_max_stamina() -> float:
	return max_stamina

func get_stamina_percentage() -> float:
	return current_stamina / max_stamina

func is_moving() -> bool:
	return input_direction.length() > 0

