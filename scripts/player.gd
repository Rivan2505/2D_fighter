#extends CharacterBody2D
#const SPEED = 400.0
#const JUMP_VELOCITY = -400.0
#var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
#@onready var animated_sprit = $AnimatedSprite2D
#var is_attacking = false
#
#func _ready():
	#animated_sprit.animation_finished.connect(_on_animation_finished)
#
#func _on_animation_finished():
	#if animated_sprit.animation == "attack1" or animated_sprit.animation == "attack2" or animated_sprit.animation == "attack3":
		#is_attacking = false
#
#func _physics_process(delta):
	## Add gravity
	#if not is_on_floor():
		#velocity.y += gravity * delta
	## Handle jump (disabled while attacking)
	#if Input.is_action_just_pressed("jump") and is_on_floor() and not is_attacking:
		#velocity.y = JUMP_VELOCITY
	## Get input
	#var direction = Input.get_axis("move_left", "move_right")
	#if direction > 0:
		#animated_sprit.flip_h = false
	#elif direction < 0:
		#animated_sprit.flip_h = true
	#
	## Handle attack inputs
	#if Input.is_action_just_pressed("attack") and not is_attacking:
		#is_attacking = true
		#animated_sprit.play("attack1")
	#elif Input.is_action_just_pressed("attack2") and not is_attacking:
		#is_attacking = true
		#animated_sprit.play("attack2")
	#elif Input.is_action_just_pressed("attack3") and not is_attacking:
		#is_attacking = true
		#animated_sprit.play("attack3")
	#
	## Only play other animations if not attacking
	#if not is_attacking:
		#if is_on_floor():
			#if direction == 0:
				#animated_sprit.play("idle")
			#else:
				#animated_sprit.play("run")
		#else:
			#animated_sprit.play("jump")
	#
	## Movement only if not attacking (optional, depends on your game style)
	#if direction:
		#velocity.x = direction * SPEED
	#else:
		#velocity.x = move_toward(velocity.x, 0, SPEED)
	#move_and_slide()
	
	
#extends CharacterBody2D
#const SPEED = 400.0
#const JUMP_VELOCITY = -400.0
#var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
#@onready var animated_sprit = $AnimatedSprite2D
#var is_attacking = false
#
## Add these new variables for player health and damage
#@export var player_health = 100
#@export var attack_damage = 25
#@export var attack_range = 60.0
#
#func _ready():
	#animated_sprit.animation_finished.connect(_on_animation_finished)
	## Add player to group so enemy can find it
	#add_to_group("player")
#
#func _on_animation_finished():
	#if animated_sprit.animation == "attack1" or animated_sprit.animation == "attack2" or animated_sprit.animation == "attack3":
		#is_attacking = false
		## Damage enemies when attack animation finishes
		#damage_enemies_in_range()
#
#func _physics_process(delta):
	## Add gravity
	#if not is_on_floor():
		#velocity.y += gravity * delta
	## Handle jump (disabled while attacking)
	#if Input.is_action_just_pressed("jump") and is_on_floor() and not is_attacking:
		#velocity.y = JUMP_VELOCITY
	## Get input
	#var direction = Input.get_axis("move_left", "move_right")
	#if direction > 0:
		#animated_sprit.flip_h = false
	#elif direction < 0:
		#animated_sprit.flip_h = true
	#
	## Handle attack inputs
	#if Input.is_action_just_pressed("attack") and not is_attacking:
		#is_attacking = true
		#animated_sprit.play("attack1")
	#elif Input.is_action_just_pressed("attack2") and not is_attacking:
		#is_attacking = true
		#animated_sprit.play("attack2")
	#elif Input.is_action_just_pressed("attack3") and not is_attacking:
		#is_attacking = true
		#animated_sprit.play("attack3")
	#
	## Only play other animations if not attacking
	#if not is_attacking:
		#if is_on_floor():
			#if direction == 0:
				#animated_sprit.play("idle")
			#else:
				#animated_sprit.play("run")
		#else:
			#animated_sprit.play("jump")
	#
	## Movement only if not attacking (optional, depends on your game style)
	#if direction:
		#velocity.x = direction * SPEED
	#else:
		#velocity.x = move_toward(velocity.x, 0, SPEED)
	#move_and_slide()
