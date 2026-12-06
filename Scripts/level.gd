extends Node2D

@onready var Player := $Player
@onready var Borders := $Borders
@onready var LeftBorderTop := $Borders/LeftBorderTop
@onready var LeftBorderBottom := $Borders/LeftBorderBottom
@onready var Projectiles := $Projectiles
@onready var SubProjectiles := $SubProjectiles
@onready var Enemies := $Enemies
@onready var Indicators := $Indicators
@onready var EnemyTimer := $EnemyTimer
var projectile_scene := preload("res://Scenes/projectile.tscn")
var sub_projectile_scene := preload("res://Scenes/sub_projectile.tscn")
var indicator_scene := preload("res://Scenes/indicator.tscn")
var spawns: Array[SpawnInfo] = [
	SpawnInfo.new({
		"time": 0,
		"scene": preload("res://Scenes/enemy_1.tscn"),
		"position": Vector2(768, 320)
	}),
	SpawnInfo.new({
		"time": 5,
		"scene": preload("res://Scenes/enemy_1.tscn"),
		"position": Vector2(832, 128),
		"reflect_x": true,
		"reflect_y": true
	}),
	SpawnInfo.new({
		"time": 7,
		"amount": 4,
		"delay": 0.1,
		"scene": preload("res://Scenes/enemy_1.tscn"),
		"position": Vector2(832, 128),
		"offset_y": 128
	}),
	SpawnInfo.new({
		"time": 9,
		"amount": 3,
		"delay": 0.5,
		"scene": preload("res://Scenes/enemy_2.tscn"),
		"position": Vector2(342, 190),
		"random_radius": 100
	})
]
var rng := RandomNumberGenerator.new()
var indicator_time = 2
var window: Rect2

func _ready() -> void:
	window = get_viewport_rect()
	rng.randomize()
	Player.process_mode = Node.PROCESS_MODE_DISABLED
	Player.position = Vector2(-Player.get_child(0).shape.radius, window.size.y / 2)
	
	var radius = Player.get_child(0).shape.radius
	var tween = create_tween().set_parallel(true)
	tween.tween_property(
		LeftBorderTop, 
		"position:y", 
		LeftBorderTop.position.y - radius * 2, 2
		).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(
		LeftBorderBottom, 
		"position:y", 
		LeftBorderBottom.position.y + radius * 2, 2
		).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(
		Player, 
		"position:x", 
		radius * 8, 2
		).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished
	tween = create_tween().set_parallel(true)
	tween.tween_property(
		LeftBorderTop, 
		"position:y", 
		LeftBorderTop.position.y + radius * 2, 0.5
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(
		LeftBorderBottom, 
		"position:y", 
		LeftBorderBottom.position.y - radius * 2, 0.5
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	Player.process_mode = Node.PROCESS_MODE_ALWAYS
	
	Player.shoot.connect(_on_player_shoot)
	Player.subshoot.connect(_on_player_sub_shoot)
	
	EnemyTimer.start(spawns[0].time)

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

func _spawn_wave(s: SpawnInfo):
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
):
	var enemy = scene.instantiate()
	Enemies.add_child(enemy)
	var indicator = indicator_scene.instantiate()
	Indicators.add_child(indicator)
	indicator.position = pos
	indicator._spawn_enemy(enemy, indicator_time)
	if (rx and ry):
		_spawn_indicator(scene, window.size - pos)
	elif (rx):
		_spawn_indicator(scene, Vector2(window.size.x - pos.x, pos.y))
	elif (ry):
		_spawn_indicator(scene, Vector2(pos.x, window.size.y - pos.y))
	if (m):
		_spawn_indicator(scene, Vector2(pos.x, window.size.y - pos.y), true, true)
