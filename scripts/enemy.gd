class_name Enemy
extends CharacterBody2D

# Enemy stats
@export var health = 100
@export var speed = 150.0
@export var attack_damage = 20
@export var attack_range = 50.0
@export var detection_range = 200.0

# References
@onready var animated_sprit = $AnimatedSprite2D
var player: CharacterBody2D
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

# Enemy states
enum EnemyState { IDLE, WALKING, ATTACKING, HIT, DEAD }
var current_state = EnemyState.IDLE
var is_dead = false
var is_attacking = false

# Attack variables
var attack_cooldown = 2.0
var attack_timer = 0.0

# Hit variables
var hit_duration = 0.5
var hit_timer = 0.0

# Reference to main game scene for spawning
var main_game_scene: Node = null

func _ready():
	# Connect animation finished signal
	animated_sprit.animation_finished.connect(_on_animation_finished)
	
	# Add enemy to group for player to detect
	add_to_group("enemies")
	
	# Find the player in the scene
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Warning: No player found! Make sure to add the player to 'player' group")
	
	# Find main game scene
	main_game_scene = get_tree().get_first_node_in_group("main_game")
	
	# Start with idle animation
	animated_sprit.play("idle")

func _physics_process(delta):
	# Don't apply gravity or movement when dead
	if is_dead:
		velocity = Vector2.ZERO
		return
	
	# Apply gravity only when alive
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Update timers
	if attack_timer > 0:
		attack_timer -= delta
	if hit_timer > 0:
		hit_timer -= delta
		if hit_timer <= 0 and current_state == EnemyState.HIT:
			current_state = EnemyState.IDLE
	
	# State machine - only change states if not in middle of attack
	if not is_attacking:
		match current_state:
			EnemyState.IDLE:
				handle_idle()
			EnemyState.WALKING:
				handle_walking(delta)
			EnemyState.ATTACKING:
				handle_attacking()
			EnemyState.HIT:
				handle_hit()
			EnemyState.DEAD:
				handle_death()
	
	# Apply movement only when alive
	if not is_dead:
		move_and_slide()

func handle_idle():
	animated_sprit.play("idle")
	velocity.x = 0
	
	# Check if player is in detection range
	if player and get_distance_to_player() <= detection_range:
		current_state = EnemyState.WALKING

func handle_walking(delta):
	if not player:
		current_state = EnemyState.IDLE
		return
	
	var distance_to_player = get_distance_to_player()
	
	# If player is too far, go back to idle
	if distance_to_player > detection_range:
		current_state = EnemyState.IDLE
		return
	
	# If close enough to attack
	if distance_to_player <= attack_range and attack_timer <= 0:
		current_state = EnemyState.ATTACKING
		return
	
	# Move towards player
	var direction = (player.global_position.x - global_position.x)
	if abs(direction) > 5:
		velocity.x = sign(direction) * speed
		
		# Flip sprite based on direction
		if direction > 0:
			animated_sprit.flip_h = false
		else:
			animated_sprit.flip_h = true
		
		animated_sprit.play("walk")
	else:
		velocity.x = 0
		animated_sprit.play("idle")

func handle_attacking():
	velocity.x = 0
	if not is_attacking:
		animated_sprit.play("attack")
		is_attacking = true

func handle_hit():
	velocity.x = 0
	animated_sprit.play("hit")

func handle_death():
	velocity.x = 0
	velocity.y = 0
	animated_sprit.play("death")

func _on_animation_finished():
	match animated_sprit.animation:
		"attack":
			# Deal damage to player if in range
			if player and get_distance_to_player() <= attack_range:
				damage_player()
			
			# Set attack cooldown and return to walking/idle
			attack_timer = attack_cooldown
			is_attacking = false
			current_state = EnemyState.WALKING
		
		"hit":
			# Return to previous state after hit animation
			if health > 0:
				current_state = EnemyState.WALKING
			else:
				die()
		
		"death":
			# Notify main game scene that enemy died, then remove this enemy
			if main_game_scene and main_game_scene.has_method("on_enemy_died"):
				main_game_scene.on_enemy_died()
			queue_free()

func get_distance_to_player() -> float:
	if player:
		return global_position.distance_to(player.global_position)
	return 999999.0

func take_damage(damage_amount: int):
	if is_dead or health <= 0:
		return
	
	health -= damage_amount
	print("Enemy took ", damage_amount, " damage. Health: ", health)
	
	if health <= 0:
		health = 0
		die()
	else:
		current_state = EnemyState.HIT
		hit_timer = hit_duration
		is_attacking = false

func die():
	if is_dead:
		return
		
	print("Enemy is dying!")
	
	# Remove from enemies group IMMEDIATELY
	remove_from_group("enemies")
	
	is_dead = true
	health = 0
	is_attacking = false
	current_state = EnemyState.DEAD
	velocity = Vector2.ZERO
	
	# Disable collision
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	
	# Play death animation
	animated_sprit.play("death")

func damage_player():
	if player and player.has_method("take_damage"):
		player.take_damage(attack_damage)
		print("Enemy attacked player for ", attack_damage, " damage!")
