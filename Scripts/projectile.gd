extends ProjectileBase

func _ready() -> void:
	speed = Player.projectile_speed
	dmg = Player.dmg
	knockback = Player.knockback
	bounces = Player.bounces
	pierces = Player.pierces
	ricochets = Player.ricochets
	warps = Player.warps

func _physics_process(delta: float) -> void:
	position += global_transform.x.normalized() * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group('borders'):
		_border_collision(body)
	elif body.is_in_group("enemies") and !hit_enemies.has(body):
		_enemy_collision(body)
