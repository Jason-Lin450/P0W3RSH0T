extends ProjectileBase

func _ready() -> void:
	speed = player.projectile_speed
	dmg = player.dmg
	knockback = player.knockback
	bounces = player.bounces
	pierces = player.pierces
	ricochets = player.ricochets
	warps = player.warps

func _physics_process(delta: float) -> void:
	position += global_transform.x.normalized() * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group('borders'):
		border_collision(body)
	elif body.is_in_group("enemies") and !hit_enemies.has(body):
		enemy_collision(body)
