extends Area2D

signal player_damaged(player: Node2D)

enum DroneState { PATROL, ALERT, CHASE }

const ANIMATION_ROWS: Array[String] = ["vuelo_estatico", "patrulla", "alerta", "ataque_reservado", "dano_reservado", "destruccion_reservada"]
const DRONE_ASSET_DIR: String = "res://assets/nivel3/enemigos/drone/"

@export var patrol_distance: float = 120.0
@export var patrol_speed: float = 0.85
@export var chase_distance: float = 250.0
@export var chase_speed: float = 150.0
@export var vertical_detection: float = 190.0
@export var sprite_scale: float = 0.32
@export_range(1, 4) var max_health: int = 1

var origin: Vector2 = Vector2.ZERO
var elapsed: float = 0.0
var alert_timer: float = 0.0
var contact_cooldown: float = 0.0
var state: DroneState = DroneState.PATROL
var animated_sprite: AnimatedSprite2D
var combat: StompableEnemy

func _ready() -> void:
	origin = position
	collision_layer = 4
	collision_mask = 9
	var sensor: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 23.0
	sensor.shape = circle
	add_child(sensor)
	animated_sprite = AnimatedSprite2D.new()
	animated_sprite.sprite_frames = _make_animations()
	animated_sprite.scale = Vector2(sprite_scale, sprite_scale)
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(animated_sprite)
	combat = StompableEnemy.new()
	combat.configure(self, animated_sprite, max_health, 335.0)
	animated_sprite.play("flight")

func _make_animations() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	var names: Array[StringName] = [&"hover", &"flight", &"alert", &"attack_reserved", &"hurt_reserved", &"destroy_reserved"]
	for row: int in range(ANIMATION_ROWS.size()):
		var animation: StringName = names[row]
		frames.add_animation(animation)
		frames.set_animation_speed(animation, 7.0)
		frames.set_animation_loop(animation, row != 5)
		for column: int in range(8):
			var frame_path: String = "%sdron_%s_%02d.png" % [DRONE_ASSET_DIR, ANIMATION_ROWS[row], column + 1]
			var texture: Texture2D = load(frame_path) as Texture2D
			if texture != null:
				frames.add_frame(animation, texture)
	return frames

func _physics_process(delta: float) -> void:
	if combat != null and not combat.tick(delta, &"flight"):
		return
	if combat != null and not combat.alive:
		return
	if combat != null and combat.hurt_timer > 0.0:
		return
	elapsed += delta
	alert_timer = maxf(alert_timer - delta, 0.0)
	contact_cooldown = maxf(contact_cooldown - delta, 0.0)
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var difference: Vector2 = player.global_position - global_position
	var detected: bool = difference.length() <= chase_distance and absf(difference.y) <= vertical_detection
	if detected and state == DroneState.PATROL:
		state = DroneState.ALERT
		alert_timer = 0.55
		animated_sprite.play("alert")
	elif state == DroneState.ALERT and alert_timer <= 0.0:
		state = DroneState.CHASE
		animated_sprite.play("flight")
	elif state == DroneState.CHASE and not detected:
		state = DroneState.PATROL
		animated_sprite.play("flight")
	if state == DroneState.CHASE and detected:
		global_position += difference.normalized() * chase_speed * delta
		animated_sprite.flip_h = difference.x < 0.0
	else:
		position.x = origin.x + sin(elapsed * patrol_speed) * patrol_distance
	if contact_cooldown <= 0.0:
		for body: Node2D in get_overlapping_bodies():
			if body.is_in_group("player") and body is CharacterBody2D:
				var stomped: bool = combat.apply_contact(body as CharacterBody2D, true, 0.0, false)
				contact_cooldown = 0.22
				if not stomped:
					contact_cooldown = 0.8
					player_damaged.emit(body)
				break

func receive_player_contact(player: CharacterBody2D, _previous_bottom: float) -> bool:
	if combat == null:
		return false
	return combat.apply_contact(player, float(player.get_meta("descent_velocity", player.velocity.y)) > 0.0, 0.0)

func take_stomp_damage(amount: int = 1) -> void:
	if combat != null:
		combat.damage(amount)

func _exit_tree() -> void:
	if combat != null:
		combat.dispose()
