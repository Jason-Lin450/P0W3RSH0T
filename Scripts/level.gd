extends Node2D

@onready var Levels = [
	[
		SpawnInfo.new({
			"time": 0,
			"scene": preload("res://Scenes/enemy_1.tscn"),
			"position": Vector2(780, 360)
		}),
		SpawnInfo.new({
			"time": 5,
			"scene": preload("res://Scenes/enemy_1.tscn"),
			"position": Vector2(960, 540),
			"reflect_x": true,
			"reflect_y": true
		}),
		SpawnInfo.new({
			"time": 7,
			"amount": 4,
			"delay": 0.1,
			"scene": preload("res://Scenes/enemy_1.tscn"),
			"position": Vector2(960, 540),
			"offset_y": -120
		}),
		SpawnInfo.new({
			"time": 9,
			"amount": 3,
			"delay": 0.5,
			"scene": preload("res://Scenes/enemy_2.tscn"),
			"position": Vector2(640, 360),
			"random_radius": 100
		})
	] as Array[SpawnInfo]]
@onready var Player := $Player
@onready var PlayerHB := $Player/PlayerHB
@onready var Borders := $Borders
@onready var TopBorderLeft := $Borders/TopBorderLeft
@onready var TopBorderRight := $Borders/TopBorderRight
@onready var BottomBorderLeft := $Borders/BottomBorderLeft
@onready var BottomBorderRight := $Borders/BottomBorderRight
@onready var LeftBorderTop := $Borders/LeftBorderTop
@onready var LeftBorderBottom := $Borders/LeftBorderBottom
@onready var RightBorderTop := $Borders/RightBorderTop
@onready var RightBorderBottom := $Borders/RightBorderBottom
@onready var TopBorderLeftHB := $Borders/TopBorderLeft/TopBorderLeftHB
@onready var TopBorderRightHB := $Borders/TopBorderRight/TopBorderRightHB
@onready var BottomBorderLeftHB := $Borders/BottomBorderLeft/BottomBorderLeftHB
@onready var BottomBorderRightHB := $Borders/BottomBorderRight/BottomBorderRightHB
@onready var LeftBorderTopHB := $Borders/LeftBorderTop/LeftBorderTopHB
@onready var LeftBorderBottomHB := $Borders/LeftBorderBottom/LeftBorderBottomHB
@onready var RightBorderTopHB := $Borders/RightBorderTop/RightBorderTopHB
@onready var RightBorderBottomHB := $Borders/RightBorderBottom/RightBorderBottomHB
@onready var Projectiles := $Projectiles
@onready var SubProjectiles := $SubProjectiles
@onready var Enemies := $Enemies
@onready var Indicators := $Indicators
@onready var EnemyTimer := $EnemyTimer
@onready var spawns: Array[SpawnInfo] = Levels.pick_random()
var projectile_scene := preload("res://Scenes/projectile.tscn")
var sub_projectile_scene := preload("res://Scenes/sub_projectile.tscn")
var indicator_scene := preload("res://Scenes/indicator.tscn")
var rng := RandomNumberGenerator.new()
var indicator_time = 2

func _ready() -> void:
	rng.randomize()
	Player.process_mode = Node.PROCESS_MODE_DISABLED
	Enemies.child_exiting_tree.connect(_on_enemy_removed)
	
	_entry("left")
	await get_tree().create_timer(2.5).timeout
	Player.process_mode = Node.PROCESS_MODE_ALWAYS
	
	Player.shoot.connect(_on_player_shoot)
	Player.subshoot.connect(_on_player_sub_shoot)
	
	EnemyTimer.start(spawns[0].time)

