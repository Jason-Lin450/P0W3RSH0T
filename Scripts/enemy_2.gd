extends Enemy

func _ready() -> void:
	super()
	scale = Vector2(0.75, 0.75)
	knockback = Vector2(0, 0)
	knockback_dampen = 1000.0
	speed = 150.0 * speed_scale / scale.x
	health = 2.0 * health_scale
	maxhealth = 2.0 * health_scale
	dmg = 1.0 * damage_scale

func _physics_process(delta: float) -> void:
	if (health <= 0):
		queue_free()
		return
	
	move_towards(player)
	process_collision()
	process_knockback(delta)
