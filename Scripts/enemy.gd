extends CharacterBody2D
class_name Enemy

@onready var player := get_tree().get_first_node_in_group("player")
@onready var hb := $EnemyHB
@onready var sprite := $EnemySprite
@onready var health_scale = $"../..".enemy_health_scale
@onready var damage_scale = $"../..".enemy_damage_scale
@onready var speed_scale = $"../..".enemy_speed_scale
@onready var knockback
@onready var knockback_dampen
@onready var speed
@onready var health
@onready var maxhealth
@onready var dmg

func _ready() -> void:
	add_to_group("enemies")
	process_mode = Node.PROCESS_MODE_DISABLED
	visible = false
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(5, true)
	for i in 4:
		set_collision_mask_value(i + 1, true)

func process_knockback(delta: float):
	knockback = knockback.move_toward(Vector2.ZERO, knockback_dampen * delta)
	if (knockback.x < 0.1 && knockback.x > -0.1):
		knockback.x = 0
	if (knockback.y < 0.1 && knockback.y > -0.1):
		knockback.y = 0

func move_towards(body: Node2D):
	look_at(body.global_position)
	velocity = transform.x * speed + knockback
	move_and_slide()
	var push := Vector2.ZERO
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == self or !is_instance_valid(enemy):
			continue
		
		var offset = global_position - enemy.global_position
		var dist = offset.length()
		var min_dist = 0
		if (hb.shape is CircleShape2D and enemy.hb.shape is CircleShape2D):
			min_dist = hb.shape.radius + enemy.hb.shape.radius
		elif (hb.shape is CircleShape2D and enemy.hb.shape is RectangleShape2D):
			min_dist = hb.shape.radius + enemy.hb.shape.size.x * 0.5
		elif (hb.shape is RectangleShape2D and enemy.hb.shape is CircleShape2D):
			min_dist = hb.shape.size.x * 0.5 + enemy.hb.shape.radius
		elif (hb.shape is RectangleShape2D and enemy.hb.shape is RectangleShape2D):
			min_dist = hb.shape.size.x * 0.5 + enemy.hb.shape.size.x * 0.5
		if dist < min_dist and dist > 0:
			push += offset.normalized() * (min_dist - dist)

	global_position += push * 0.1

func process_collision():
	for i in get_slide_collision_count():
		if get_slide_collision_count() > 0 && get_slide_collision(i).get_collider() == player:
			queue_free()
			player.health -= dmg
			return
