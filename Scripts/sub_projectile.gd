extends ProjectileBase

func _ready() -> void:
	scale = Vector2(0.5, 0.5)
	speed = player.sub_projectile_speed
	dmg = player.sub_dmg
	knockback = player.sub_knockback
	bounces = player.sub_bounces
	pierces = player.sub_pierces
	ricochets = player.sub_ricochets
	warps = player.sub_warps

func _physics_process(delta: float) -> void:
	position += global_transform.x.normalized() * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group('borders'):
		border_collision(body)
	elif body.is_in_group("enemies") and !hit_enemies.has(body):
		enemy_collision(body)