func _entry(dir: String) -> void:
	var radius = PlayerHB.shape.radius * Player.scale.x
	var tween = create_tween()
	if (dir == "left"):
		_move_borders(
			LeftBorderTop, 
			LeftBorderBottom, 
			"position:y", 
			LeftBorderTop.position.y - radius * 2, 
			LeftBorderBottom.position.y + radius * 2,
			2, 
			Tween.TRANS_BOUNCE, 
			Tween.EASE_OUT)
		Player.position = Vector2(-PlayerHB.shape.radius, 360)
		tween.tween_property(
			Player, 
			"position:x", 
			Player.position.x + 260 + radius, 
			2
			).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tween.finished
		_move_borders(
			LeftBorderTop, 
			LeftBorderBottom, 
			"position:y", 
			LeftBorderTop.position.y + radius * 2, 
			LeftBorderBottom.position.y - radius * 2, 
			0.5, 
			Tween.TRANS_SINE, 
			Tween.EASE_OUT)
	elif (dir == "right"):
		_move_borders(
			RightBorderTop, 
			RightBorderBottom, 
			"position:y", 
			RightBorderTop.position.y - radius * 2, 
			RightBorderBottom.position.y + radius * 2,
			2, 
			Tween.TRANS_BOUNCE, 
			Tween.EASE_OUT)
		Player.position = Vector2(1280 + PlayerHB.shape.radius, 360)
		tween.tween_property(
			Player, 
			"position:x", 
			Player.position.x - 260 - radius, 
			2
			).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tween.finished
		_move_borders(
			RightBorderTop, 
			RightBorderBottom, 
			"position:y", 
			RightBorderTop.position.y + radius * 2, 
			RightBorderBottom.position.y - radius * 2, 
			0.5, 
			Tween.TRANS_SINE, 
			Tween.EASE_OUT)
	elif (dir == "up"):
		_move_borders(
			TopBorderLeft, 
			TopBorderRight, 
			"position:x", 
			TopBorderLeft.position.x - radius * 2, 
			TopBorderRight.position.x + radius * 2,
			2, 
			Tween.TRANS_BOUNCE, 
			Tween.EASE_OUT)
		Player.position = Vector2(640, -PlayerHB.shape.radius - 160)
		tween.tween_property(
			Player, 
			"position:y", 
			Player.position.y + 260 + radius, 
			2
			).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tween.finished
		_move_borders(
			TopBorderLeft, 
			TopBorderRight, 
			"position:x", 
			TopBorderLeft.position.x + radius * 2, 
			TopBorderRight.position.x - radius * 2, 
			0.5, 
			Tween.TRANS_SINE, 
			Tween.EASE_OUT)
	elif (dir == "down"):
		_move_borders(
			BottomBorderLeft, 
			BottomBorderRight, 
			"position:x", 
			BottomBorderLeft.position.x - radius * 2, 
			BottomBorderRight.position.x + radius * 2,
			2, 
			Tween.TRANS_BOUNCE, 
			Tween.EASE_OUT)
		Player.position = Vector2(640, 880 + PlayerHB.shape.radius)
		tween.tween_property(
			Player, 
			"position:y", 
			Player.position.y - 260 - radius, 
			2
			).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tween.finished
		_move_borders(
			BottomBorderLeft, 
			BottomBorderRight, 
			"position:x", 
			BottomBorderLeft.position.x + radius * 2, 
			BottomBorderRight.position.x - radius * 2, 
			0.5, 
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
		EnemyTimer.start(spawns[0].time)

func _on_player_shoot(pos, ang) -> void:
	var projectile = projectile_scene.instantiate()
	Projectiles.add_child(projectile)
	projectile.position = pos
	projectile.rotation_degrees = ang
	
func _on_player_sub_shoot(pos, ang) -> void:
	var subprojectile = sub_projectile_scene.instantiate()
	SubProjectiles.add_child(subprojectile)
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
	Enemies.add_child(enemy)
	var indicator = indicator_scene.instantiate()
	Indicators.add_child(indicator)
	indicator.position = pos
	indicator._spawn_enemy(enemy, indicator_time)
	if (rx and ry):
		_spawn_indicator(scene, Vector2(1280, 720) - pos)
	elif (rx):
		_spawn_indicator(scene, Vector2(1280 - pos.x, pos.y))
	elif (ry):
		_spawn_indicator(scene, Vector2(pos.x, 720 - pos.y))
	if (m):
		_spawn_indicator(scene, Vector2(pos.x, 720 - pos.y), true, true)

func _on_enemy_removed(_enemy) -> void:
	if Enemies.get_child_count() == 1 and spawns.is_empty():
		_move_borders(
		RightBorderTop, 
		RightBorderBottom, 
		"rotation_degrees", 
		-90, 
		90, 
		2, 
		Tween.TRANS_SINE, 
		Tween.EASE_OUT)
