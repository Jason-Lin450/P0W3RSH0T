extends CanvasLayer

@onready var Player := get_tree().get_first_node_in_group("player")
@onready var PlayerHealthBar := $PlayerHealthBar
@onready var PlayerHealth := $PlayerHealthBar/PlayerHealth
@onready var EnemyHealthBar := $EnemyHealthBar
@onready var EnemyHealth := $EnemyHealthBar/EnemyHealth
@onready var PowerIcon := $PowerIcon
@onready var MapIcon := $MapIcon
@onready var ModsIcon := $ModsIcon
@onready var BlackScreen := $BlackScreen
var current_enemy: CharacterBody2D = null

func _ready() -> void:
	PlayerHealthBar.value = Player.health * 100 / Player.max_health
	PlayerHealth.text = str(PlayerHealthBar.value)
	BlackScreen.modulate.a = 0
	BlackScreen.visible = true

func fade_to_black(duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(BlackScreen, "modulate:a", 1.0, duration)

func fade_from_black(duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(BlackScreen, "modulate:a", 0, duration)

func _process(delta: float) -> void:
	PlayerHealthBar.value = Player.health
	PlayerHealth.text = str(int(round(PlayerHealthBar.value * 100)) / 100.0)
	if !is_instance_valid(current_enemy) or current_enemy.health <= 0:
		EnemyHealthBar.hide()
		EnemyHealth.hide()
	else:
		EnemyHealthBar.show()
		EnemyHealth.show()
		EnemyHealth.text = str(int(round(current_enemy.health * 100)) / 100.0)
		EnemyHealthBar.value = (current_enemy.health * 1.0/current_enemy.maxhealth) * 100
