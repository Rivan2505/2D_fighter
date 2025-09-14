extends Control


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game_2.tscn")


func _on_options_pressed() -> void:
	print("option is in Development...")


func _on_exit_pressed() -> void:
	get_tree().quit()
