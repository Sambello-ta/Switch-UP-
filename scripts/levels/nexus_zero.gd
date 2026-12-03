extends Area2D

signal boss_health_changed(current_health: int, max_health: int)
signal boss_defeated
signal guardian_wave_requested

enum AttackState { REST, WARNING, ACTIVE, RECOVERY }

const FRAME_SHEET: Texture2D = preload("res://assets/level_7_9/processed/nexus_frames.png")
const BOSS_ART: Texture2D = preload("res://assets/level_7_9/processed/Villano NEXUS.png")
const FRAME_SIZE: Vector2 = Vector2(256.0, 256.0)
const ATTACK_TEXTURE_PATHS: Array[String] = [
	"res://assets/level_7_9/processed/nexus_hazards/laser_horizontal.png",
	"res://assets/level_7_9/processed/nexus_hazards/electric_strike.png",
	"res://assets/level_7_9/processed/nexus_hazards/shockwave.png",
	"res://assets/level_7_9/processed/nexus_hazards/guardian_projectile.png",
]

@export var arena_floor_y: float = 644.0
@export var arena_width: float = 2172.0
@export_range(1, 8) var max_health: int = 5
@export_range(0.5, 1.2, 0.01) var boss_scale: float = 0.76

var animated_sprite: AnimatedSprite2D
var attack_warning: Line2D
var attack_vfx: Sprite2D
var portrait: TextureRect
var health: int = 5
var protocol_phase: int = 1
var attack_state: AttackState = AttackState.REST
var state_time: float = 1.1
var elapsed: float = 0.0
var contact_cooldown: float = 0.0
var attack_index: int = 0
var current_attack_type: int = 0
var attack_target_x: float = 0.0
var attack_resolved: bool = false
var is_vulnerable: bool = false
var is_defeated: bool = false
var status_text: String = "ETAPA 1/4 · ESCUDO ACTIVO · RECUPERA LAS CÉLULAS"
var shield_flash_time: float = 0.0
var origin_x: float = 0.0

func _ready() -> void:
	health = max_health
	origin_x = position.x
	add_to_group("stompable_enemy")
	collision_layer = 4
	collision_mask = 1
	_build_visuals()
	boss_health_changed.emit(health, max_health)
	body_entered.connect(_on_body_entered)

func _build_visuals() -> void:
	animated_sprite = AnimatedSprite2D.new()
	animated_sprite.name = "NexusZeroAnimation"
	animated_sprite.sprite_frames = _build_frames()
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	animated_sprite.scale = Vector2.ONE * boss_scale
	animated_sprite.z_index = 5
	add_child(animated_sprite)
	animated_sprite.play(&"idle")

	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.name = "BossBody"
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 74.0
	collider.shape = circle
	add_child(collider)

	attack_warning = Line2D.new()
	attack_warning.name = "AttackWarning"
	attack_warning.width = 5.0
	attack_warning.default_color = Color("#ff475f")
	attack_warning.z_index = 8
	attack_warning.visible = false
	add_child(attack_warning)

	attack_vfx = Sprite2D.new()
	attack_vfx.name = "AttackEffect"
	attack_vfx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	attack_vfx.z_index = 7
	attack_vfx.visible = false
	add_child(attack_vfx)

func _build_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	_add_frame_sequence(frames, &"idle", 0, PackedInt32Array([0, 1]), 2.0, true)
	_add_frame_sequence(frames, &"activate", 0, PackedInt32Array([1]), 6.0, false)
	_add_frame_sequence(frames, &"walk", 0, PackedInt32Array([2, 3]), 5.0, true)
	_add_frame_sequence(frames, &"windup", 0, PackedInt32Array([4]), 4.0, false)
	_add_frame_sequence(frames, &"attack", 1, PackedInt32Array([0]), 5.0, false)
	_add_frame_sequence(frames, &"shield", 1, PackedInt32Array([1]), 4.0, true)
	_add_frame_sequence(frames, &"vulnerable", 1, PackedInt32Array([2]), 6.0, true)
	_add_frame_sequence(frames, &"hurt", 1, PackedInt32Array([3]), 7.0, false)
	_add_frame_sequence(frames, &"defeated", 1, PackedInt32Array([4]), 3.0, false)
	return frames

func _add_frame_sequence(frames: SpriteFrames, animation: StringName, row: int, columns: PackedInt32Array, fps: float, looping: bool) -> void:
	frames.add_animation(animation)
	frames.set_animation_speed(animation, fps)
	frames.set_animation_loop(animation, looping)
	for column: int in columns:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = FRAME_SHEET
		frame.region = Rect2(Vector2(float(column) * FRAME_SIZE.x, float(row) * FRAME_SIZE.y), FRAME_SIZE)
		frames.add_frame(animation, frame)

