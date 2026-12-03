extends Node2D

@onready var Player := $Player
@onready var Borders := $Borders
@onready var Projectiles := $Projectiles
@onready var SubProjectiles := $SubProjectiles
@onready var Enemies := $Enemies
@onready var EnemySpawns := $EnemySpawns
@onready var Indicators := $Indicators
@onready var EnemyTimer := $EnemyTimer
var projectile_scene := preload("res://Scenes/projectile.tscn")
var sub_projectile_scene := preload("res://Scenes/sub_projectile.tscn")
var indicator_scene := preload("res://Scenes/indicator.tscn")
var enemy_scenes: Array[PackedScene] = [
	preload("res://Scenes/enemy_1.tscn"),
	preload("res://Scenes/enemy_1.tscn"),
	preload("res://Scenes/enemy_1.tscn"),
	preload("res://Scenes/enemy_1.tscn"),
	preload("res://Scenes/enemy_1.tscn"),
	preload("res://Scenes/enemy_1.tscn"),
	preload("res://Scenes/enemy_1.tscn")
]
var rng := RandomNumberGenerator.new()
var spawn_times: Array[float] = [10, 6, 0.1]
var spawn_amount: Array[int] = [1, 2, 4]
var spawn_positions: Array[Vector2] = [
	Vector2(768, 320), 
	Vector2(832, 128),
	Vector2(320, 512),
	Vector2(832, 128),
	Vector2(832, 256),
	Vector2(832, 384),
	Vector2(832, 512)
	]
var indicator_time = 2

func _ready() -> void:
	rng.randomize()
	Player.process_mode = Node.PROCESS_MODE_DISABLED
	Player.position = Vector2(-Player.get_child(0).shape.radius, get_viewport_rect().size.y / 2)
	
	var tween = create_tween().set_parallel(true)
	tween.tween_property(Borders.get_child(4), "position:y", Borders.get_child(4).position.y - Player.get_child(0).shape.radius * 2, 2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(Borders.get_child(6), "position:y", Borders.get_child(6).position.y + Player.get_child(0).shape.radius * 2, 2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(Player, "position:x", Player.get_child(0).shape.radius * 8, 2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished
	tween = create_tween().set_parallel(true)
	tween.tween_property(Borders.get_child(4), "position:y", Borders.get_child(4).position.y + Player.get_child(0).shape.radius * 2, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(Borders.get_child(6), "position:y", Borders.get_child(6).position.y - Player.get_child(0).shape.radius * 2, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	Player.process_mode = Node.PROCESS_MODE_ALWAYS
	
	Player.shoot.connect(_on_player_shoot)
	Player.subshoot.connect(_on_player_sub_shoot)
	
	EnemyTimer.wait_time = 10
	EnemyTimer.start()

func _process(delta: float) -> void:
	if !EnemyTimer.is_stopped() and !spawn_times.is_empty() and EnemyTimer.time_left <= spawn_times[0]:
		spawn_times.pop_front()
		for i in range(spawn_amount[0]):
			var enemy = enemy_scenes[0].instantiate()
			enemy_scenes.pop_front()
			EnemySpawns.add_child(enemy)
			enemy.visible = false
			enemy.process_mode = Node.PROCESS_MODE_DISABLED
			var indicator = indicator_scene.instantiate()
			Indicators.add_child(indicator)
			var radius = enemy.HB.shape.radius
			var indicatorposition = spawn_positions[0]
			spawn_positions.pop_front()
			indicator.position = indicatorposition
			indicator._spawn_enemy(enemy, indicator_time)
		spawn_amount.pop_front()
	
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
	
