extends Area2D

signal boss_health_changed(current_health: int, max_health: int)
signal boss_defeated

const BOSS_SHEET_PATH: String = "res://assets/level_2/processed/spider_sheet.png"
const COMBAT_FACTORY: Script = preload("res://scripts/levels/stompable_enemy.gd")
const FRAME_SIZE: Vector2 = Vector2(256.0, 256.0)

enum AttackState { REST, WARNING, BLAST, RECOVERY }

@export_range(1, 6) var max_health: int = 3
@export_range(0.0, 220.0) var patrol_distance: float = 118.0
@export_range(0.1, 3.0) var patrol_speed: float = 0.72
@export_range(0.1, 1.0) var sprite_scale: float = 0.58

var animated_sprite: AnimatedSprite2D
var attack_line: Line2D
var combat: StompableEnemy
var protocol_phase: int = 1
var attack_state: AttackState = AttackState.REST
var origin_x: float = 0.0
var elapsed: float = 0.0
var state_time: float = 1.35
var damage_cooldown: float = 0.0
var attack_active: bool = false
var phase_status: String = "FASE 1/3 · Recupera componentes con el lobo."


func _ready() -> void:
	origin_x = position.x
	animated_sprite = AnimatedSprite2D.new()
	animated_sprite.name = "GuardianAnimation"
	animated_sprite.sprite_frames = _build_frames()
	animated_sprite.scale = Vector2.ONE * sprite_scale
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(animated_sprite)
	attack_line = Line2D.new()
	attack_line.name = "AttackTelegraph"
	attack_line.points = PackedVector2Array([Vector2(-76.0, 40.0), Vector2(-35.0, 48.0), Vector2(0.0, 37.0), Vector2(36.0, 48.0), Vector2(76.0, 40.0)])
	attack_line.width = 4.0
	attack_line.default_color = Color("#ff4d6d")
	attack_line.texture_mode = Line2D.LINE_TEXTURE_NONE
	attack_line.visible = false
	attack_line.z_index = 2
	add_child(attack_line)
	var collider: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 48.0
	collider.shape = circle
	add_child(collider)
	collision_layer = 4
	collision_mask = 1
	combat = COMBAT_FACTORY.new() as StompableEnemy
	combat.configure(self, animated_sprite, max_health, 380.0)
	combat.hurt.connect(_on_combat_hurt)
	combat.defeated.connect(_on_combat_defeated)
	body_entered.connect(_on_body_entered)
	animated_sprite.play("move")
	boss_health_changed.emit(max_health, max_health)


func _build_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	var sheet: Texture2D = load(BOSS_SHEET_PATH) as Texture2D
	if sheet == null:
		push_error("No se pudo cargar la hoja del guardián NEXUS: " + BOSS_SHEET_PATH)
		return frames
	var animation_names: Array[StringName] = [&"move", &"attack", &"hurt", &"destroy"]
	for row: int in range(animation_names.size()):
		var animation: StringName = animation_names[row]
		frames.add_animation(animation)
		frames.set_animation_speed(animation, 8.0 if row < 2 else 7.0)
		frames.set_animation_loop(animation, row != 3)
		for column: int in range(6):
			var frame: AtlasTexture = AtlasTexture.new()
			frame.atlas = sheet
			frame.region = Rect2(Vector2(float(column), float(row)) * FRAME_SIZE, FRAME_SIZE)
			frames.add_frame(animation, frame)
	return frames