func _process(delta: float) -> void:
	if is_defeated:
		return
	elapsed += delta
	contact_cooldown = maxf(contact_cooldown - delta, 0.0)
	shield_flash_time = maxf(shield_flash_time - delta, 0.0)
	position.x = origin_x + sin(elapsed * 0.42) * 36.0
	if shield_flash_time <= 0.0 and not is_vulnerable and animated_sprite.animation != &"attack":
		animated_sprite.modulate = Color.WHITE

	state_time -= delta
	match attack_state:
		AttackState.REST:
			if state_time <= 0.0:
				_begin_attack_warning()
		AttackState.WARNING:
			attack_warning.modulate.a = 0.48 if int(Time.get_ticks_msec() / 110) % 2 == 0 else 1.0
			if state_time <= 0.0:
				_begin_attack()
		AttackState.ACTIVE:
			if not attack_resolved:
				_resolve_attack()
			if state_time <= 0.0:
				attack_vfx.visible = false
				attack_warning.visible = false
				if protocol_phase == 4:
					_open_vulnerability_window()
				else:
					attack_state = AttackState.RECOVERY
					state_time = 0.72
					status_text = _phase_prompt()
					animated_sprite.play(&"shield")
		AttackState.RECOVERY:
			if state_time <= 0.0:
				is_vulnerable = false
				attack_state = AttackState.REST
				state_time = 0.95 if protocol_phase < 4 else 0.5
				status_text = _phase_prompt()
				animated_sprite.play(&"shield" if protocol_phase < 4 else &"idle")
	_update_vulnerability_tint()

func _begin_attack_warning() -> void:
	attack_state = AttackState.WARNING
	current_attack_type = posmod(attack_index, 4)
	state_time = 0.92 if protocol_phase < 4 else 0.78
	attack_resolved = false
	is_vulnerable = false
	attack_target_x = clampf(_player_x_or_origin(), 90.0, arena_width - 90.0)
	attack_warning.visible = true
	attack_warning.modulate = Color.WHITE
	attack_warning.default_color = Color("#ff4769") if protocol_phase < 4 else Color("#ffd164")
	_update_attack_warning()
	animated_sprite.play(&"windup")
	status_text = "¡ALERTA! " + _attack_prompt()

func _update_attack_warning() -> void:
	var target_local_x: float = attack_target_x - global_position.x
	var ground_local_y: float = arena_floor_y - global_position.y
	match current_attack_type:
		0:
			attack_warning.points = PackedVector2Array([
				Vector2(target_local_x - 195.0, ground_local_y - 34.0),
				Vector2(target_local_x + 195.0, ground_local_y - 34.0),
			])
		1:
			attack_warning.points = PackedVector2Array([
				Vector2(target_local_x, ground_local_y - 250.0),
				Vector2(target_local_x, ground_local_y),
			])
		2:
			attack_warning.points = PackedVector2Array([
				Vector2(-260.0, ground_local_y - 8.0),
				Vector2(-135.0, ground_local_y - 20.0),
				Vector2(0.0, ground_local_y - 8.0),
				Vector2(135.0, ground_local_y - 20.0),
				Vector2(260.0, ground_local_y - 8.0),
			])
		_:
			attack_warning.points = PackedVector2Array([
				Vector2(target_local_x - 76.0, ground_local_y - 150.0),
				Vector2(target_local_x, ground_local_y - 14.0),
				Vector2(target_local_x + 76.0, ground_local_y - 150.0),
			])

func _begin_attack() -> void:
	attack_state = AttackState.ACTIVE
	state_time = 0.56 if protocol_phase < 4 else 0.48
	attack_resolved = false
	attack_warning.modulate = Color.WHITE
	attack_warning.default_color = Color("#ff273f")
	animated_sprite.play(&"attack")
	var texture_index: int = current_attack_type
	attack_vfx.texture = load(ATTACK_TEXTURE_PATHS[texture_index]) as Texture2D
	attack_vfx.visible = attack_vfx.texture != null
	attack_vfx.scale = Vector2.ONE * (0.28 if texture_index == 1 else 0.33)
	match texture_index:
		0:
			attack_vfx.position = Vector2(attack_target_x - global_position.x, arena_floor_y - 42.0 - global_position.y)
		1:
			attack_vfx.position = Vector2(attack_target_x - global_position.x, arena_floor_y - 104.0 - global_position.y)
		2:
			attack_vfx.position = Vector2(0.0, arena_floor_y - 24.0 - global_position.y)
		_:
			attack_vfx.position = Vector2(attack_target_x - global_position.x, arena_floor_y - 76.0 - global_position.y)
	status_text = _attack_prompt()
	attack_index += 1

func _resolve_attack() -> void:
	attack_resolved = true
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player != null and _attack_hits_player(player):
		_damage_player(player)
	if protocol_phase >= 3 and attack_index % 3 == 0:
		guardian_wave_requested.emit()

func _attack_hits_player(player: CharacterBody2D) -> bool:
	var floor_distance: float = absf(player.global_position.y - arena_floor_y)
	var target_distance: float = absf(player.global_position.x - attack_target_x)
	match current_attack_type:
		0:
			return target_distance <= 195.0 and floor_distance <= 125.0
		1:
			return target_distance <= 48.0 and floor_distance <= 245.0
		2:
			return absf(player.global_position.x - global_position.x) <= 270.0 and floor_distance <= 105.0
		_:
			return target_distance <= 92.0 and floor_distance <= 165.0

