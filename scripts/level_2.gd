extends Node2D

# Boss fight settings
@onready var boss = $Boss  # Adjust path to your boss node
var boss_defeated = false

func _ready():
	print("Boss level started!")
	add_to_group("boss_level")
	
	# Make sure player is set up
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Warning: No player found in boss level!")

func on_boss_defeated():
	print("Boss defeated!")
	boss_defeated = true
	
	# Wait a moment then show victory
	await get_tree().create_timer(2.0).timeout
	show_victory_popup()

#func show_victory_popup():
	#var popup = AcceptDialog.new()
	#popup.dialog_text = "Congratulations! You have defeated the boss!"
	#popup.title = "Victory!"
	#popup.add_button("Continue")
	#
	## Add to scene and show
	#add_child(popup)
	#popup.popup_centered()
	#
	## Pause the game
	#get_tree().paused = true
	#popup.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	#
	## Connect button signals
	#popup.confirmed.connect(_on_victory_confirmed)
	#popup.custom_action.connect(_on_victory_confirmed)
#
#func _on_victory_confirmed(action = ""):
	#print("Victory confirmed!")
	#
	## Resume the game
	#get_tree().paused = false
	#
	## Go to next level or back to menu
	#
	#
	

func show_victory_popup():
	var popup = AcceptDialog.new()
	popup.dialog_text = "Game Complete! You have defeated the final boss!"
	popup.title = "Victory!"
	
	# Change the OK button to "Restart Game"
	popup.get_ok_button().text = "Restart Game"
	
	# Add to scene and show
	add_child(popup)
	popup.popup_centered()
	
	# Pause the game
	get_tree().paused = true
	popup.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	
	# Connect button signal
	popup.confirmed.connect(_on_victory_confirmed)

func _on_victory_confirmed(action = ""):
	print("Restart game button pressed!")
	
	# Resume the game
	get_tree().paused = false
	
	# Reset to level 1 and restart
	LevelManager.current_level_index = 0
	get_tree().change_scene_to_file("res://scenes/game_2.tscn")
