extends Area2D

signal player_damaged(player: Node2D)

enum HazardState { INACTIVE, WARNING, ACTIVE }

@export var hazard_size: Vector2 = Vector2(228.0, 46.0)
@export var phase_inactive: float = 2.0
@export var phase_warning: float = 0.9
@export var phase_active: float = 1.2
@export_range(0, 3) var sheet_row: int = 0
@export var sprite_scale: Vector2 = Vector2(1.2, 0.38)

const ELECTRIC_FRAME_ROOT: String = "res://assets/nivel3/peligros/electricidad/"
const ROW_NAMES: Array[String] = ["barrera_horizontal_superior", "barrera_horizontal_inferior", "barrera_vertical", "plataforma_electrificada"]

var state: HazardState = HazardState.INACTIVE
var phase_timer: float = 2.0
var visual: Sprite2D
var collision_shape: CollisionShape2D
var frame_textures: Array[Texture2D] = []
var hit_this_cycle: Dictionary = {}
var visual_timer: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = hazard_size
	collision_shape = CollisionShape2D.new()
	collision_shape.shape = rectangle
	add_child(collision_shape)
	visual = Sprite2D.new()
	visual.name = "ElectricalSprite"
	visual.scale = sprite_scale
	visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(visual)
	var row_name: String = ROW_NAMES[clampi(sheet_row, 0, ROW_NAMES.size() - 1)]
	for frame_index: int in range(8):
		var frame_path: String = ELECTRIC_FRAME_ROOT + "electricidad_%s_%02d.png" % [row_name, frame_index + 1]
		frame_textures.append(load(frame_path) as Texture2D)
	_update_visual()

func _physics_process(delta: float) -> void:
	phase_timer -= delta
	visual_timer += delta
	if phase_timer <= 0.0:
		_advance_state()
	if state == HazardState.WARNING:
		var warning_frame: int = 1 + (int(visual_timer * 7.0) % 2)
		_set_frame(warning_frame)
	elif state == HazardState.ACTIVE:
		_set_frame(3 + (int(visual_timer * 12.0) % 4))
		_damage_overlapping_players()

func _advance_state() -> void:
	match state:
		HazardState.INACTIVE:
			state = HazardState.WARNING
			phase_timer = phase_warning
			visual_timer = 0.0
			_update_visual()
		HazardState.WARNING:
			state = HazardState.ACTIVE
			phase_timer = phase_active
			visual_timer = 0.0
			hit_this_cycle.clear()
			_update_visual()
		HazardState.ACTIVE:
			state = HazardState.INACTIVE
			phase_timer = phase_inactive
			visual_timer = 0.0
			hit_this_cycle.clear()
			_update_visual()

func _update_visual() -> void:
	if state == HazardState.INACTIVE:
		_set_frame(0)
		visual.modulate = Color(0.78, 0.9, 1.0, 0.82)
	elif state == HazardState.WARNING:
		_set_frame(1)
		visual.modulate = Color.WHITE
	else:
		_set_frame(4)
		visual.modulate = Color.WHITE

func _set_frame(frame_index: int) -> void:
	var bounded_index: int = clampi(frame_index, 0, frame_textures.size() - 1)
	visual.texture = frame_textures[bounded_index]

func _damage_overlapping_players() -> void:
	for body: Node2D in get_overlapping_bodies():
		if not body.is_in_group("player"):
			continue
		var instance_id: int = body.get_instance_id()
		if hit_this_cycle.has(instance_id):
			continue
		hit_this_cycle[instance_id] = true
		player_damaged.emit(body)

func is_active() -> bool:
	return state == HazardState.ACTIVE

