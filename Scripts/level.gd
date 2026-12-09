extends Node2D

@onready var Levels = [
	[
		SpawnInfo.new({
			"time": 0,
			"scene": preload("res://Scenes/enemy_1.tscn"),
			"position": Vector2(780, 360)
		}),
		#SpawnInfo.new({
			#"time": 5,
			#"scene": preload("res://Scenes/enemy_1.tscn"),
			#"position": Vector2(960, 540),
			#"reflect_x": true,
			#"reflect_y": true
		#}),
		#SpawnInfo.new({
			#"time": 7,
			#"amount": 4,
			#"delay": 0.1,
			#"scene": preload("res://Scenes/enemy_1.tscn"),
			#"position": Vector2(960, 540),
			#"offset_y": -120
		#}),
		#SpawnInfo.new({
			#"time": 9,
			#"amount": 3,
			#"delay": 0.5,
			#"scene": preload("res://Scenes/enemy_2.tscn"),
			#"position": Vector2(640, 360),
			#"random_radius": 100
		#})
	] as Array[SpawnInfo]]
@onready var player := $Player
@onready var player_hb := $Player/PlayerHB
@onready var border := $Borders
@onready var top_border_left := $Borders/TopBorderLeft
@onready var top_border_right := $Borders/TopBorderRight
@onready var bottom_border_left := $Borders/BottomBorderLeft
@onready var bottom_border_right := $Borders/BottomBorderRight
@onready var left_border_top := $Borders/LeftBorderTop
@onready var left_border_bottom := $Borders/LeftBorderBottom
@onready var right_border_top := $Borders/RightBorderTop
@onready var right_border_bottom := $Borders/RightBorderBottom
@onready var top_border_left_hb := $Borders/TopBorderLeft/TopBorderLeftHB
@onready var top_border_right_hb := $Borders/TopBorderRight/TopBorderRightHB
@onready var bottom_border_left_hb := $Borders/BottomBorderLeft/BottomBorderLeftHB
@onready var bottom_border_right_hb := $Borders/BottomBorderRight/BottomBorderRightHB
@onready var left_border_top_hb := $Borders/LeftBorderTop/LeftBorderTopHB
@onready var left_border_bottom_hb := $Borders/LeftBorderBottom/LeftBorderBottomHB
@onready var right_border_top_hb := $Borders/RightBorderTop/RightBorderTopHB
@onready var right_border_bottom_hb := $Borders/RightBorderBottom/RightBorderBottomHB
@onready var projectiles := $Projectiles
@onready var sub_projectiles := $SubProjectiles
@onready var enemies := $Enemies
@onready var indicators := $Indicators
@onready var enemy_timer := $EnemyTimer
@onready var spawns: Array[SpawnInfo] = Levels.pick_random()
var projectile_scene := preload("res://Scenes/projectile.tscn")
var sub_projectile_scene := preload("res://Scenes/sub_projectile.tscn")
var indicator_scene := preload("res://Scenes/indicator.tscn")
var rng := RandomNumberGenerator.new()
var indicator_time = 2

func _ready() -> void:
	rng.randomize()
	player.process_mode = Node.PROCESS_MODE_DISABLED
	enemies.child_exiting_tree.connect(_on_enemy_removed)
	
	_entry("left")
	await get_tree().create_timer(2.5).timeout
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	
	player.shoot.connect(on_player_shoot)
	player.subshoot.connect(on_player_sub_shoot)
	
	enemy_timer.start(spawns[0].time)

func _entry(dir: String) -> void:
	var radius = player_hb.shape.radius * player.scale.x
	var tween = create_tween()
	if (dir == "left"):
		_move_borders(
			left_border_top, 
			left_border_bottom, 
			"position:y", 
			left_border_top.position.y - radius * 2, 
			left_border_bottom.position.y + radius * 2,
			2, 
			Tween.TRANS_BOUNCE, 
			Tween.EASE_OUT)
		player.position = Vector2(-player_hb.shape.radius, 360)
		tween.tween_property(
			player, 
			"position:x", 
			player.position.x + 260 + radius, 
			2
			).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tween.finished
		_move_borders(
			left_border_top, 
			left_border_bottom, 
			"position:y", 
			left_border_top.position.y + radius * 2, 
			left_border_bottom.position.y - radius * 2, 
			0.5, 
			Tween.TRANS_SINE, 
			Tween.EASE_OUT)
	elif (dir == "right"):
		_move_borders(
			right_border_top, 
			right_border_bottom, 
			"position:y", 
			right_border_top.position.y - radius * 2, 
			right_border_bottom.position.y + radius * 2,
			2, 
			Tween.TRANS_BOUNCE, 
			Tween.EASE_OUT)
		player.position = Vector2(1280 + player_hb.shape.radius, 360)
		tween.tween_property(
			player, 
			"position:x", 
			player.position.x - 260 - radius, 
			2
			).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tween.finished
		_move_borders(
			right_border_top, 
			right_border_bottom, 
			"position:y", 
			right_border_top.position.y + radius * 2, 
			right_border_bottom.position.y - radius * 2, 
			0.5, 
			Tween.TRANS_SINE, 
			Tween.EASE_OUT)
	elif (dir == "up"):
		_move_borders(
			top_border_left, 
			top_border_right, 
			"position:x", 
			top_border_left.position.x - radius * 2, 
			top_border_right.position.x + radius * 2,
			2, 
			Tween.TRANS_BOUNCE, 
			Tween.EASE_OUT)
		player.position = Vector2(640, -player_hb.shape.radius - 160)
		tween.tween_property(
			player, 
			"position:y", 
			player.position.y + 260 + radius, 
			2
			).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tween.finished
		_move_borders(
			top_border_left, 
			top_border_left, 
			"position:x", 
			top_border_left.position.x + radius * 2, 
			top_border_right.position.x - radius * 2, 
			0.5, 
			Tween.TRANS_SINE, 
			Tween.EASE_OUT)
	elif (dir == "down"):
		_move_borders(
			bottom_border_left, 
			bottom_border_right, 
			"position:x", 
			bottom_border_left.position.x - radius * 2, 
			bottom_border_right.position.x + radius * 2,
			2, 
			Tween.TRANS_BOUNCE, 
			Tween.EASE_OUT)
		player.position = Vector2(640, 880 + player_hb.shape.radius)
		tween.tween_property(
			player, 
			"position:y", 
			player.position.y - 260 - radius, 
			2
			).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tween.finished
		_move_borders(
			bottom_border_left, 
			bottom_border_right, 
			"position:x", 
			bottom_border_left.position.x + radius * 2, 
			bottom_border_right.position.x - radius * 2, 
			0.5, 
			Tween.TRANS_SINE, 
			Tween.EASE_OUT)

