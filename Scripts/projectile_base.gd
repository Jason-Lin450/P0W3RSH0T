extends Area2D
class_name ProjectileBase

@onready var level_ui := get_tree().get_first_node_in_group("levelui")
@onready var player := get_tree().get_first_node_in_group("player")
@onready var borders := get_tree().get_nodes_in_group("borders")
@onready var enemies := get_tree().get_nodes_in_group("enemies")
var rng := RandomNumberGenerator.new()
var hit_enemies: Array[Node2D] = []
var speed
var dmg
var knockback
var bounces
var pierces
var ricochets
var warps

func border_collision(body: StaticBody2D) -> void:
	hit_enemies.clear()
	if (warps > 0):
		if borders.slice(4, 8).has(body):
			position.x = 1280 - position.x
		else:
			position.y = 720 - position.y
		warps -= 1
	elif (bounces > 0):
		if borders.slice(4, 8).has(body):
			rotation_degrees = 180.0 - rotation_degrees
		else:
			rotation_degrees = -rotation_degrees
		bounces -= 1
	else:
		queue_free()
		return

func enemy_collision(body: Enemy) -> void:
	body.health -= dmg
	body.knockback += global_transform.x.normalized() * knockback
	level_ui.current_enemy = body
	if (ricochets > 0):
		hit_enemies.clear()
		hit_enemies.append(body)
		enemies = enemies.filter(func(enemy): return is_instance_valid(enemy) and !hit_enemies.has(enemy))
		if (enemies.is_empty()):
			rotation_degrees = rng.randf_range(0, 360)
		else:
			look_at(enemies.pick_random().global_position)
		ricochets -= 1
	elif (pierces > 0):
		hit_enemies.append(body)
		pierces -= 1
	else:
		queue_free()
		return
