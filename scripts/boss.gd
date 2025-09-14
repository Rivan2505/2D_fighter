class_name Boss
extends CharacterBody2D

# Boss stats
@export var max_health = 100
@export var health = 100
@export var speed = 100.0
@export var attack_damage = 30
@export var attack_range = 80.0
@export var detection_range = 400.0
@export var flying_height = 150.0  # Height above ground when flying

# References
@onready var animated_sprit = $AnimatedSprite2D
var player: CharacterBody2D
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

# Boss states
enum BossState { IDLE, FLYING, ATTACKING, HURT, DEAD }
var current_state = BossState.IDLE
var is_dead = false
var is_attacking = false
var is_flying = false

# Attack patterns
var attack_cooldown = 3.0
var attack_timer = 0.0
var attacks_performed = 0
var max_attacks_before_fly = 3

# Flying pattern
var fly_duration = 5.0
var fly_timer = 0.0
var original_y_position = 0.0
var target_fly_position = Vector2.ZERO

# Hurt variables
var hurt_duration = 1.0
var hurt_timer = 0.0

func _ready():
	# Connect animation finished signal
	animated_sprit.animation_finished.connect(_on_animation_finished)
	
	# Add boss to group
	add_to_group("boss")
	
	# Find the player
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Warning: No player found!")
	
	# Store original position
	original_y_position = global_position.y
	
	# Start with idle
	animated_sprit.play("idle")

func _physics_process(delta):
	if is_dead:
		velocity = Vector2.ZERO
		return
	
	# Apply gravity only when not flying
	if not is_flying and not is_on_floor():
		velocity.y += gravity * delta
	
	# Update timers
	if attack_timer > 0:
		attack_timer -= delta
	if fly_timer > 0:
		fly_timer -= delta
	if hurt_timer > 0:
		hurt_timer -= delta
		if hurt_timer <= 0 and current_state == BossState.HURT:
			current_state = BossState.IDLE
	
	# State machine
	if not is_attacking and hurt_timer <= 0:
		match current_state:
			BossState.IDLE:
				handle_idle()
			BossState.FLYING:
				handle_flying(delta)
			BossState.ATTACKING:
				handle_attacking()
			BossState.HURT:
				handle_hurt()
			BossState.DEAD:
				handle_death()
	
	# Apply movement
	move_and_slide()

func handle_idle():
	animated_sprit.play("idle")
	velocity.x = 0
	is_flying = false
	
	if not player:
		return
	
	var distance_to_player = get_distance_to_player()
	
	# Check if should start flying after several attacks
	if attacks_performed >= max_attacks_before_fly:
		start_flying()
		return
	
	# Check if player is in detection range
	if distance_to_player <= detection_range:
		# If close enough to attack
		if distance_to_player <= attack_range and attack_timer <= 0:
			current_state = BossState.ATTACKING
		else:
			# Move towards player
			move_towards_player()

func handle_flying(delta):
	is_flying = true
	animated_sprit.play("flying")
	
	# Fly around in a pattern
	if fly_timer <= 0:
		# Flying time is up, land
		land()
		return
	
	# Move in circular pattern above player
	var center = player.global_position if player else global_position
	var angle = (fly_duration - fly_timer) * 2.0  # Speed of circular movement
	var radius = 200.0
	
	target_fly_position = center + Vector2(cos(angle) * radius, -flying_height)
	
	# Move towards target position
	var direction_to_target = (target_fly_position - global_position)
	if direction_to_target.length() > 10:
		velocity = direction_to_target.normalized() * speed * 1.5
		
		# Flip sprite based on movement direction
		if velocity.x > 0:
			animated_sprit.flip_h = false
		elif velocity.x < 0:
			animated_sprit.flip_h = true
	else:
		velocity = Vector2.ZERO

func handle_attacking():
	velocity.x = 0
	if not is_attacking:
		animated_sprit.play("attack")
		is_attacking = true

func handle_hurt():
	velocity.x = 0
	animated_sprit.play("hurt")

func handle_death():
	#velocity.x = 0
	#velocity.y = 0
	#animated_sprit.play("death")
	velocity.x = 0
	velocity.y = 0
	print("Playing death animation...")
	
	# Check if death animation exists
	if animated_sprit.sprite_frames and animated_sprit.sprite_frames.has_animation("death"):
		animated_sprit.play("death")
		print("Death animation started")
	else:
		print("ERROR: 'death' animation not found!")
		if animated_sprit.sprite_frames:
			print("Available animations:")
			for anim_name in animated_sprit.sprite_frames.get_animation_names():
				print("- ", anim_name)

func _on_animation_finished():
	match animated_sprit.animation:
		"attack":
			# Deal damage to player if in range
			if player and get_distance_to_player() <= attack_range:
				damage_player()
			
			# Set attack cooldown
			attack_timer = attack_cooldown
			attacks_performed += 1
			is_attacking = false
			current_state = BossState.IDLE
		
		"hurt":
			if health > 0:
				current_state = BossState.IDLE
			else:
				die()
		
		"death":
			# Notify boss level that boss is dead
			var boss_level = get_tree().get_first_node_in_group("boss_level")
			if boss_level and boss_level.has_method("on_boss_defeated"):
				boss_level.on_boss_defeated()
			queue_free()

func move_towards_player():
	if not player:
		return
	
	var direction = (player.global_position.x - global_position.x)
	if abs(direction) > 20:  # Dead zone
		velocity.x = sign(direction) * speed * 0.7  # Slower than regular enemies
		
		# Flip sprite
		if direction > 0:
			animated_sprit.flip_h = false
		else:
			animated_sprit.flip_h = true
	else:
		velocity.x = 0

func start_flying():
	current_state = BossState.FLYING
	fly_timer = fly_duration
	attacks_performed = 0  # Reset attack counter

func land():
	is_flying = false
	current_state = BossState.IDLE
	
	# Move back towards ground level
	if player:
		global_position.y = player.global_position.y

func get_distance_to_player() -> float:
	if player:
		return global_position.distance_to(player.global_position)
	return 999999.0

func take_damage(damage_amount: int):
	if is_dead or health <= 0:
		return
	
	health -= damage_amount
	print("Boss took ", damage_amount, " damage. Health: ", health, "/", max_health)
	
	if health <= 0:
		health = 0
		die()
	else:
		current_state = BossState.HURT
		hurt_timer = hurt_duration
		is_attacking = false

func die():
	if is_dead:
		return
		
	print("Boss is dying!")
	is_dead = true
	health = 0
	is_attacking = false
	is_flying = false
	current_state = BossState.DEAD
	velocity = Vector2.ZERO
	
	remove_from_group("boss")
	# Disable collision
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	attack_timer = 999
	fly_timer = 0
	hurt_timer = 0

func damage_player():
	if player and player.has_method("take_damage"):
		player.take_damage(attack_damage)
		print("Boss attacked player for ", attack_damage, " damage!")