func _exit(dir: String) -> void:
	if (dir == "left"):
		_move_borders(
		left_border_top, 
		left_border_bottom, 
		"rotation_degrees", 
		90, 
		-90, 
		2, 
		Tween.TRANS_SINE, 
		Tween.EASE_OUT)
	elif (dir == "right"):
		_move_borders(
		right_border_top, 
		right_border_bottom, 
		"rotation_degrees", 
		-90, 
		90, 
		2, 
		Tween.TRANS_SINE, 
		Tween.EASE_OUT)
	elif (dir == "up"):
		_move_borders(
		top_border_left, 
		top_border_right, 
		"rotation_degrees", 
		-90, 
		90, 
		2, 
		Tween.TRANS_SINE, 
		Tween.EASE_OUT)
	elif (dir == "down"):
		_move_borders(
		bottom_border_left, 
		bottom_border_right, 
		"rotation_degrees", 
		90, 
		-90, 
		2, 
		Tween.TRANS_SINE, 
		Tween.EASE_OUT)

func _move_borders(
	border_1: Node2D, 
	border_2: Node2D, 
	property: String,
	dist1: float, 
	dist2: float,
	time: float, 
	trans: Tween.TransitionType, 
	ease: Tween.EaseType
	) -> void:
	var tween = create_tween().set_parallel(true)
	tween.tween_property(
		border_1, property, dist1, time
		).set_trans(trans).set_ease(ease)
	tween.tween_property(
		border_2, property, dist2, time
		).set_trans(trans).set_ease(ease)

func _on_enemy_timer_timeout() -> void:
	_spawn_wave(spawns[0])
	spawns.pop_front()
	if !spawns.is_empty():
		enemy_timer.start(spawns[0].time)

func on_player_shoot(pos, ang) -> void:
	var projectile = projectile_scene.instantiate()
	projectiles.add_child(projectile)
	projectile.position = pos
	projectile.rotation_degrees = ang
	
func on_player_sub_shoot(pos, ang) -> void:
	var subprojectile = sub_projectile_scene.instantiate()
	sub_projectiles.add_child(subprojectile)
	subprojectile.position = pos
	subprojectile.rotation_degrees = ang

func _spawn_wave(s: SpawnInfo) -> void:
	for i in s.amount:
		var scene = s.scene
		if !s.scenes.is_empty():
			scene = s.scenes[i]
		_spawn_indicator(scene, _spawn_position(s, i), s.reflect_x, s.reflect_y, s.mirror)
		if s.delay > 0:
			await get_tree().create_timer(s.delay).timeout

func _spawn_position(s: SpawnInfo, i: int) -> Vector2:
	if !s.scenes.is_empty():
		return s.positions[i]
	if s.random_radius > 0:
		return s.position + _random_circle_offset(s.random_radius)
	if s.random_rect.size > Vector2.ZERO:
		return _random_point_in_rect(s.random_rect)
	return s.position + _pattern_offset(s, i)

func _pattern_offset(s: SpawnInfo, i: int) -> Vector2:
	var xy = Vector2(s.offset_x, s.offset_y) * i
	var polar = Vector2.from_angle(
		s.angle + s.offset_angle * i
	) * (
		s.radius + s.offset_radius * i
	)
	return xy + polar

func _random_circle_offset(radius: float) -> Vector2:
	return Vector2.from_angle(rng.randf_range(0.0, TAU)) * sqrt(rng.randf()) * radius

func _random_point_in_rect(rect: Rect2) -> Vector2:
	return rect.position + Vector2(rng.randf(), rng.randf()) * rect.size

func _spawn_indicator(
	scene: PackedScene, 
	pos: Vector2, 
	rx: bool = false, 
	ry: bool = false,
	m: bool = false
	) -> void:
	var enemy = scene.instantiate()
	enemies.add_child(enemy)
	var indicator = indicator_scene.instantiate()
	indicators.add_child(indicator)
	indicator.position = pos
	indicator.spawn_enemy(enemy, indicator_time)
	if (rx and ry):
		_spawn_indicator(scene, Vector2(1280, 720) - pos)
	elif (rx):
		_spawn_indicator(scene, Vector2(1280 - pos.x, pos.y))
	elif (ry):
		_spawn_indicator(scene, Vector2(pos.x, 720 - pos.y))
	if (m):
		_spawn_indicator(scene, Vector2(pos.x, 720 - pos.y), true, true)

func _on_enemy_removed(_enemy) -> void:
	if enemies.get_child_count() == 1 and spawns.is_empty():
		_exit("down")
