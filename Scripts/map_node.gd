class_name MapNode
extends Resource

enum Type {
	COMBAT,
	ELITE,
	SHOP,
	EVENT,
	BOSS
}

var type: Type
var depth: int = 0
var grid_position: Vector2i
var connections: Array[Vector2i]
