class_name SpawnInfo

var time: float
var amount: int
var delay: float
var scenes: Array[PackedScene]
var positions: Array[Vector2]
var scene: PackedScene
var random_radius: float
var random_rect: Rect2
var position: Vector2
var offset_x: float
var offset_y: float
var radius: float
var angle: float
var offset_radius: float
var offset_angle: float
var reflect_x: bool
var reflect_y: bool
var mirror: bool

func _init(data: Dictionary):
	time = data["time"]
	amount = data.get("amount", 1)
	delay = data.get("delay", 0.0)

	scenes = data.get("scenes", [] as Array[PackedScene])
	positions = data.get("positions", [] as Array[Vector2])

	scene = data.get("scene", null)

	position = data.get("position", Vector2.ZERO)
	offset_x = data.get("offset_x", 0.0)
	offset_y = data.get("offset_y", 0.0)

	radius = data.get("radius", 0.0)
	angle = data.get("angle", 0.0)
	offset_radius = data.get("offset_radius", 0.0)
	offset_angle = data.get("offset_angle", 0.0)

	random_radius = data.get("random_radius", 0.0)
	random_rect = data.get("random_rect", Rect2())

	reflect_x = data.get("reflect_x", false)
	reflect_y = data.get("reflect_y", false)
	mirror = data.get("mirror", false)
