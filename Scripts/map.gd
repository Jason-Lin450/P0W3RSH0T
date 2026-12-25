extends CanvasLayer

@onready var scroll_container := $ScrollContainer
@onready var background := $ScrollContainer/Background
@onready var start := $ScrollContainer/Background/Start
@onready var map = $"..".map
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

	texture_rect.texture = preload("res://Assets/Enemies/EnemySprite.png")
	texture_rect.stretch_mode = TextureRect.STRETCH_SCALE
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.set_anchors_preset(Control.PRESET_CENTER)
	texture_rect.custom_minimum_size = Vector2(50, 50)
	texture_rect.size = Vector2(50, 50)

	texture_rect.position = start.position + start.size / 2 + Vector2(node.grid_position) * 100.0 - Vector2(25, 25)

func create_connection(from: MapNode, to: Vector2i):
	var line = Line2D.new()
	background.add_child(line)

	line.width = 4.0
	line.default_color = Color.from_hsv(randf(), 1.0, 1.0)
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
