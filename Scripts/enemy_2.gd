extends Enemy

func _ready() -> void:
	super()
	scale = Vector2(0.75, 0.75)
	knockback = Vector2(0, 0)
	knockback_dampen = 1000.0
	speed = 150.0 * 1 / scale.x
	health = 2.0
	maxhealth = 3.0
	dmg = 1.0

func _physics_process(delta: float) -> void:
	if (health <= 0):
		queue_free()
		return
	
	_move_towards(Player)
	_process_collision()
	_process_knockback(delta)
