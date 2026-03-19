# ScoreboardUI.gd
# Displays match scoreboard with kills and deaths
# Attach to: CanvasLayer in game scene

extends CanvasLayer

# ============ SCOREBOARD DATA ============
var player_scores: Dictionary = {}  # player_name -> {kills, deaths}
var scoreboard_visible: bool = false

# ============ UI ELEMENTS ============
var scoreboard_panel: PanelContainer
var score_list: VBoxContainer

# ============ REFERENCES ============
@onready var game_node = get_tree().root.get_node("Game")

func _ready():
	# Wait for game to load
	await get_tree().process_frame

	_create_scoreboard()
	_update_scores()

func _create_scoreboard():
	"""Create the scoreboard UI"""
	# Main panel
	scoreboard_panel = PanelContainer.new()
	scoreboard_panel.anchor_left = 0.5
	scoreboard_panel.anchor_top = 0.1
	scoreboard_panel.anchor_right = 0.5
	scoreboard_panel.anchor_bottom = 0.5
	scoreboard_panel.offset_left = -150
	scoreboard_panel.offset_right = 150
	scoreboard_panel.custom_minimum_size = Vector2(300, 400)
	scoreboard_panel.visible = false
	add_child(scoreboard_panel)

	# Title
	var vbox = VBoxContainer.new()
	scoreboard_panel.add_child(vbox)

	var title = Label.new()
	title.text = "SCOREBOARD (TAB)"
	title.add_theme_font_size_override("font_size", 18)
	title.alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	# Score list
	score_list = VBoxContainer.new()
	score_list.add_theme_constant_override("separation", 5)
	vbox.add_child(score_list)

func _input(event: InputEvent):
	"""Toggle scoreboard with TAB key"""
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		scoreboard_visible = not scoreboard_visible
		scoreboard_panel.visible = scoreboard_visible
		_update_scores()

func _update_scores():
	"""Update scoreboard with current player stats"""
	# Clear old list
	for child in score_list.get_children():
		child.queue_free()

	# Get player
	var player = game_node.get_node_or_null("Player")
	if player and player.has_node("HealthSystem"):
		var health_system = player.get_node("HealthSystem")
		var player_score = Label.new()
		player_score.text = "You: %d Kills / %d Deaths" % [health_system.kills, health_system.deaths]
		player_score.add_theme_font_size_override("font_size", 14)
		player_score.add_theme_color_override("font_color", Color.CYAN)
		score_list.add_child(player_score)

	# Get all bots
	var bots = game_node.find_children("Bot_*", "CharacterBody3D")
	var bot_scores = []

	for bot in bots:
		if bot.has_node("HealthSystem"):
			var health_system = bot.get_node("HealthSystem")
			bot_scores.append({
				"name": bot.name,
				"kills": health_system.kills,
				"deaths": health_system.deaths
			})

	# Sort by kills (descending)
	bot_scores.sort_custom(func(a, b): return a["kills"] > b["kills"])

	# Display bots
	for score in bot_scores:
		var bot_score = Label.new()
		bot_score.text = "%s: %d Kills / %d Deaths" % [score["name"], score["kills"], score["deaths"]]
		bot_score.add_theme_font_size_override("font_size", 12)
		score_list.add_child(bot_score)

func _physics_process(delta: float):
	"""Update scoreboard every frame while visible"""
	if scoreboard_visible:
		_update_scores()

