extends Node2D

@onready var level := $".."
@onready var level_ui := $"../LevelUI"
@onready var player := $"../Player"
var is_resetting = false

func _on_top_left_body_entered(body: Node2D) -> void:
	_reset(body, "down")

func _on_top_right_body_entered(body: Node2D) -> void:
	_reset(body, "down")

func _on_bottom_left_body_entered(body: Node2D) -> void:
	_reset(body, "up")

func _on_bottom_right_body_entered(body: Node2D) -> void:
	_reset(body, "up")

func _on_left_top_body_entered(body: Node2D) -> void:
	_reset(body, "right")

func _on_left_bottom_body_entered(body: Node2D) -> void:
	_reset(body, "right")

func _on_right_top_body_entered(body: Node2D) -> void:
	_reset(body, "left")

func _on_right_bottom_body_entered(body: Node2D) -> void:
	_reset(body, "left")

func _reset(body: Node2D, dir: String):
	if body == player:
		if is_resetting:
			return
		is_resetting = true
		level_ui.fade_to_black()
		await get_tree().create_timer(1.0, false).timeout
		level.call_deferred("reset", dir)
