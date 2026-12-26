extends CanvasLayer

@onready var scroll_container := $ScrollContainer
@onready var background := $ScrollContainer/Background
@onready var start := $ScrollContainer/Background/Start
@onready var level = $".."
@onready var map = level.map
@onready var current_map_node = level.current_map_node
var _drag_button: MouseButton = MOUSE_BUTTON_LEFT
var _hold_stop_time: float = 0.08
var _is_dragging: bool = false
var _still_timer: float = 0.0
var _horizontal_velocity = 0
var _vertical_velocity = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll_container.scroll_horizontal = start.position.x + start.size.x / 2 - 640
	scroll_container.scroll_vertical = start.position.y + start.size.y / 2 - 360
	for map_node in map:
		for connection in map_node.connections:
			create_connection(map_node, connection)

	for map_node in map:
		create_map_node(map_node)

func _process(delta: float) -> void:
	if _is_dragging:
		_still_timer += delta
		if _still_timer >= _hold_stop_time:
			_horizontal_velocity = 0
			_vertical_velocity = 0
	else:
			scroll_container.scroll_horizontal -= _horizontal_velocity
			scroll_container.scroll_vertical -= _vertical_velocity
			_horizontal_velocity *= 0.9
			_vertical_velocity *= 0.9
			if abs(_horizontal_velocity) <= 1.0:
				_horizontal_velocity = 0
			if abs(_vertical_velocity) <= 1.0:
				_vertical_velocity = 0

func _on_scroll_container_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == _drag_button:
		_is_dragging = event.pressed
		if _is_dragging:
			_still_timer = 0.0
			_horizontal_velocity = 0
			_vertical_velocity = 0
	elif event is InputEventMouseMotion and _is_dragging:
		_still_timer = 0.0
		scroll_container.scroll_horizontal -= int(event.relative.x)
		scroll_container.scroll_vertical -= int(event.relative.y)
		_horizontal_velocity = int(event.relative.x)
		_vertical_velocity = int(event.relative.y)

func create_map_node(node: MapNode):
	var texture_rect = TextureRect.new()

	background.add_child(texture_rect)

	if node.type == MapNode.Type.COMBAT:
		texture_rect.texture = preload("res://Assets/Enemies/EnemySprite.png")
	elif node.type == MapNode.Type.EVENT:
		texture_rect.texture = preload("res://Assets/PlayerSprite.png")
	elif node.type == MapNode.Type.CHEST:
		texture_rect.texture = preload("res://Assets/SubProjectileSprite.png")
	elif node.type == MapNode.Type.ELITE:
		texture_rect.texture = preload("res://Assets/Enemies/Enemy2Sprite.png")
	elif node.type == MapNode.Type.SHOP:
		texture_rect.texture = preload("res://Assets/ProjectileSprite.png")
	else:
		texture_rect.texture = preload("res://Assets/Enemies/Enemy3Sprite.png")
	texture_rect.stretch_mode = TextureRect.STRETCH_SCALE
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.set_anchors_preset(Control.PRESET_CENTER)
	texture_rect.custom_minimum_size = Vector2(50, 50)
	texture_rect.size = Vector2(50, 50)

	texture_rect.position = start.position + start.size / 2 + Vector2(node.grid_position) * 100.0 - Vector2(25, 25)
	if current_map_node == node or node.grid_position in current_map_node.connections:
		texture_rect.z_index = 1

func create_connection(from: MapNode, to: Vector2i):
	var line = Line2D.new()
	background.add_child(line)

	line.width = 4.0
	if (current_map_node == from):
		line.default_color = Color.YELLOW
		line.z_index = 1
	else:
		line.default_color = Color.WHITE
	line.joint_mode = Line2D.LINE_JOINT_SHARP

	var start_pos = start.position + start.size / 2

	var from_pos = start_pos + Vector2(from.grid_position) * 100.0
	var to_pos = start_pos + Vector2(to) * 100.0

	var difference = to_pos - from_pos
	var corner: Vector2

	if abs(difference.x) > abs(difference.y):
		corner = Vector2(to_pos.x, from_pos.y)
	else:
		corner = Vector2(from_pos.x, to_pos.y)

	line.add_point(from_pos)
	line.add_point(corner)
	line.add_point(to_pos)

	add_arrow(line.points[-1], line.points[-2], line.default_color)
	add_arrow(line.points[-2], line.points[-3], line.default_color)

func add_arrow(p1: Vector2, p2: Vector2, c: Color):
	var end = p1
	var start_pos = p2

	var direction = (end - start_pos).normalized()

	var arrow = Polygon2D.new()
	arrow.polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(-15, -9),
		Vector2(-15, 9)
	])

	background.add_child(arrow)

	arrow.position = (start_pos + end) / 2
	arrow.rotation = direction.angle()
	arrow.color = c
