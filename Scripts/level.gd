extends Node2D

@onready var levels = $Levels.levels
@onready var player := $Player
@onready var player_hb := $Player/PlayerHB
@onready var borders := $Borders
@onready var exits := $Exits
@onready var top_border_left := $Borders/TopBorderLeft
@onready var top_border_right := $Borders/TopBorderRight
@onready var bottom_border_left := $Borders/BottomBorderLeft
@onready var bottom_border_right := $Borders/BottomBorderRight
@onready var left_border_top := $Borders/LeftBorderTop
@onready var left_border_bottom := $Borders/LeftBorderBottom
@onready var right_border_top := $Borders/RightBorderTop
@onready var right_border_bottom := $Borders/RightBorderBottom
@onready var top_border_left_hb := $Borders/TopBorderLeft/HB
@onready var top_border_right_hb := $Borders/TopBorderRight/HB
@onready var bottom_border_left_hb := $Borders/BottomBorderLeft/HB
@onready var bottom_border_right_hb := $Borders/BottomBorderRight/HB
@onready var left_border_top_hb := $Borders/LeftBorderTop/HB
@onready var left_border_bottom_hb := $Borders/LeftBorderBottom/HB
@onready var right_border_top_hb := $Borders/RightBorderTop/HB
@onready var right_border_bottom_hb := $Borders/RightBorderBottom/HB
@onready var projectiles := $Projectiles
@onready var sub_projectiles := $SubProjectiles
@onready var enemies := $Enemies
@onready var indicators := $Indicators
@onready var enemy_timer := $EnemyTimer
@onready var level_ui := $LevelUI
const DIRECTIONS: Array[Vector2i] = [
	Vector2i(-1, -2),
	Vector2i(1, -2),
	Vector2i(-1, 2),
	Vector2i(1, 2),
	Vector2i(-2, -1),
	Vector2i(-2, 1),
	Vector2i(2, -1),
	Vector2i(2, 1)]

var projectile_scene := preload("res://Scenes/projectile.tscn")
var sub_projectile_scene := preload("res://Scenes/sub_projectile.tscn")
var indicator_scene := preload("res://Scenes/indicator.tscn")
var map_scene := preload("res://Scenes/map.tscn")

var spawns
var map_node : Node
var map: Array[MapNode] = []
var rng := RandomNumberGenerator.new()
var current_depth: int = 0
var current_map_node: MapNode

var enemy_health_scale = 1
var enemy_damage_scale = 1
var enemy_speed_scale = 1
var indicator_time = 2

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for child in get_children():
		child.process_mode = Node.PROCESS_MODE_PAUSABLE
	enemies.child_exiting_tree.connect(_on_enemy_removed)
	player.shoot.connect(on_player_shoot)
	player.subshoot.connect(on_player_sub_shoot)
	reset("left")
	generate_map(10)
	current_map_node = map[0]

func reset(dir: String) -> void:
	level_ui.fade_from_black()
	spawns = levels.duplicate(true).pick_random()
	enemy_timer.stop()
	player.auto_fire = false
	borders.reset_borders()
	for projectile in projectiles.get_children():
		projectile.queue_free()
	for sub_projectile in sub_projectiles.get_children():
		sub_projectile.queue_free()
	for enemy in enemies.get_children():
		enemy.queue_free()
	for indicator in indicators.get_children():
		indicator.queue_free()
	rng.randomize()
	
	player.rotation = 0
	player.process_mode = Node.PROCESS_MODE_DISABLED
	
	_entry(dir)
	await get_tree().create_timer(2.5, false).timeout
	
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	enemy_timer.start(spawns[0].time)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("map"):
		if is_instance_valid(map_node):
			map_node.queue_free()
			map_node = null
			get_tree().paused = false
		else:
			map_node = map_scene.instantiate()
			add_child(map_node)
			get_tree().paused = true

func _entry(dir: String) -> void:
	var radius = player_hb.shape.radius * player.scale.x
	var tween = create_tween()
	var border_1: Node2D
	var border_2: Node2D
	var property: String
	var dist1: float
	var dist2: float
	var player_position: Vector2
	var player_property: String
	var player_dist: float
	var back1: float
	var back2: float
	tween.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	if (dir == "left" or dir == "right"):
		if (dir == "left"):
			border_1 = left_border_top
			border_2 = left_border_bottom
			player_position = Vector2(-player_hb.shape.radius, 360)
			player_dist = player_position.x + 260 + radius
		elif (dir == "right"):
			border_1 = right_border_top
			border_2 = right_border_bottom
			player_position = Vector2(1280 + player_hb.shape.radius, 360)
			player_dist = player_position.x - 260 - radius
		property = "position:y"
		dist1 = border_1.position.y - radius * 2
		dist2 = border_2.position.y + radius * 2
		player_property = "position:x"
		back1 = border_1.position.y
		back2 = border_2.position.y
	elif (dir == "up" or dir == "down"):
		if (dir == "up"):
			border_1 = top_border_left
			border_2 = top_border_right
			player_position = Vector2(640, -player_hb.shape.radius - 160)
			player_dist = player_position.y + 260 + radius
		elif (dir == "down"):
			border_1 = bottom_border_left
			border_2 = bottom_border_right
			player_position = Vector2(640, 880 + player_hb.shape.radius)
			player_dist = player_position.y - 260 - radius
		property = "position:x"
		dist1 = border_1.position.x - radius * 2
		dist2 = border_2.position.x + radius * 2
		player_property = "position:y"
		back1 = border_1.position.x
		back2 = border_2.position.x
	borders._move_borders(
		border_1, 
		border_2, 
		property, 
		dist1, 
		dist2,
		2, 
		Tween.TRANS_BOUNCE, 
		Tween.EASE_OUT
		)
	player.position = player_position
	tween.tween_property(
		player, 
		player_property, 
		player_dist, 
		2
		).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished
	borders._move_borders(
		border_1, 
		border_2, 
		property, 
		back1, 
		back2, 
		0.5, 
		Tween.TRANS_SINE, 
		Tween.EASE_OUT
		)

