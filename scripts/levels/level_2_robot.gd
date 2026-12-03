extends Area2D

@export_file("*.png") var sprite_sheet_path: String
@export_range(0, 3) var locomotion_row: int = 0
@export var patrol_distance: float = 95.0
@export var patrol_speed: float = 1.0
@export var sprite_scale: float = 0.38
@export_range(1, 4) var max_health: int = 1

var animated_sprite: AnimatedSprite2D
var origin_x: float = 0.0
var elapsed: float = 0.0
var attack_cooldown: float = 0.0
var attack_animation_time: float = 0.0
var damage_cooldown: float = 0.0
var combat: StompableEnemy

func _ready() -> void:
	origin_x = position.x
	animated_sprite = AnimatedSprite2D.new()
	animated_sprite.name = "RobotAnimation"
	animated_sprite.sprite_frames = _build_frames()
	animated_sprite.scale = Vector2(sprite_scale, sprite_scale)
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(animated_sprite)
	combat = StompableEnemy.new()
	combat.configure(self, animated_sprite, max_health, 345.0)
	var sensor: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 25.0
	sensor.shape = circle
	add_child(sensor)
	collision_layer = 4
	collision_mask = 9
	body_entered.connect(_on_body_entered)
	animated_sprite.play("move")

func _exit_tree() -> void:
	if combat != null:
		combat.dispose()

func _build_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	var sheet: Texture2D = load(sprite_sheet_path) as Texture2D
	if sheet == null:
		return frames
	var animation_names: Array[StringName] = [&"move", &"attack", &"hurt", &"destroy"]
	for row: int in range(4):
		var animation: StringName = animation_names[row]
		frames.add_animation(animation)
		frames.set_animation_speed(animation, 8.0 if row < 2 else 6.0)
		frames.set_animation_loop(animation, row != 3)
		for column: int in range(6):
			var frame: AtlasTexture = AtlasTexture.new()
			frame.atlas = sheet
			frame.region = Rect2(float(column * 256), float(row * 256), 256.0, 256.0)
			frames.add_frame(animation, frame)
	return frames

func _process(delta: float) -> void:
	if combat != null and not combat.tick(delta, &"move"):
		return
	if combat != null and not combat.alive:
		return
	if combat != null and combat.hurt_timer > 0.0:
		return
	elapsed += delta
	attack_cooldown = maxf(attack_cooldown - delta, 0.0)
	attack_animation_time = maxf(attack_animation_time - delta, 0.0)
	damage_cooldown = maxf(damage_cooldown - delta, 0.0)
	position.x = origin_x + sin(elapsed * patrol_speed) * patrol_distance
	if attack_cooldown <= 0.0:
		attack_cooldown = 4.0
		attack_animation_time = 0.65
		animated_sprite.play("attack")
	elif attack_animation_time <= 0.0 and animated_sprite.animation == &"attack":
		animated_sprite.play("move")

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or damage_cooldown > 0.0 or combat == null or not combat.alive:
		return
	damage_cooldown = 1.0
	if body is CharacterBody2D:
		combat.apply_contact(body as CharacterBody2D, true, 0.0)

func receive_player_contact(player: CharacterBody2D, _previous_bottom: float) -> bool:
	if combat == null:
		return false
	return combat.apply_contact(player, float(player.get_meta("descent_velocity", player.velocity.y)) > 0.0, 0.0)

func take_stomp_damage(amount: int = 1) -> void:
	if combat != null:
		combat.damage(amount)
