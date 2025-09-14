extends Node2D
@export var enemy_scene: PackedScene
@export var max_enemies: int = 3
@export var initial_enemy_count: int = 2
@export var spawn_delay: float = 2.0

var current_enemy_count: int = 0
var enemies_killed: int = 0  # Add this new variable

func _ready():
	print("Main game scene starting...")
	add_to_group("main_game")
	
	await get_tree().process_frame
	
	var player = get_tree().get_first_node_in_group("player")
	if player and enemy_scene:
		print("Found player and enemy scene, spawning initial enemies...")
		spawn_initial_enemies(player.global_position)
	else:
		print("ERROR: Missing player or enemy scene!")
		print("Player found: ", player != null)
		print("Enemy scene assigned: ", enemy_scene != null)

func spawn_initial_enemies(player_pos: Vector2):
	print("Spawning ", initial_enemy_count, " initial enemies at player position: ", player_pos)
	for i in range(initial_enemy_count):
		spawn_enemy(player_pos)
		await get_tree().process_frame

func spawn_enemy(player_pos: Vector2, spawn_distance: float = 300.0):
	if not enemy_scene:
		print("ERROR: No enemy scene assigned!")
		return
	if current_enemy_count >= max_enemies:
		print("Max enemies reached, not spawning")
		return
		
	var enemy = enemy_scene.instantiate()
	
	# Random spawn from left or right
	var spawn_side = randi() % 2
	var spawn_x: float
	
	if spawn_side == 0:
		spawn_x = player_pos.x - spawn_distance
		print("Spawning enemy on LEFT at x:", spawn_x)
	else:
		spawn_x = player_pos.x + spawn_distance
		print("Spawning enemy on RIGHT at x:", spawn_x)
	
	enemy.global_position = Vector2(spawn_x, player_pos.y)
	add_child(enemy)
	current_enemy_count += 1
	print("Enemy spawned! Total enemies: ", current_enemy_count)

#func on_enemy_died():
	#print("on_enemy_died() called")
	#current_enemy_count -= 1
	#enemies_killed += 1
	#print("Enemy died! Total killed: ", enemies_killed)
	#print("Enemy died! Remaining enemies: ", current_enemy_count)
	#
	#if current_enemy_count < max_enemies:
		#print("Waiting ", spawn_delay, " seconds before spawning new enemy...")
		#await get_tree().create_timer(spawn_delay).timeout
		#var player = get_tree().get_first_node_in_group("player")
		#if player:
			#print("Spawning replacement enemy...")
			#spawn_enemy(player.global_position)
		#else:
			#print("ERROR: Player not found for respawn!")
	#
	#if enemies_killed >= 10:
		#print("10 enemies Killed! Level Completed")


func on_enemy_died():
	print("on_enemy_died() called")
	current_enemy_count -= 1
	enemies_killed += 1
	print("Enemy died! Total killed: ", enemies_killed)
	print("Enemy died! Remaining enemies: ", current_enemy_count)
	
	if enemies_killed >= 10:
		print("10 enemies Killed! Level Completed")
		show_level_complete()
		return
		
	if current_enemy_count < max_enemies:
		print("Waiting ", spawn_delay, " seconds before spawning new enemy...")
		await get_tree().create_timer(spawn_delay).timeout
		var player = get_tree().get_first_node_in_group("player")
		if player:
			print("Spawning replacement enemy...")
			spawn_enemy(player.global_position)
		else:
			print("ERROR: Player not found for respawn!")
	

func show_level_complete():
	var popup = AcceptDialog.new()
	popup.dialog_text = "Congratulations! You have completed this level"
	popup.title = "Level Complete"
	popup.get_ok_button().text = "Next Level"
	popup.add_button("Exit Game", false, "exit")
	add_child(popup)
	popup.popup_centered()
	
	get_tree().paused = true
	popup.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	
	popup.confirmed.connect(_on_next_level_pressed)
	popup.custom_action.connect(_on_next_level_pressed)

func _on_next_level_pressed(action = ""):
	print("Next level button pressed!")
	get_tree().paused = false
	LevelManager.load_next_level()

func _on_popup_button_pressed(action: String):
	if action == "exit":
		print("Return to main menu!")
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
