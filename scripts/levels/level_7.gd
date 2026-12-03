extends "res://scripts/levels/role_quiz_level.gd"

const ENEMY_SCRIPT: Script = preload("res://scripts/levels/level_7_9_enemy.gd")
const CREDENTIAL_TEXTURE: Texture2D = preload("res://assets/level_7_9/processed/final_objects/access_credential.png")
const CONSOLE_TEXTURE: Texture2D = preload("res://assets/level_7_9/processed/final_objects/shutdown_console.png")

var mini_boss: Area2D
var boss_bar: ProgressBar
var boss_state_label: Label
var mini_boss_defeated: bool = false
var guard_count: int = 0

func _configure_level() -> void:
	level_number = 7
	level_title = "La última defensa"
	panorama_path = "res://assets/level_7_9/processed/Escenario Nivel 7.png"
	start_position = Vector2(82.0, 646.0)
	exit_position = Vector2(2090.0, 646.0)
	solid_platforms = [Rect2(0.0, 677.0, 2172.0, 24.0)]
	one_way_platforms = [
		Rect2(65.0, 210.0, 2040.0, 16.0),
		Rect2(218.0, 420.0, 1732.0, 16.0),
		Rect2(420.0, 580.0, 430.0, 16.0),
		Rect2(1350.0, 580.0, 425.0, 16.0),
	]
	ladder_zones = [
		Rect2(532.0, 210.0, 40.0, 210.0),
		Rect2(708.0, 420.0, 40.0, 160.0),
		Rect2(1440.0, 420.0, 40.0, 160.0),
		Rect2(1710.0, 210.0, 40.0, 210.0),
	]
	# The central red laser gate divides the middle catwalk until the player uses
	# the upper security route shown in the background.
	hazard_zones = [Rect2(990.0, 330.0, 218.0, 70.0)]
	_append_station("Credencial de mantenimiento", "wolf", Vector2(570.0, 548.0), 0, "automation")
	_append_station("Control de vigilancia", "engineer", Vector2(790.0, 388.0), 1, "software_engineering")
	_append_station("Acceso a cuarentena", "tech", Vector2(1590.0, 178.0), 2, "cybersecurity")
	_append_station("Consola de salida", "engineer", Vector2(2070.0, 646.0), 3, "industrial_safety")

func _build_platforms() -> void:
	super._build_platforms()
	_add_platform_art("res://assets/level_7_9/processed/Plataformas Nivel 7.png", Vector2(500.0, 402.0), 0.28)

func _station_visual_texture(index: int) -> Texture2D:
	if index == 3:
		return CONSOLE_TEXTURE
	return CREDENTIAL_TEXTURE

func _station_visual_scale(_index: int) -> float:
	return 0.20

func _build_enemies() -> void:
	_add_enemy("RetroWatchUnit", "res://assets/level_7_9/processed/retro_pc_monster_frames.png", 2, 0.31, 710.0, 386.0, 42.0, 0.82, 2)
	_add_enemy("TrashCompactor", "res://assets/level_7_9/processed/trash_monster_frames.png", 3, 0.34, 1515.0, 386.0, 54.0, 0.88, 3)
	mini_boss = _add_enemy("SecurityWarden", "res://assets/level_7_9/processed/trash_monster_frames.png", 3, 0.48, 1100.0, 386.0, 78.0, 0.72, 4)
	mini_boss.set_meta("is_miniboss", true)
	mini_boss.connect("defeated", _on_miniboss_defeated)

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

func _build_hud() -> void:
	super._build_hud()
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "SecurityWardenHUD"
	panel.position = Vector2(930.0, 150.0)
	panel.custom_minimum_size = Vector2(320.0, 74.0)
	hud_layer.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	panel.add_child(box)
	boss_state_label = Label.new()
	boss_state_label.text = "GUARDIÁN · 4 BLINDAJES"
	box.add_child(boss_state_label)
	boss_bar = ProgressBar.new()
	boss_bar.max_value = 4.0
	boss_bar.value = 4.0
	boss_bar.show_percentage = false
	box.add_child(boss_bar)
	_refresh_guardian_hud()

func _process(delta: float) -> void:
	super._process(delta)
	_refresh_guardian_hud()

func _refresh_guardian_hud() -> void:
	if boss_bar == null:
		return
	if mini_boss_defeated or mini_boss == null or not is_instance_valid(mini_boss):
		boss_state_label.text = "GUARDIÁN NEUTRALIZADO"
		boss_bar.value = 0.0
		return
	boss_bar.max_value = float(mini_boss.call("get_max_health"))
	boss_bar.value = float(mini_boss.call("get_health"))
	boss_state_label.text = "MINIJEFE · %d / %d · SALTA SOBRE ÉL" % [
		int(mini_boss.call("get_health")),
		int(mini_boss.call("get_max_health")),
	]

func _build_hazards() -> void:
	super._build_hazards()
	var gate: Area2D = get_node_or_null("ElectricalHazard0") as Area2D
	if gate == null:
		return
	var warning: Line2D = Line2D.new()
	warning.name = "SecurityLaserWarning"
	warning.points = PackedVector2Array([
		Vector2(-102.0, -28.0),
		Vector2(-102.0, 28.0),
		Vector2(102.0, 28.0),
		Vector2(102.0, -28.0),
		Vector2(-102.0, -28.0),
	])
	warning.width = 4.0
	warning.default_color = Color("#ff3e5e")
	warning.z_index = 8
	gate.add_child(warning)
	var pulse: Tween = warning.create_tween()
	pulse.set_loops()
	pulse.tween_property(warning, "modulate:a", 0.45, 0.35)
	pulse.tween_property(warning, "modulate:a", 1.0, 0.35)

func _on_miniboss_defeated() -> void:
	mini_boss_defeated = true
	_set_hint("Credenciales verificadas. La salida de cuarentena está abierta.")
	_update_exit_state()
	_update_hud()
	_refresh_guardian_hud()

func _can_interact_with_station(index: int) -> bool:
	if index == 3 and not mini_boss_defeated:
		_set_hint("El guardián sigue activo. Derrótalo saltando sobre su punto débil.")
		return false
	return true

func _on_station_completed(index: int) -> void:
	if index < 3:
		guard_count += 1
		GameManager.record_component_recovered()
	if index == 3:
		_set_hint("Credenciales y control validados. ¡Alcanza la salida!")
	_refresh_guardian_hud()

func _update_exit_state() -> void:
	if not mini_boss_defeated:
		return
	super._update_exit_state()

func _update_hud() -> void:
	super._update_hud()
	if hud_objective == null:
		return
	var credentials_done: int = 0
	for index: int in range(mini(3, station_completed.size())):
		if station_completed[index]:
			credentials_done += 1
	hud_objective.text = "CREDENCIALES %d/3 · GUARDIÁN %s · %s" % [
		credentials_done,
		"✓" if mini_boss_defeated else "ACTIVO",
		"SALIDA ABIERTA" if exit_unlocked else "SALIDA BLOQUEADA",
	]
