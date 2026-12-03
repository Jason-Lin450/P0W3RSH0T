extends Enemy

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	visible = false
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
	
	_move_towards(Player)
	_process_collision()
	_process_knockback(delta)
