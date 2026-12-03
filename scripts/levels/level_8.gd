extends "res://scripts/levels/role_quiz_level.gd"

const ENEMY_SCRIPT: Script = preload("res://scripts/levels/level_7_9_enemy.gd")
const MOVING_PLATFORM_SCRIPT: Script = preload("res://scripts/levels/moving_platform.gd")
const CODE_TEXTURE: Texture2D = preload("res://assets/level_7_9/processed/final_objects/code_shard.png")
const GENERATOR_TEXTURE: Texture2D = preload("res://assets/level_7_9/processed/final_objects/generator_module.png")
const CONSOLE_TEXTURE: Texture2D = preload("res://assets/level_7_9/processed/final_objects/shutdown_console.png")

func _configure_level() -> void:
	level_number = 8
	level_title = "Zona de cuarentena"
	panorama_path = "res://assets/level_7_9/processed/Escenario Nivel 8.png"
	start_position = Vector2(82.0, 549.0)
	exit_position = Vector2(2080.0, 549.0)
	solid_platforms = [Rect2(0.0, 580.0, 2172.0, 24.0)]
	one_way_platforms = [
		Rect2(0.0, 222.0, 716.0, 16.0),
		Rect2(162.0, 420.0, 654.0, 16.0),
		Rect2(1360.0, 420.0, 458.0, 16.0),
		Rect2(1300.0, 222.0, 650.0, 16.0),
	]
	ladder_zones = [
		Rect2(500.0, 222.0, 40.0, 198.0),
		Rect2(604.0, 420.0, 40.0, 160.0),
		Rect2(1480.0, 420.0, 40.0, 160.0),
		Rect2(1780.0, 222.0, 40.0, 198.0),
	]
	hazard_zones = [
		Rect2(894.0, 530.0, 92.0, 20.0),
		Rect2(1206.0, 530.0, 92.0, 20.0),
	]
	_append_station("Fragmento de código Alfa", "wolf", Vector2(210.0, 549.0), 0, "cybersecurity")
	_append_station("Cámara de contención", "engineer", Vector2(606.0, 388.0), 1, "databases")
	_append_station("Generador de investigación", "tech", Vector2(1510.0, 388.0), 2, "servers")
	_append_station("Consola de cuarentena", "engineer", Vector2(2032.0, 549.0), 3, "programming")

func _build_platforms() -> void:
	super._build_platforms()
	_add_platform_art("res://assets/level_7_9/processed/Plataformas Nivel 8.png", Vector2(1580.0, 416.0), 0.20)
	var lift: AnimatableBody2D = AnimatableBody2D.new()
	lift.name = "ContainmentLift"
	lift.set_script(MOVING_PLATFORM_SCRIPT)
	lift.position = Vector2(1138.0, 300.0)
	lift.set("travel_offset", Vector2(25.0, -76.0))
	lift.set("travel_period", 3.6)
	lift.set("platform_size", Vector2(226.0, 14.0))
	lift.set("art_scale", 0.11)
	add_child(lift)

func _station_visual_texture(index: int) -> Texture2D:
	match index:
		1, 3:
			return CONSOLE_TEXTURE
		2:
			return GENERATOR_TEXTURE
		_:
			return CODE_TEXTURE

func _station_visual_scale(_index: int) -> float:
	return 0.19

func _build_hazards() -> void:
	super._build_hazards()
	for index: int in range(hazard_zones.size()):
		var hazard: Area2D = get_node_or_null("ElectricalHazard%d" % index) as Area2D
		if hazard == null:
			continue
		var arc: Line2D = Line2D.new()
		arc.name = "ContainmentArc"
		arc.points = PackedVector2Array([
			Vector2(-42.0, 0.0),
			Vector2(-22.0, -5.0),
			Vector2(0.0, 4.0),
			Vector2(22.0, -5.0),
			Vector2(42.0, 0.0),
		])
		arc.width = 3.0
		arc.default_color = Color("#68e9ff") if index == 0 else Color("#d982ff")
		arc.z_index = 9
		hazard.add_child(arc)
		var pulse: Tween = arc.create_tween()
		pulse.set_loops()
		pulse.tween_property(arc, "modulate:a", 0.30, 0.4)
		pulse.tween_property(arc, "modulate:a", 1.0, 0.4)

func _build_enemies() -> void:
	_add_enemy("RetroPC_Containment", "res://assets/level_7_9/processed/retro_pc_monster_frames.png", 2, 0.30, 705.0, 388.0, 62.0, 0.78, 2)
	_add_enemy("TrashUnit_Experimental", "res://assets/level_7_9/processed/trash_monster_frames.png", 3, 0.33, 1580.0, 388.0, 54.0, 0.92, 2)
	_add_enemy("QuarantineSentinel", "res://assets/level_7_9/processed/retro_pc_monster_frames.png", 3, 0.34, 1170.0, 270.0, 36.0, 0.66, 3)

func _add_enemy(node_name: String, sheet_path: String, attack_row: int, scale_value: float, x: float, y: float, patrol: float, speed: float, health: int) -> Area2D:
	var enemy: Area2D = Area2D.new()
	enemy.name = node_name
	enemy.set_script(ENEMY_SCRIPT)
	enemy.set("sprite_sheet_path", sheet_path)
	enemy.set("attack_row", attack_row)
	enemy.set("sprite_scale", scale_value)
	enemy.set("patrol_distance", patrol)
	enemy.set("patrol_speed", speed)
	enemy.set("max_health", health)
	enemy.position = Vector2(x, y)
	add_child(enemy)
	return enemy

func _update_hud() -> void:
	super._update_hud()
	if hud_objective == null:
		return
	var fragments_done: int = 0
	for index: int in range(mini(3, station_completed.size())):
		if station_completed[index]:
			fragments_done += 1
	hud_objective.text = "CÓDIGO DE EMERGENCIA %d/3 · %s" % [
		fragments_done,
		"SALIDA ABIERTA" if exit_unlocked else "CUARENTENA ACTIVA",
	]

func _current_objective() -> String:
	if station_completed.size() >= 4 and station_completed[0] and station_completed[1] and station_completed[2]:
		return "NEXUS detectó la intrusión. Completa la consola de salida y prepárate."
	return super._current_objective()

func _on_station_completed(index: int) -> void:
	if index < 3:
		GameManager.record_component_recovered()
	if index == 2:
		_set_hint("Fragmentos reunidos. Mensaje de NEXUS: «Los espero en la cámara central».")