func _process(delta: float) -> void:
	if combat == null or not combat.tick(delta, &"move") or not combat.alive:
		return
	elapsed += delta
	damage_cooldown = maxf(damage_cooldown - delta, 0.0)
	position.x = origin_x + sin(elapsed * patrol_speed) * patrol_distance
	state_time -= delta
	match attack_state:
		AttackState.REST:
			if state_time <= 0.0:
				attack_state = AttackState.WARNING
				state_time = 0.82
				attack_active = false
				attack_line.visible = true
				attack_line.default_color = Color("#ff4d6d")
				animated_sprite.play("attack")
		AttackState.WARNING:
			attack_line.default_color = Color("#ffb255") if int(Time.get_ticks_msec() / 120) % 2 == 0 else Color("#ff4d6d")
			if state_time <= 0.0:
				attack_state = AttackState.BLAST
				state_time = 0.58
				attack_active = true
				attack_line.default_color = Color("#ff233f")
		AttackState.BLAST:
			_apply_attack_contact()
			if state_time <= 0.0:
				attack_state = AttackState.RECOVERY
				state_time = 1.0
				attack_active = false
				attack_line.visible = false
				if protocol_phase >= 4:
					phase_status = "VENTANA ABIERTA · SALTA SOBRE EL NÚCLEO"
				animated_sprite.play("move")
		AttackState.RECOVERY:
			if state_time <= 0.0:
				attack_state = AttackState.REST
				state_time = 2.2
				if protocol_phase >= 4:
					phase_status = "ESCUDO OFF · ESPERA LA SIGUIENTE VENTANA"
				else:
					phase_status = _phase_prompt()
	_update_flash()


func _apply_attack_contact() -> void:
	if damage_cooldown > 0.0:
		return
	for body: Node2D in get_overlapping_bodies():
		if not body.is_in_group("player") or not body.has_method("take_damage"):
			continue
		if absf(body.global_position.y - global_position.y) > 70.0:
			continue
		body.call("take_damage")
		if body is CharacterBody2D:
			var player: CharacterBody2D = body as CharacterBody2D
			player.velocity.x = signf(player.global_position.x - global_position.x) * 245.0
			player.velocity.y = -175.0
		damage_cooldown = 1.05
		break


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and attack_active:
		_apply_attack_contact()


func receive_player_contact(player: CharacterBody2D, _previous_bottom: float) -> bool:
	if combat == null:
		return false
	var descending: bool = float(player.get_meta("descent_velocity", player.velocity.y)) > 0.0
	if protocol_phase < 4 or attack_state != AttackState.RECOVERY:
		if descending and player.global_position.y < global_position.y:
			player.velocity.y = -330.0
			return true
		return combat.apply_contact(player, descending, 0.0)
	return combat.apply_contact(player, descending, 0.0)


func set_protocol_phase(new_phase: int) -> void:
	protocol_phase = clampi(new_phase, 1, 4)
	phase_status = _phase_prompt()
	if protocol_phase == 4:
		phase_status = "ESCUDO DESACTIVADO · GOLPEA EN LA VENTANA VERDE"


func _phase_prompt() -> String:
	match protocol_phase:
		1:
			return "FASE 1/3 · El lobo recupera los componentes."
		2:
			return "FASE 2/3 · El técnico restaura la energía."
		3:
			return "FASE 3/3 · La ingeniera desactiva el escudo."
		_:
			return "ESCUDO OFF · Golpea en la ventana verde."


func get_status_text() -> String:
	if attack_state == AttackState.WARNING:
		return "¡ALERTA! SAL DEL ALCANCE DEL PULSO"
	if attack_state == AttackState.RECOVERY and protocol_phase >= 4:
		return "VENTANA ABIERTA · SALTA SOBRE EL NÚCLEO"
	return phase_status


func get_health() -> int:
	return combat.health if combat != null else max_health


func get_max_health() -> int:
	return max_health


func _on_combat_hurt() -> void:
	boss_health_changed.emit(combat.health, max_health)
	if animated_sprite != null:
		animated_sprite.play("hurt")


func _on_combat_defeated() -> void:
	attack_active = false
	attack_line.visible = false
	collision_layer = 0
	collision_mask = 0
	monitoring = false
	monitorable = false
	boss_health_changed.emit(0, max_health)
	boss_defeated.emit()


func _update_flash() -> void:
	if animated_sprite == null or not combat.alive or combat.hurt_timer > 0.0:
		return
	if protocol_phase >= 4 and attack_state == AttackState.RECOVERY:
		animated_sprite.modulate = Color("#8fffb8")
	else:
		animated_sprite.modulate = Color.WHITE

func _exit_tree() -> void:
	if combat != null:
		combat.dispose()
