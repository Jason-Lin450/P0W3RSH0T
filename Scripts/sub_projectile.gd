extends ProjectileBase

func _ready() -> void:
	scale = Vector2(0.5, 0.5)
	speed = Player.sub_projectile_speed
	dmg = Player.sub_dmg
	knockback = Player.sub_knockback
	bounces = Player.sub_bounces
	pierces = Player.sub_pierces
	ricochets = Player.sub_ricochets
	warps = Player.sub_warps

func _physics_process(delta: float) -> void:
	position += global_transform.x.normalized() * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group('borders'):
		_border_collision(body)
	elif body.is_in_group("enemies") and !hit_enemies.has(body):
		_enemy_collision(body)
