extends Area2D

signal repaired(terminal: Area2D)

const SERVER_SHEET_PATH: String = "res://assets/level_2/processed/servers_sheet.png"
const FRAME_SIZE: Vector2 = Vector2(192.0, 512.0)

@export var terminal_name: String = "Servidor"
@export var repair_duration: float = 2.5

var is_repaired: bool = false
var player_in_range: bool = false
var repair_progress: float = 0.0
var server_sprite: Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	server_sprite = Sprite2D.new()
	server_sprite.name = "ServerAnimatedFrame"
	server_sprite.texture = _make_server_frame(0)
	server_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	server_sprite.scale = Vector2(0.15, 0.15)
	server_sprite.position = Vector2(0.0, -18.0)
	add_child(server_sprite)
	queue_redraw()

func _make_server_frame(frame_index: int) -> AtlasTexture:
	var atlas_frame: AtlasTexture = AtlasTexture.new()
	atlas_frame.atlas = load(SERVER_SHEET_PATH) as Texture2D
	var bounded_frame: int = clampi(frame_index, 0, 7)
	atlas_frame.region = Rect2(Vector2(float(bounded_frame) * FRAME_SIZE.x, 0.0), FRAME_SIZE)
	return atlas_frame

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false

func advance_repair(delta: float, speed_multiplier: float) -> void:
	if is_repaired or not player_in_range:
		return
	repair_progress += delta * speed_multiplier
	var repair_frame: int = mini(3 + int((repair_progress / repair_duration) * 3.0), 5)
	server_sprite.texture = _make_server_frame(repair_frame)
	queue_redraw()
	if repair_progress >= repair_duration:
		is_repaired = true
		server_sprite.texture = _make_server_frame(6)
		repaired.emit(self)
		queue_redraw()

func prompt() -> String:
	if is_repaired or not player_in_range:
		return ""
	return "MANTÉN E · %s · %d%%" % [terminal_name, int((repair_progress / repair_duration) * 100.0)]

func _draw() -> void:
	if not is_repaired and repair_progress > 0.0:
		var progress_width: float = 42.0 * clampf(repair_progress / repair_duration, 0.0, 1.0)
		draw_rect(Rect2(-21.0, -77.0, 42.0, 5.0), Color("#172638"))
		draw_rect(Rect2(-21.0, -77.0, progress_width, 5.0), Color("#71f2a1"))
