extends Node2D

@onready var top_border_left := $TopBorderLeft
@onready var top_border_right := $TopBorderRight
@onready var bottom_border_left := $BottomBorderLeft
@onready var bottom_border_right := $BottomBorderRight
@onready var left_border_top := $LeftBorderTop
@onready var left_border_bottom := $LeftBorderBottom
@onready var right_border_top := $RightBorderTop
@onready var right_border_bottom := $RightBorderBottom
@onready var top_bumper := $TopBumper
@onready var bottom_bumper := $BottomBumper
@onready var left_bumper := $LeftBumper
@onready var right_bumper := $RightBumper
@onready var top_border_left_position = top_border_left.position
@onready var top_border_right_position = top_border_right.position
@onready var bottom_border_left_position = bottom_border_left.position
@onready var bottom_border_right_position = bottom_border_right.position
@onready var left_border_top_position = left_border_top.position
@onready var left_border_bottom_position = left_border_bottom.position
@onready var right_border_top_position = right_border_top.position
@onready var right_border_bottom_position = right_border_bottom.position
@onready var top_border_left_rotation = top_border_left.rotation
@onready var top_border_right_rotation = top_border_right.rotation
@onready var bottom_border_left_rotation = bottom_border_left.rotation
@onready var bottom_border_right_rotation = bottom_border_right.rotation
@onready var left_border_top_rotation = left_border_top.rotation
@onready var left_border_bottom_rotation = left_border_bottom.rotation
@onready var right_border_top_rotation = right_border_top.rotation
@onready var right_border_bottom_rotation = right_border_bottom.rotation
var border_tweens: Array[Tween] = []

func _ready() -> void:
	top_bumper.scale = Vector2.ZERO
	bottom_bumper.scale = Vector2.ZERO
	left_bumper.scale = Vector2.ZERO
	right_bumper.scale = Vector2.ZERO

func _move_borders(
	border_1: Node2D, 
	border_2: Node2D, 
	property: String,
	dist1: float, 
	dist2: float,
	time: float, 
	trans: Tween.TransitionType, 
	ease_type: Tween.EaseType
	):
	var tween = create_tween().set_parallel(true).set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	border_tweens.append(tween)
	tween.finished.connect(func(): border_tweens.erase(tween))
	tween.tween_property(
		border_1, property, dist1, time
		).set_trans(trans).set_ease(ease_type)
	tween.tween_property(
		border_2, property, dist2, time
		).set_trans(trans).set_ease(ease_type)

func _exit(dir: String):
	var bumper
	var border_1
	var border_2
	var degrees1
	var degrees2
	if (dir == "left" or dir == "down"):
		if (dir == "left"):
			border_1 = left_border_top
			border_2 = left_border_bottom
			bumper = left_bumper
		elif (dir == "down"):
			border_1 = bottom_border_left
			border_2 = bottom_border_right
			bumper = bottom_bumper
		degrees1 = 90
		degrees2 = -90
	elif (dir == "right" or dir == "up"):
		if (dir == "right"):
			border_1 = right_border_top
			border_2 = right_border_bottom
			bumper = right_bumper
		elif (dir == "up"):
			border_1 = top_border_left
			border_2 = top_border_right
			bumper = top_bumper
		degrees1 = -90
		degrees2 = 90
	_move_borders(
		border_1, 
		border_2, 
		"rotation_degrees", 
		degrees1, 
		degrees2, 
		2, 
		Tween.TRANS_SINE, 
		Tween.EASE_OUT
		)
	var tween = create_tween().set_parallel(true).set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(bumper, "scale", Vector2(2, 2), 1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	border_tweens.append(tween)
	tween.finished.connect(func(): border_tweens.erase(tween))

func reset_borders() -> void:
	for tween in border_tweens:
		if tween.is_running():
			tween.kill()
	
	border_tweens.clear()
	
	top_border_left.position = top_border_left_position
	top_border_right.position = top_border_right_position
	bottom_border_left.position = bottom_border_left_position
	bottom_border_right.position = bottom_border_right_position
	left_border_top.position = left_border_top_position
	left_border_bottom.position = left_border_bottom_position
	right_border_top.position = right_border_top_position
	right_border_bottom.position = right_border_bottom_position
	top_border_left.rotation = top_border_left_rotation
	top_border_right.rotation = top_border_right_rotation
	bottom_border_left.rotation = bottom_border_left_rotation
	bottom_border_right.rotation = bottom_border_right_rotation
	left_border_top.rotation = left_border_top_rotation
	left_border_bottom.rotation = left_border_bottom_rotation
	right_border_top.rotation = right_border_top_rotation
	right_border_bottom.rotation = right_border_bottom_rotation
	top_bumper.scale = Vector2.ZERO
	bottom_bumper.scale = Vector2.ZERO
	left_bumper.scale = Vector2.ZERO
	right_bumper.scale = Vector2.ZERO
