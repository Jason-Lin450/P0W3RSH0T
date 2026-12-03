extends CharacterBody2D
class_name Enemy

@onready var Player := get_tree().get_first_node_in_group("player")
@onready var HB := $EnemyHB
@onready var sprite := $EnemySprite
@onready var knockback
@onready var knockback_dampen
@onready var speed
@onready var health
@onready var maxhealth
@onready var dmg

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	visible = false

func _process_knockback(delta: float):
	knockback = knockback.move_toward(Vector2.ZERO, knockback_dampen * delta)
	if (knockback.x < 0.1 && knockback.x > -0.1):
		knockback.x = 0
	if (knockback.y < 0.1 && knockback.y > -0.1):
		knockback.y = 0

func _move_towards(body: Node2D):
	look_at(body.global_position)
	velocity = transform.x * speed + knockback
	move_and_slide()

func _process_collision():
	for i in get_slide_collision_count():
		if get_slide_collision_count() > 0 && get_slide_collision(i).get_collider() == Player:
			queue_free()
			Player.health -= dmg
			return
