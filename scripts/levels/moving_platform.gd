extends AnimatableBody2D

@export_file("*.png") var texture_path: String = "res://assets/level_7_9/processed/Plataformas Nivel 8.png"
@export var platform_size: Vector2 = Vector2(226.0, 14.0)
@export var travel_offset: Vector2 = Vector2(28.0, -74.0)
@export_range(0.5, 8.0, 0.1) var travel_period: float = 3.4
@export var art_scale: float = 0.11

var origin: Vector2 = Vector2.ZERO
var elapsed: float = 0.0

func _ready() -> void:
	origin = position
	collision_layer = 8
	collision_mask = 0
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.name = "OneWayTop"
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = platform_size
	collision.shape = rectangle
	collision.one_way_collision = true
	collision.position.y = 11.0
	add_child(collision)
	var visual: Sprite2D = Sprite2D.new()
	visual.name = "IndustrialPlatform"
	visual.texture = load(texture_path) as Texture2D
	visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visual.scale = Vector2.ONE * art_scale
	visual.z_index = -7
	add_child(visual)

func _physics_process(delta: float) -> void:
	elapsed += delta
	var phase: float = fposmod(elapsed / travel_period, 2.0)
	var progress: float = phase if phase <= 1.0 else 2.0 - phase
	var eased_progress: float = progress * progress * (3.0 - 2.0 * progress)
	position = origin + travel_offset * eased_progress
