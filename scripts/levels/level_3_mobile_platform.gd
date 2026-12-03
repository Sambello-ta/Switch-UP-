extends AnimatableBody2D

@export var start_position: Vector2 = Vector2.ZERO
@export var end_position: Vector2 = Vector2(130.0, -100.0)
@export var travel_time: float = 2.4
@export var platform_size: Vector2 = Vector2(190.0, 16.0)

var is_active: bool = false

func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	sync_to_physics = true
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = platform_size
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = rectangle
	collider.one_way_collision = true
	add_child(collider)
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = load("res://assets/nivel3/plataformas/pasarela_metalica.png") as Texture2D
	sprite.scale = Vector2(0.34, 0.38)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	sprite.modulate = Color("#f2c46f")

func activate() -> void:
	if is_active:
		return
	is_active = true
	var sprite: Sprite2D = get_child(1) as Sprite2D
	if sprite != null:
		sprite.modulate = Color.WHITE
	var tween: Tween = create_tween().set_loops()
	tween.tween_property(self, "position", start_position + end_position, travel_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", start_position, travel_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
