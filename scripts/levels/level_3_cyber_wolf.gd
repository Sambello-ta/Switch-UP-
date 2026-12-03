extends CharacterBody2D

signal player_damaged(player: Node2D)

const WOLF_DIR: String = "res://assets/nivel3/enemigos/lobo_robotico/"
const ROW_NAMES: Array[String] = ["reposo", "caminar", "correr", "alerta", "ataque_reservado", "dano_reservado", "destruccion_reservada"]
const ROW_COUNTS: Array[int] = [6, 8, 8, 5, 6, 5, 6]
const ROW_STARTS: Array[int] = [0, 146, 293, 439, 585, 731, 878]
const ROW_ENDS: Array[int] = [146, 293, 439, 585, 731, 878, 1024]

@export var patrol_distance: float = 125.0
@export var patrol_speed: float = 66.0
@export var chase_speed: float = 125.0
@export var detect_distance: float = 255.0
@export var sprite_scale: float = 0.43
@export var gravity: float = 1000.0
@export_range(1, 4) var max_health: int = 2

var start_x: float = 0.0
var direction: float = -1.0
var elapsed: float = 0.0
var damage_cooldown: float = 0.0
var alert_timer: float = 0.0
var was_chasing: bool = false
var animated_sprite: AnimatedSprite2D
var floor_ahead: RayCast2D
var wall_ahead: RayCast2D
var combat: StompableEnemy

func _ready() -> void:
	start_x = position.x
	collision_layer = 4
	collision_mask = 9
	var capsule: CapsuleShape2D = CapsuleShape2D.new()
	capsule.radius = 15.0
	capsule.height = 40.0
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = capsule
	add_child(collider)
	floor_ahead = RayCast2D.new()
	floor_ahead.position = Vector2(17.0, 4.0)
	floor_ahead.target_position = Vector2(0.0, 40.0)
	floor_ahead.collision_mask = 9
	floor_ahead.enabled = true
	add_child(floor_ahead)
	wall_ahead = RayCast2D.new()
	wall_ahead.position = Vector2(0.0, -4.0)
	wall_ahead.target_position = Vector2(12.0, 0.0)
	wall_ahead.collision_mask = 9
	wall_ahead.enabled = true
	add_child(wall_ahead)
	animated_sprite = AnimatedSprite2D.new()
	animated_sprite.sprite_frames = _make_animations()
	animated_sprite.scale = Vector2(sprite_scale, sprite_scale)
	animated_sprite.position = Vector2(0.0, -4.0)
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(animated_sprite)
	combat = StompableEnemy.new()
	combat.configure(self, animated_sprite, max_health, 375.0)
	animated_sprite.play("walk")
	var contact: Area2D = Area2D.new()
	contact.name = "ContactDamage"
	contact.collision_layer = 0
	contact.collision_mask = 1
	var contact_shape: CollisionShape2D = CollisionShape2D.new()
	var contact_circle: CircleShape2D = CircleShape2D.new()
	contact_circle.radius = 20.0
	contact_shape.shape = contact_circle
	contact.add_child(contact_shape)
	contact.body_entered.connect(_on_contact_entered)
	add_child(contact)

func _make_animations() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	var names: Array[StringName] = [&"idle", &"walk", &"run", &"alert", &"attack_reserved", &"hurt_reserved", &"destroy_reserved"]
	for row: int in range(ROW_COUNTS.size()):
		var animation: StringName = names[row]
		frames.add_animation(animation)
		frames.set_animation_speed(animation, 7.0)
		frames.set_animation_loop(animation, row != 6)
		for column: int in range(ROW_COUNTS[row]):
			var path: String = "%slobo_%s_%02d.png" % [WOLF_DIR, ROW_NAMES[row], column + 1]
			var texture: Texture2D = load(path) as Texture2D
			if texture != null:
				frames.add_frame(animation, texture)
	return frames

func _physics_process(delta: float) -> void:
	if combat != null and not combat.tick(delta, &"walk"):
		return
	if combat != null and not combat.alive:
		return
	if combat != null and combat.hurt_timer > 0.0:
		return
	elapsed += delta
	damage_cooldown = maxf(damage_cooldown - delta, 0.0)
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	var chasing: bool = player != null and absf(player.global_position.x - global_position.x) < detect_distance and absf(player.global_position.y - global_position.y) < 90.0
	alert_timer = maxf(alert_timer - delta, 0.0)
	if chasing and not was_chasing:
		alert_timer = 0.45
		animated_sprite.play("alert")
	was_chasing = chasing
	if chasing:
		direction = signf(player.global_position.x - global_position.x)
	else:
		var patrol_offset: float = sin(elapsed * 0.7) * patrol_distance
		direction = signf(start_x + patrol_offset - position.x)
		if absf(patrol_offset) > patrol_distance - 3.0:
			direction = -signf(patrol_offset)
	floor_ahead.position.x = direction * 17.0
	wall_ahead.target_position = Vector2(direction * 14.0, 0.0)
	floor_ahead.force_raycast_update()
	wall_ahead.force_raycast_update()
	if is_on_wall() or (not floor_ahead.is_colliding() and is_on_floor()):
		direction *= -1.0
		floor_ahead.position.x = direction * 17.0
		wall_ahead.target_position = Vector2(direction * 14.0, 0.0)
	velocity.x = direction * (chase_speed if chasing else patrol_speed)
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	animated_sprite.flip_h = direction < 0.0
	if alert_timer <= 0.0:
		var animation: StringName = &"run" if chasing else &"walk"
		if animated_sprite.animation != animation:
			animated_sprite.play(animation)

func _on_contact_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or damage_cooldown > 0.0 or combat == null or not combat.alive:
		return
	damage_cooldown = 0.8
	if body is CharacterBody2D:
		var stomped: bool = combat.apply_contact(body as CharacterBody2D, true, velocity.y, false)
		if not stomped:
			player_damaged.emit(body)

func receive_player_contact(player: CharacterBody2D, _previous_bottom: float) -> bool:
	if combat == null:
		return false
	return combat.apply_contact(player, float(player.get_meta("descent_velocity", player.velocity.y)) > 0.0, velocity.y)

func take_stomp_damage(amount: int = 1) -> void:
	if combat != null:
		combat.damage(amount)

func _exit_tree() -> void:
	if combat != null:
		combat.dispose()
