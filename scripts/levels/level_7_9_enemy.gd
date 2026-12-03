extends Area2D

## Small, reusable enemy for the original Nivel 1 trash and retro-PC sprite sheets.
@export_file("*.png") var sprite_sheet_path: String = "res://assets/level_7_9/processed/trash_monster_frames.png"
@export_range(0, 5) var attack_row: int = 3
@export_range(1, 5) var max_health: int = 2
@export_range(0.2, 0.8, 0.01) var sprite_scale: float = 0.36
@export_range(0.0, 160.0, 1.0) var patrol_distance: float = 52.0
@export_range(0.2, 2.0, 0.05) var patrol_speed: float = 0.85

signal defeated

const FRAME_SIZE: Vector2 = Vector2(256.0, 256.0)
const ANIMATION_ROWS: Dictionary = {"idle": 0, "move": 1, "hurt": 4, "destroy": 5}
const ANIMATION_FPS: float = 8.0

var animated_sprite: AnimatedSprite2D
var origin_x: float = 0.0
var elapsed: float = 0.0
var damage_cooldown: float = 0.0
var attack_time: float = 0.0
var combat: StompableEnemy

func _ready() -> void:
	origin_x = position.x
	animated_sprite = AnimatedSprite2D.new()
	animated_sprite.name = "MonsterAnimation"
	animated_sprite.sprite_frames = _build_frames()
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	animated_sprite.scale = Vector2.ONE * sprite_scale
	add_child(animated_sprite)
	combat = StompableEnemy.new()
	combat.configure(self, animated_sprite, max_health, 350.0)
	combat.defeated.connect(func() -> void: defeated.emit())
	var sensor: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 26.0
	sensor.shape = circle
	add_child(sensor)
	collision_layer = 4
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	animated_sprite.play(&"move")

func _build_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	var sheet: Texture2D = load(sprite_sheet_path) as Texture2D
	if sheet == null:
		push_error("No se pudo cargar la hoja del enemigo: " + sprite_sheet_path)
		return frames
	var rows: Dictionary = ANIMATION_ROWS.duplicate()
	rows["attack"] = attack_row
	for animation_variant: Variant in rows.keys():
		var animation: StringName = StringName(str(animation_variant))
		var row: int = int(rows[animation_variant])
		frames.add_animation(animation)
		frames.set_animation_speed(animation, ANIMATION_FPS)
		frames.set_animation_loop(animation, animation != &"destroy")
		for column: int in range(7):
			var frame: AtlasTexture = AtlasTexture.new()
			frame.atlas = sheet
			frame.region = Rect2(Vector2(float(column) * FRAME_SIZE.x, float(row) * FRAME_SIZE.y), FRAME_SIZE)
			frames.add_frame(animation, frame)
	return frames

func _process(delta: float) -> void:
	if combat == null or not combat.tick(delta, &"move") or not combat.alive:
		return
	if combat.hurt_timer > 0.0:
		return
	elapsed += delta
	damage_cooldown = maxf(damage_cooldown - delta, 0.0)
	attack_time = maxf(attack_time - delta, 0.0)
	position.x = origin_x + sin(elapsed * patrol_speed) * patrol_distance
	if attack_time <= 0.0 and animated_sprite.animation == &"attack":
		animated_sprite.play(&"move")
	elif attack_time <= 0.0 and fmod(elapsed, 3.2) < delta:
		attack_time = 0.72
		animated_sprite.play(&"attack")

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or damage_cooldown > 0.0 or combat == null or not combat.alive:
		return
	damage_cooldown = 1.0
	if body is CharacterBody2D:
		combat.apply_contact(body as CharacterBody2D, true)

func receive_player_contact(player: CharacterBody2D, _previous_bottom: float) -> bool:
	if combat == null:
		return false
	return combat.apply_contact(player, float(player.get_meta("descent_velocity", player.velocity.y)) > 0.0)

func take_stomp_damage(amount: int = 1) -> void:
	if combat != null:
		combat.damage(amount)

func get_health() -> int:
	return combat.health if combat != null else max_health

func get_max_health() -> int:
	return max_health

func _exit_tree() -> void:
	if combat != null:
		combat.dispose()
