# CharacterClass.gd
# Defines character classes with different stats
# Used by PlayerController and HealthSystem

class_name CharacterClass
extends Resource

# ============ CLASS DATA ============
var class_name: String
var class_description: String
var class_color: Color

# ============ MOVEMENT STATS ============
var movement_speed: float
var sprint_speed: float
var jump_height: float

# ============ HEALTH STATS ============
var max_health: float
var health_regen_enabled: bool
var health_regen_rate: float

# ============ WEAPON STATS ============
var reload_speed_multiplier: float  # 0.5 = 2x faster, 1.5 = slower

# ============ PREDEFINED CLASSES ============
static var CLASSES = {
	"scout": CharacterClass.new(
		"Scout",
		"Fast and light. Great for rushing and escaping.",
		Color(0.3, 0.7, 1.0),  # Blue
		7.0,    # movement_speed
		10.0,   # sprint_speed
		14.0,   # jump_height
		75.0,   # max_health
		false,  # health_regen
		0.0,    # regen_rate
		1.2     # reload_multiplier (slower reload)
	),
	"tank": CharacterClass.new(
		"Tank",
		"Slow but durable. High health and slow regen.",
		Color(1.0, 0.5, 0.0),  # Orange
		3.5,    # movement_speed (slow)
		6.0,    # sprint_speed
		10.0,   # jump_height (short)
		150.0,  # max_health (high)
		true,   # health_regen enabled
		3.0,    # regen_rate
		0.8     # reload_multiplier (faster reload)
	),
	"acrobat": CharacterClass.new(
		"Acrobat",
		"Mobile and agile. High jump and decent speed.",
		Color(1.0, 0.2, 0.8),  # Pink
		5.5,    # movement_speed
		8.0,    # sprint_speed
		16.0,   # jump_height (highest)
		85.0,   # max_health
		false,  # health_regen
		0.0,    # regen_rate
		1.0     # reload_multiplier (normal)
	),
	"regenerator": CharacterClass.new(
		"Regenerator",
		"Heals over time. Slow but recovers health quickly.",
		Color(0.2, 1.0, 0.2),  # Green
		4.0,    # movement_speed
		6.5,    # sprint_speed
		11.0,   # jump_height
		90.0,   # max_health
		true,   # health_regen enabled
		5.0,    # regen_rate (highest)
		1.1     # reload_multiplier
	),
	"commando": CharacterClass.new(
		"Commando",
		"Balanced and deadly. Jack of all trades.",
		Color(0.8, 0.8, 0.2),  # Yellow
		5.0,    # movement_speed (standard)
		8.0,    # sprint_speed
		12.0,   # jump_height
		100.0,  # max_health (standard)
		false,  # health_regen
		0.0,    # regen_rate
		1.0     # reload_multiplier (normal)
	),
}

# ============ CONSTRUCTOR ============
func _init(p_name = "", p_desc = "", p_color = Color.WHITE,
		p_move_speed = 5.0, p_sprint = 8.0, p_jump = 12.0,
		p_max_health = 100.0, p_regen = false, p_regen_rate = 0.0, p_reload = 1.0):
	class_name = p_name
	class_description = p_desc
	class_color = p_color
	movement_speed = p_move_speed
	sprint_speed = p_sprint
	jump_height = p_jump
	max_health = p_max_health
	health_regen_enabled = p_regen
	health_regen_rate = p_regen_rate
	reload_speed_multiplier = p_reload

# ============ STATIC FUNCTIONS ============
static func get_class(class_key: String) -> CharacterClass:
	"""Get a class by key"""
	if CLASSES.has(class_key):
		return CLASSES[class_key]
	return CLASSES["commando"]  # Default fallback

static func get_all_classes() -> Dictionary:
	"""Get all available classes"""
	return CLASSES

static func get_class_names() -> Array[String]:
	"""Get list of all class names"""
	var names: Array[String] = []
	for key in CLASSES.keys():
		names.append(key)
	return names

