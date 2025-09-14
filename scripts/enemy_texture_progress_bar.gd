extends TextureProgressBar

var enemy: CharacterBody2D
var max_enemy_health: int = 100
var offset_y: float = -40

func _ready():
	max_value = max_enemy_health
	value = max_enemy_health
	step = 1
	size = Vector2(60, 8)
	
	# Now the enemy is the direct parent
	enemy = get_parent()
	
	if not enemy or not enemy.has_method("take_damage"):
		print("Warning: Enemy health bar could not find enemy!")
		return
	
	max_enemy_health = enemy.health
	max_value = max_enemy_health
	value = max_enemy_health
	visible = true

func _process(delta):
	if enemy and is_instance_valid(enemy) and not enemy.is_dead:
		update_health_display()
		update_position()
	else:
		queue_free()

func update_position():
	# Position directly above the enemy in world coordinates
	position = Vector2(-size.x / 2, offset_y)

func update_health_display():
	var current_health = clamp(enemy.health, 0, max_enemy_health)
	value = current_health
	
	var health_percentage = float(current_health) / float(max_enemy_health)
	
	if health_percentage > 0.6:
		modulate = Color.GREEN
	elif health_percentage > 0.3:
		modulate = Color.YELLOW
	else:
		modulate = Color.RED
	
	# Show only when damaged
	visible = current_health < max_enemy_health
