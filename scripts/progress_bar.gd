extends ProgressBar

var player: CharacterBody2D
var max_player_health: int = 100

func _ready():
	# Set up the progress bar properties
	max_value = max_player_health
	value = max_player_health
	step = 1
	
	# Position the progress bar at top center
	position_progress_bar()
	
	# Find the player
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Warning: Player not found for health bar!")
	
	# Style the progress bar
	setup_style()

func position_progress_bar():
	# Set size
	size = Vector2(200, 30)
	
	# Position at top center of screen
	var screen_size = get_viewport().size
	position = Vector2(screen_size.x / 2 - size.x / 2, 20)

func setup_style():
	# Set the progress bar to show percentage as text
	show_percentage = true
	
	# You can customize colors here if needed
	modulate = Color.GREEN

func _process(delta):
	if player:
		update_health_display()

func update_health_display():
	var current_health = player.player_health
	
	# Clamp health to valid range
	current_health = clamp(current_health, 0, max_player_health)
	
	# Update progress bar value
	value = current_health
	
	# Change color based on health percentage
	var health_percentage = float(current_health) / float(max_player_health)
	
	if health_percentage > 0.6:
		modulate = Color.GREEN
	elif health_percentage > 0.3:
		modulate = Color.YELLOW
	else:
		modulate = Color.RED
	
	# Update the displayed text to show actual numbers instead of percentage
	if has_method("set_custom_text"):
		set_custom_text(str(current_health) + "/" + str(max_player_health))

# Optional: Add this function if you want custom text display

func set_custom_text(text: String):
	pass
	# This would require creating a custom theme or using a Label overlay
	# For now, the built-in percentage display will work
