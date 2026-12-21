extends CanvasLayer

@onready var scroll_container := $ScrollContainer
var _drag_button: MouseButton = MOUSE_BUTTON_LEFT
var _hold_stop_time: float = 0.08
var _is_dragging: bool = false
var _still_timer: float = 0.0
var _horizontal_velocity = 0
var _vertical_velocity = 0

func _ready() -> void:
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER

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
