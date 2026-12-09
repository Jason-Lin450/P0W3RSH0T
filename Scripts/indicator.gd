extends Marker2D

@onready var sprite := $IndicatorSprite
	
func spawn_enemy(body: Node2D, time: float):
	sprite.texture = body.sprite.texture
	var duration := time
	var relative_scale = body.sprite.scale * body.scale / sprite.scale
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", relative_scale, duration).from(relative_scale * 2)
	tween.tween_property(sprite, "self_modulate:a", 0.1, duration).from(0.6)
	await tween.finished
	body.position = position
	body.visible = true
	body.process_mode = Node.PROCESS_MODE_INHERIT
	queue_free()