func _on_enemy_timer_timeout() -> void:
	_spawn_wave(spawns[0])
	spawns.pop_front()
	if !spawns.is_empty():
		enemy_timer.start(spawns[0].time)
	exits.is_resetting = false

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
			await get_tree().create_timer(s.delay, false).timeout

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
		if (exits.is_resetting == true):
			return
		borders._exit(["left", "right", "up", "down"].pick_random())
		enemy_health_scale *= 1.1
		enemy_damage_scale *= 1.1
		enemy_speed_scale *= 1.1

func generate_map(depth: int):
	map.clear()
	
	var deepest_nodes: Array[MapNode] = []
	
	var start = MapNode.new()
	start.grid_position = Vector2i.ZERO
	start.type = MapNode.Type.COMBAT
	start.depth = 0
	
	map.append(start)
	deepest_nodes.append(start)
	
	for d in range(depth):
		var nodes: Array[MapNode] = []
		
		for parent in deepest_nodes:
			for b in range(2):
				var directions = DIRECTIONS.duplicate()
				directions.shuffle()
				
				var merged = false
				
				for direction in directions:
					var pos = parent.grid_position + direction
					
					for existing in nodes:
						if existing.grid_position == pos:
							if pos not in parent.connections:
								if not would_intersect(parent, pos):
									parent.connections.append(pos)
									merged = true
									break
									
					if merged:
						break
						
				if merged:
					continue
					
				for direction in directions:
					var pos = parent.grid_position + direction
					
					if not is_valid_position(pos, parent):
						continue
						
					var node = MapNode.new()
					node.grid_position = pos
					node.depth = d + 1
					var chance = rng.randf()
					if d == depth - 1:
						node.type = MapNode.Type.BOSS
					elif d == depth / 2:
						node.type = MapNode.Type.CHEST
					elif chance < 0.4:
						node.type = MapNode.Type.COMBAT
					elif chance < 0.7:
						node.type = MapNode.Type.EVENT
					elif chance < 0.8:
						node.type = MapNode.Type.CHEST
					elif chance < 0.9 and node.depth > 2:
						node.type = MapNode.Type.ELITE
					else:
						node.type = MapNode.Type.SHOP
					
					nodes.append(node)
					map.append(node)
					parent.connections.append(pos)
					
					break
					
		deepest_nodes = nodes
	remove_dead_ends(depth)

func is_valid_position(pos: Vector2i, parent: MapNode) -> bool:
	if pos.length_squared() < parent.grid_position.length_squared():
			return false
	
	for node in map:
		if node.grid_position == pos:
			return false
		
		if node == parent:
			continue
		
		#var difference: Vector2i = pos - node.grid_position
		#
		#if difference in DIRECTIONS:
			#return false
			
	if would_intersect(parent, pos):
		return false
	
	return true

func segments_intersect(hs: Vector2i, he: Vector2i, vs: Vector2i, ve: Vector2i) -> bool:
	return (
		vs.x >= mini(hs.x, he.x)
		and vs.x <= maxi(hs.x, he.x)
		and hs.y >= mini(vs.y, ve.y)
		and hs.y <= maxi(vs.y, ve.y)
	)
	
func connections_intersect(
	s1: Vector2i,
	e1: Vector2i,
	s2: Vector2i,
	e2: Vector2i
	) -> bool:
	var corner1 = get_elbow_corner(s1, e1)
	var corner2 = get_elbow_corner(s2, e2)

	var first = [s1, corner1, e1]
	var second = [s2, corner2, e2]

	for i in range(2):
		for j in range(2):
			var a = first[i]
			var b = first[i + 1]
			var c = second[j]
			var d = second[j + 1]

			if a.y == b.y and c.x == d.x:
				if segments_intersect(a, b, c, d):
					return true

			elif a.x == b.x and c.y == d.y:
				if segments_intersect(c, d, a, b):
					return true

	return false
	
func would_intersect(parent: MapNode, pos: Vector2i) -> bool:
	for node in map:
		for connection in node.connections:
			if connection == parent.grid_position:
				continue
				
			if node.grid_position == parent.grid_position:
				continue
				
			if connection == pos:
				continue
				
			if connections_intersect(
				parent.grid_position,
				pos,
				node.grid_position,
				connection
			):
				return true
				
	return false

func get_elbow_corner(a: Vector2i, b: Vector2i) -> Vector2i:
	var difference = b - a

	if abs(difference.x) > abs(difference.y):
		return Vector2i(b.x, a.y)
	else:
		return Vector2i(a.x, b.y)

func remove_dead_ends(max_depth: int) -> void:
	var valid: Dictionary = {}

	for node in map:
		if node.depth == max_depth:
			valid[node.grid_position] = true

	for d in range(max_depth - 1, -1, -1):
		for node in map:
			if node.depth != d:
				continue

			for connection in node.connections:
				if valid.has(connection):
					valid[node.grid_position] = true
					break

	for node in map.duplicate():
		if not valid.has(node.grid_position):
			map.erase(node)
			continue

		for connection in node.connections.duplicate():
			if not valid.has(connection):
				node.connections.erase(connection)
