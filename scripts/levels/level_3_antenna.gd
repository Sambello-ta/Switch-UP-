extends Area2D

signal activated(antenna_index: int)

const FRAME_PATHS: Array[Array] = [
	["res://assets/nivel3/antenas/antena_frontal_desactivada.png", "res://assets/nivel3/antenas/antena_frontal_configurando.png", "res://assets/nivel3/antenas/antena_frontal_activada.png"],
	["res://assets/nivel3/antenas/antena_perspectiva_desactivada.png", "res://assets/nivel3/antenas/antena_perspectiva_configurando.png", "res://assets/nivel3/antenas/antena_perspectiva_activada.png"]
]

@export var antenna_index: int = 0
@export var antenna_name: String = "Antena"
@export_range(0, 1) var view_row: int = 0

var state: int = 0
var player_in_range: bool = false
var sprite: Sprite2D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var sensor: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 74.0
	sensor.shape = circle
	add_child(sensor)
	sprite = Sprite2D.new()
	sprite.name = "AntennaStatus"
	sprite.scale = Vector2(0.2, 0.2)
	sprite.position = Vector2(0.0, -37.0)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	_update_texture()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _update_texture() -> void:
	var row: int = clampi(view_row, 0, 1)
	var state_index: int = clampi(state, 0, 2)
	sprite.texture = load(str(FRAME_PATHS[row][state_index])) as Texture2D

func set_configuring() -> void:
	if state == 0:
		state = 1
		_update_texture()

func set_idle() -> void:
	if state != 2:
		state = 0
		_update_texture()

func activate() -> void:
	if state == 2:
		return
	state = 2
	_update_texture()
	activated.emit(antenna_index)

func prompt() -> String:
	if state == 2 or not player_in_range:
		return ""
	return "E · CONFIGURAR %s" % antenna_name.to_upper()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
