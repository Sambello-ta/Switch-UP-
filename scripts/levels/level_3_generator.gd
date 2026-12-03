extends Area2D

signal repaired

const GENERATOR_TEXTURE: String = "res://assets/nivel3/generadores/panel_generador.png"

@export var repair_duration: float = 3.0

var player_in_range: bool = false
var is_repaired: bool = false
var repair_progress: float = 0.0
var machine_sprite: Sprite2D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var sensor: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 78.0
	sensor.shape = circle
	add_child(sensor)
	machine_sprite = Sprite2D.new()
	machine_sprite.texture = load(GENERATOR_TEXTURE) as Texture2D
	machine_sprite.scale = Vector2(0.58, 0.58)
	machine_sprite.position = Vector2(0.0, -39.0)
	machine_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(machine_sprite)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_update_color()

func advance_repair(delta: float, speed_multiplier: float) -> void:
	if is_repaired or not player_in_range:
		return
	repair_progress = minf(repair_progress + delta * speed_multiplier, repair_duration)
	queue_redraw()
	if repair_progress >= repair_duration:
		is_repaired = true
		_update_color()
		repaired.emit()
		queue_redraw()

func prompt(has_fuse: bool, is_technician: bool) -> String:
	if is_repaired or not player_in_range:
		return ""
	if not has_fuse:
		return "Falta el fusible: busca un acceso de ventilación estrecho"
	if not is_technician:
		return "Necesitas utilizar al técnico para reparar el generador"
	return "MANTÉN E · REPARAR GENERADOR · %d%%" % int(repair_progress / repair_duration * 100.0)

func _update_color() -> void:
	if machine_sprite == null:
		return
	machine_sprite.modulate = Color("#77ff9c") if is_repaired else Color("#ff727c")

func _draw() -> void:
	if not is_repaired and repair_progress > 0.0:
		draw_rect(Rect2(-27.0, -116.0, 54.0, 6.0), Color("#182639"))
		draw_rect(Rect2(-27.0, -116.0, 54.0 * repair_progress / repair_duration, 6.0), Color("#7eff9b"))

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