func _damage_player(player: CharacterBody2D) -> void:
	player.call("take_damage")
	player.velocity.x = signf(player.global_position.x - attack_target_x) * 285.0
	player.velocity.y = -190.0

func _open_vulnerability_window() -> void:
	attack_state = AttackState.RECOVERY
	is_vulnerable = true
	state_time = 1.42
	status_text = "VENTANA ABIERTA · SALTA SOBRE EL NÚCLEO"
	animated_sprite.play(&"vulnerable")
	_update_vulnerability_tint()

func _update_vulnerability_tint() -> void:
	if animated_sprite == null or is_defeated:
		return
	if is_vulnerable:
		animated_sprite.modulate = Color("#91ffb9")
	elif shield_flash_time > 0.0:
		animated_sprite.modulate = Color("#73e7ff")
	else:
		animated_sprite.modulate = Color.WHITE

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.is_in_group("player"):
		receive_player_contact(body as CharacterBody2D, float(body.get_meta("previous_bottom", body.global_position.y + 29.0)))

func receive_player_contact(player: CharacterBody2D, previous_bottom_value: float) -> bool:
	if player == null or is_defeated or contact_cooldown > 0.0:
		return false
	contact_cooldown = 0.24
	var player_bottom: float = player.global_position.y + 29.0
	var boss_top: float = global_position.y - 74.0
	var descending: bool = float(player.get_meta("descent_velocity", player.velocity.y)) > 0.0
	var was_above: bool = float(player.get_meta("previous_bottom", previous_bottom_value)) <= boss_top + 20.0
	var valid_stomp: bool = descending and was_above and player_bottom <= boss_top + 34.0
	if valid_stomp:
		player.velocity.y = -370.0
		if protocol_phase == 4 and attack_state == AttackState.RECOVERY and is_vulnerable:
			_apply_boss_damage()
		else:
			shield_flash_time = 0.2
			_update_vulnerability_tint()
		return true
	if absf(player.global_position.x - global_position.x) < 100.0 and absf(player.global_position.y - global_position.y) < 122.0:
		_damage_player(player)
	return false

func _apply_boss_damage() -> void:
	if not is_vulnerable or health <= 0:
		return
	health = maxi(health - 1, 0)
	contact_cooldown = 0.42
	is_vulnerable = false
	shield_flash_time = 0.32
	animated_sprite.play(&"hurt")
	status_text = "IMPACTO CONFIRMADO · NEXUS %d/5" % health
	boss_health_changed.emit(health, max_health)
	if health <= 0:
		_finish_boss()
		return
	attack_state = AttackState.REST
	state_time = 0.8

func _finish_boss() -> void:
	if is_defeated:
		return
	is_defeated = true
	is_vulnerable = false
	attack_warning.visible = false
	attack_vfx.visible = false
	collision_layer = 0
	collision_mask = 0
	monitoring = false
	monitorable = false
	var collider: CollisionShape2D = get_node_or_null("BossBody") as CollisionShape2D
	if collider != null:
		collider.set_deferred("disabled", true)
	status_text = "NEXUS ZERO DESACTIVADO"
	animated_sprite.play(&"defeated")
	boss_health_changed.emit(0, max_health)
	boss_defeated.emit()

func set_protocol_phase(new_phase: int) -> void:
	protocol_phase = clampi(new_phase, 1, 4)
	is_vulnerable = false
	attack_state = AttackState.REST
	state_time = 0.72
	status_text = _phase_prompt()
	animated_sprite.play(&"activate" if protocol_phase == 1 else &"shield")

func _phase_prompt() -> String:
	match protocol_phase:
		1:
			return "ETAPA 1/4 · ESCUDO ACTIVO · EL LOBO RECUPERA LAS CÉLULAS"
		2:
			return "ETAPA 2/4 · SUMINISTRO INESTABLE · EL TÉCNICO REPARA EL GENERADOR"
		3:
			return "ETAPA 3/4 · CORTAFUEGOS ACTIVO · LA INGENIERA HACKEA EL NÚCLEO"
		_:
			return "ETAPA 4/4 · NÚCLEO EXPUESTO · NECESITA CINCO IMPACTOS"

func _attack_prompt() -> String:
	match current_attack_type:
		0:
			return "RAYO LÁSER · SALTA O SUBE A UNA PASARELA"
		1:
			return "DESCARGA ELÉCTRICA · ALÉJATE DE LA MARCA ROJA"
		2:
			return "ONDA DE ENERGÍA · SALTA PARA EVITAR EL PULSO"
		_:
			return "BRAZO MECÁNICO · EVITA EL GOLPE TELEGRÁFICO"

func get_status_text() -> String:
	if is_defeated:
		return "NEXUS ZERO DESACTIVADO"
	if attack_state == AttackState.WARNING:
		return "¡ALERTA! " + _attack_prompt()
	if is_vulnerable:
		return "VENTANA ABIERTA · SALTA SOBRE EL NÚCLEO"
	return status_text

func get_health() -> int:
	return health

func get_max_health() -> int:
	return max_health

func get_phase() -> int:
	return protocol_phase

func _player_x_or_origin() -> float:
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player") as CharacterBody2D
	return player.global_position.x if player != null else origin_x
