extends Enemy

func _ready() -> void:
	super()
	knockback = Vector2(0, 0)
	knockback_dampen = 1000.0
	speed = 100.0 * speed_scale
	health = 3.0 * health_scale
	maxhealth = 3.0 * health_scale
	dmg = 1.0 * damage_scale

func _physics_process(delta: float) -> void:
	if (health <= 0):
		queue_free()
		return
	
	move_towards(player)
	process_collision()
	process_knockback(delta)
