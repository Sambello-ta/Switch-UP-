extends StaticBody2D

signal moved_enough

@export var push_distance_required: float = 100.0
@export var push_speed: float = 110.0

var start_x: float = 0.0
var has_moved_enough: bool = false
var push_area: Area2D

func _ready() -> void:
	start_x = position.x
	collision_layer = 1
	collision_mask = 0
	var collider: CollisionShape2D = CollisionShape2D.new()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = Vector2(48.0, 90.0)
	collider.shape = rectangle
	add_child(collider)
	var cargo_sprite: Sprite2D = Sprite2D.new()
	cargo_sprite.name = "IndustrialCabinetSprite"
	cargo_sprite.texture = load("res://assets/nivel3/generadores/gabinete_industrial.png") as Texture2D
	cargo_sprite.position = Vector2.ZERO
	cargo_sprite.scale = Vector2(0.36, 0.36)
	cargo_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(cargo_sprite)
	push_area = Area2D.new()
	push_area.collision_layer = 0
	push_area.collision_mask = 1
	var push_sensor: CollisionShape2D = CollisionShape2D.new()
	var push_rectangle: RectangleShape2D = RectangleShape2D.new()
	push_rectangle.size = Vector2(112.0, 86.0)
	push_sensor.shape = push_rectangle
	push_area.add_child(push_sensor)
	add_child(push_area)

func _physics_process(delta: float) -> void:
	for body: Node2D in push_area.get_overlapping_bodies():
		if not body.is_in_group("player"):
			continue
		var is_technician: bool = body.has_method("has_ability") and bool(body.call("has_ability", &"push_heavy_objects"))
		var horizontal: float = 0.0
		if Input.is_action_pressed(&"swup_move_left"):
			horizontal -= 1.0
		if Input.is_action_pressed(&"swup_move_right"):
			horizontal += 1.0
		var towards_crate: float = signf(global_position.x - body.global_position.x)
		if absf(horizontal) > 0.1 and signf(horizontal) == towards_crate:
			# El técnico la desplaza con facilidad; los otros personajes pueden liberarse lentamente si se quedan bloqueados.
			var speed_multiplier: float = 1.0 if is_technician else 0.55
			position.x += horizontal * push_speed * speed_multiplier * delta
			if not has_moved_enough and absf(position.x - start_x) >= push_distance_required:
				has_moved_enough = true
				moved_enough.emit()
		break
