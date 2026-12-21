extends CanvasLayer

@onready var player := get_tree().get_first_node_in_group("player")
@onready var player_health_bar := $PlayerHealthBar
@onready var player_health := $PlayerHealthBar/PlayerHealth
@onready var enemy_health_bar := $EnemyHealthBar
@onready var enemy_health := $EnemyHealthBar/EnemyHealth
@onready var power_icon := $PowerIcon
@onready var map_icon := $MapIcon
@onready var mods_icon := $ModsIcon
@onready var black_screen := $BlackScreen
var current_enemy: CharacterBody2D = null

func _ready() -> void:
	player_health_bar.value = player.health * 100 / player.max_health
	player_health.text = str(player_health_bar.value)
	black_screen.modulate.a = 0
	black_screen.visible = true

func fade_to_black(duration: float = 1.0):
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	tween.tween_property(black_screen, "modulate:a", 1.0, duration)

func fade_from_black(duration: float = 1.0):
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	tween.tween_property(black_screen, "modulate:a", 0, duration)

func _process(delta: float) -> void:
	player_health_bar.value = player.health
	player_health.text = str(int(round(player_health_bar.value * 100)) / 100.0)
	if !is_instance_valid(current_enemy) or current_enemy.health <= 0:
		enemy_health_bar.hide()
		enemy_health.hide()
	else:
		enemy_health_bar.show()
		enemy_health.show()
		enemy_health.text = str(int(round(current_enemy.health * 100)) / 100.0)
		enemy_health_bar.value = (current_enemy.health * 1.0/current_enemy.maxhealth) * 100
