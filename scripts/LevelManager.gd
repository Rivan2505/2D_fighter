extends Node

var levels = [
	"res://scenes/game_2.tscn",    # Level 1
	"res://scenes/level_2.tscn"     # Level 2 (boss level)
]

var current_level_index = 0

func load_next_level():
	current_level_index += 1
	
	if current_level_index < levels.size():
		print("Loading level ", current_level_index + 1)
		get_tree().change_scene_to_file(levels[current_level_index])
	else:
		print("All levels completed!")
		# Return to main menu or show game complete screen
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func restart_current_level():
	get_tree().change_scene_to_file(levels[current_level_index])
