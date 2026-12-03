extends CharacterBody2D

signal player_damaged(player: Node2D)

@export_file("*.png") var sprite_sheet_path: String = "res://assets/nivel4/enemigos/robot_industrial.png"
@export var patrol_distance: float = 145.0
@export var patrol_speed: float = 55.0
@export_range(1, 4) var max_health: int = 2
@export var frame_columns: int = 6
@export var frame_rows: int = 5
@export var sprite_scale: float = 0.38
@export var flying: bool = false

var start_x: float = 0.0
var direction: float = -1.0
var elapsed: float = 0.0
var damage_cooldown: float = 0.0
var combat: StompableEnemy
var sprite: AnimatedSprite2D

func _ready() -> void:
	start_x = position.x
	collision_layer = 4
	collision_mask = 9
	var capsule: CapsuleShape2D = CapsuleShape2D.new()
	capsule.radius = 18.0
	capsule.height = 46.0
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = capsule
	add_child(collider)
	sprite = AnimatedSprite2D.new()
	sprite.name = "IndustrialRobotAnimation"
	sprite.sprite_frames = _make_animations()
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	combat = StompableEnemy.new()
	combat.configure(self, sprite, max_health, 385.0)
	sprite.play(&"walk")
	var area: Area2D = Area2D.new()
	area.name = "ContactDamageArea"
	area.collision_layer = 0
	area.collision_mask = 1
	var area_shape: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 27.0
	area_shape.shape = circle
	area.add_child(area_shape)
	area.body_entered.connect(_on_contact_entered)
	add_child(area)

func _make_animations() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	var sheet: Texture2D = load(sprite_sheet_path) as Texture2D
	if sheet == null:
		return frames
	var names: Array[StringName] = [&"idle", &"walk", &"attack", &"hurt", &"death"]
	var sheet_width: float = float(sheet.get_width())
	var sheet_height: float = float(sheet.get_height())
	for row: int in range(mini(frame_rows, names.size())):
		var animation: StringName = names[row]
		frames.add_animation(animation)
		frames.set_animation_speed(animation, 7.0 if row < 3 else 8.0)
		frames.set_animation_loop(animation, row != 4)
		var top: float = floorf(float(row) * sheet_height / float(frame_rows))
		var bottom: float = floorf(float(row + 1) * sheet_height / float(frame_rows))
		for column: int in range(frame_columns):
			var left: float = floorf(float(column) * sheet_width / float(frame_columns))
			var right: float = floorf(float(column + 1) * sheet_width / float(frame_columns))
			var frame: AtlasTexture = AtlasTexture.new()
			frame.atlas = sheet
			frame.region = Rect2(left, top, right - left, bottom - top)
			frames.add_frame(animation, frame)
	return frames

func _physics_process(delta: float) -> void:
	if combat != null and not combat.tick(delta, &"walk"):
		return
	if combat == null or not combat.alive:
		return
	elapsed += delta
	damage_cooldown = maxf(damage_cooldown - delta, 0.0)
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player != null and absf(player.global_position.x - global_position.x) < 210.0 and absf(player.global_position.y - global_position.y) < 70.0:
		direction = signf(player.global_position.x - global_position.x)
	else:
		direction = -1.0 if sin(elapsed * 0.7) < 0.0 else 1.0
	velocity.x = direction * patrol_speed
	if flying:
		velocity.y = sin(elapsed * 2.2) * 22.0
	else:
		if not is_on_floor():
			velocity.y += 1100.0 * delta
		else:
			velocity.y = 0.0
	move_and_slide()
	sprite.flip_h = direction < 0.0

func receive_player_contact(player: CharacterBody2D, _previous_bottom: float) -> bool:
	if combat == null:
		return false
	return combat.apply_contact(player, float(player.get_meta("descent_velocity", player.velocity.y)) > 0.0, velocity.y)

func take_stomp_damage(amount: int = 1) -> void:
	if combat != null:
		combat.damage(amount)

func _on_contact_entered(body: Node2D) -> void:
	if body.is_in_group("player") and damage_cooldown <= 0.0 and body is CharacterBody2D:
		damage_cooldown = 0.8
		var stomped: bool = combat.apply_contact(body as CharacterBody2D, true, velocity.y, false)
		if not stomped:
			player_damaged.emit(body)

func _exit_tree() -> void:
	if combat != null:
		combat.dispose()
