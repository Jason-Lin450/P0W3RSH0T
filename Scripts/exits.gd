extends Node2D

@onready var level := $".."
@onready var level_ui := get_tree().get_first_node_in_group("levelui")
var is_resetting = false

func _on_top_left_body_entered(body: Node2D) -> void:
	_reset(body)

func _on_top_right_body_entered(body: Node2D) -> void:
	_reset(body)

func _on_bottom_left_body_entered(body: Node2D) -> void:
	_reset(body)

func _on_bottom_right_body_entered(body: Node2D) -> void:
	_reset(body)

func _on_left_top_body_entered(body: Node2D) -> void:
	_reset(body)

func _on_left_bottom_body_entered(body: Node2D) -> void:
	_reset(body)

func _on_right_top_body_entered(body: Node2D) -> void:
	_reset(body)

func _on_right_bottom_body_entered(body: Node2D) -> void:
	_reset(body)

func _reset(body: Node2D):
	if body == get_tree().get_first_node_in_group("player"):
		if is_resetting:
			return
		is_resetting = true
		level_ui.fade_to_black()
		await get_tree().create_timer(1.0, false).timeout
		level.reset.call_deferred()
