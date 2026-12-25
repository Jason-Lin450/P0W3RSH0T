extends Node

@onready var levels = [
	[
		SpawnInfo.new({
			"time": 0.1,
			"scene": preload("res://Scenes/Enemies/enemy_1.tscn"),
			"position": Vector2(780, 360)
		}),
		#SpawnInfo.new({
			#"time": 5,
			#"scene": preload("res://Scenes/Enemies/enemy_1.tscn"),
			#"position": Vector2(960, 540),
			#"reflect_x": true,
			#"reflect_y": true
		#}),
		#SpawnInfo.new({
			#"time": 7,
			#"amount": 4,
			#"delay": 0.1,
			#"scene": preload("res://Scenes/Enemies/enemy_1.tscn"),
			#"position": Vector2(960, 540),
			#"offset_y": -120
		#}),
		#SpawnInfo.new({
			#"time": 9,
			#"amount": 3,
			#"delay": 0.5,
			#"scene": preload("res://Scenes/Enemies/enemy_2.tscn"),
			#"position": Vector2(640, 360),
			#"random_radius": 100
		#})
	] as Array[SpawnInfo]]