#
## Add these new functions to your player script:
#
#func damage_enemies_in_range():
	#var enemies = get_tree().get_nodes_in_group("enemies")
	#
	#for enemy in enemies:
		#if enemy != null and is_instance_valid(enemy):
			#if enemy.health > 0 and global_position.distance_to(enemy.global_position) <= attack_range:
				#var old_health = enemy.health
				#enemy.take_damage(attack_damage)
				## Only print if damage was actually dealt
				#if enemy.health < old_health:
					#print("Player hit enemy for ", attack_damage, " damage!")
			#
		##if global_position.distance_to(enemy.global_position) <= attack_range:
			##enemy.take_damage(attack_damage)
			##print("Player hit enemy for ", attack_damage, " damage!")
#
#func take_damage(damage_amount: int):
	#player_health -= damage_amount
	#print("Player took ", damage_amount, " damage. Health: ", player_health)
	#
	#if player_health <= 0:
		#die()
	## Add your player damage effects here (screen flash, hurt sound, etc.)
#
#func die():
	#print("Player died!")
	## Add your player death logic here
	## For now, just restart the scene
	#get_tree().reload_current_scene()
	#
	#




extends CharacterBody2D
const SPEED = 400.0
const JUMP_VELOCITY = -400.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
@onready var animated_sprit = $AnimatedSprite2D
var is_attacking = false
@export var player_health = 100
@export var attack_damage = 25
@export var attack_range = 60.0

func _ready():
	animated_sprit.animation_finished.connect(_on_animation_finished)
	add_to_group("player")

func _on_animation_finished():
	if animated_sprit.animation == "attack1" or animated_sprit.animation == "attack2" or animated_sprit.animation == "attack3":
		is_attacking = false
		damage_enemies_in_range()

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_attacking:
		velocity.y = JUMP_VELOCITY
		
	var direction = Input.get_axis("move_left", "move_right")
	if direction > 0:
		animated_sprit.flip_h = false
	elif direction < 0:
		animated_sprit.flip_h = true
	
	if Input.is_action_just_pressed("attack") and not is_attacking:
		is_attacking = true
		animated_sprit.play("attack1")
	elif Input.is_action_just_pressed("attack2") and not is_attacking:
		is_attacking = true
		animated_sprit.play("attack2")
	elif Input.is_action_just_pressed("attack3") and not is_attacking:
		is_attacking = true
		animated_sprit.play("attack3")
	
	if not is_attacking:
		if is_on_floor():
			if direction == 0:
				animated_sprit.play("idle")
			else:
				animated_sprit.play("run")
		else:
			animated_sprit.play("jump")
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()

func damage_enemies_in_range():
	var enemies = get_tree().get_nodes_in_group("enemies")
	
	for enemy in enemies:
		if enemy != null and is_instance_valid(enemy):
			if enemy.health > 0 and global_position.distance_to(enemy.global_position) <= attack_range:
				var old_health = enemy.health
				enemy.take_damage(attack_damage)
				if enemy.health < old_health:
					print("Player hit enemy for ", attack_damage, " damage!")
	

	#var boss = get_tree().get_first_node_in_group("boss")
	#if boss != null and is_instance_valid(boss):
		#if boss.has_method("get") and "is_dead" in boss and "health" in boss:
			#if not boss.is_dead and boss.health > 0:
				#if global_position.distance_to(boss.global_position) <= attack_range:
					#boss.take_damage(attack_damage)
					#print("Player hit boss for ", attack_damage, " damage!")	
	##
	#var boss = get_tree().get_first_node_in_group("boss")
	#if boss != null and is_instance_valid(boss) and boss.health > 0 and not boss.is_dead:
		#if global_position.distance_to(boss.global_position) <= attack_range:
			#boss.take_damage(attack_damage)
			#print("Player hit boss for ", attack_damage, " damage!")

	var boss = get_tree().get_first_node_in_group("boss")
	if boss and is_instance_valid(boss) and not boss.is_dead:
		if global_position.distance_to(boss.global_position) <= attack_range:
			var old_health = boss.health
			boss.take_damage(attack_damage)
			if boss.health < old_health: # only print if boss actually lost HP
				print("Player hit boss for ", attack_damage, " damage!")

func take_damage(damage_amount: int):
	player_health -= damage_amount
	print("Player took ", damage_amount, " damage. Health: ", player_health)
	
	if player_health <= 0:
		die()

func die():
	print("Player died!")
	get_tree().reload_current_scene()
