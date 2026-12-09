extends Enemy

func _ready() -> void:
	super()
	knockback = Vector2(0, 0)
	knockback_dampen = 1000.0
	speed = 100.0
	health = 3.0
	maxhealth = 3.0
	dmg = 1.0

func _physics_process(delta: float) -> void:
	if (health <= 0):
		queue_free()
		return
	
	move_towards(player)
	process_collision()
	process_knockback(delta)
