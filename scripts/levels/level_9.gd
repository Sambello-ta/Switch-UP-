extends "res://scripts/levels/role_quiz_level.gd"

const NEXUS_ZERO_SCENE: PackedScene = preload("res://scenes/levels/nexus_zero.tscn")
const GUARDIAN_SCRIPT: Script = preload("res://scripts/levels/level_7_9_enemy.gd")
const BOSS_ART: Texture2D = preload("res://assets/level_7_9/processed/Villano NEXUS.png")
const CELL_TEXTURE: Texture2D = preload("res://assets/level_7_9/processed/final_objects/reactor_cell.png")
const GENERATOR_TEXTURE: Texture2D = preload("res://assets/level_7_9/processed/final_objects/generator_module.png")
const CONSOLE_TEXTURE: Texture2D = preload("res://assets/level_7_9/processed/final_objects/shutdown_console.png")
const KIT_TEXTURE: Texture2D = preload("res://assets/level_7_9/processed/final_objects/repair_kit.png")

var boss_guardian: Area2D
var boss_health_bar: ProgressBar
var boss_status_label: Label
var boss_hits_label: Label
var finale_overlay: ColorRect
var finale_started: bool = false
var boss_defeated: bool = false
var recovered_cells: int = 0
var guardian_spawn_total: int = 0

func _configure_level() -> void:
	level_number = 9
	level_title = "NEXUS ZERO"
	panorama_path = "res://assets/level_7_9/processed/Escenario Nivel 9.png"
	start_position = Vector2(86.0, 614.0)
	exit_position = Vector2(2095.0, 614.0)
	solid_platforms = [Rect2(0.0, 644.0, 2172.0, 28.0)]
	one_way_platforms = [
		Rect2(40.0, 454.0, 390.0, 16.0),
		Rect2(1775.0, 454.0, 355.0, 16.0),
		Rect2(280.0, 405.0, 380.0, 16.0),
		Rect2(1512.0, 405.0, 390.0, 16.0),
		Rect2(555.0, 348.0, 370.0, 16.0),
		Rect2(1245.0, 348.0, 385.0, 16.0),
	]
	ladder_zones = [
		Rect2(195.0, 454.0, 42.0, 190.0),
		Rect2(1915.0, 454.0, 42.0, 190.0),
	]
	hazard_zones.clear()
	_append_station("Confirmar recuperación del núcleo", "wolf", Vector2(820.0, 614.0), 0, "maintenance")
	_append_station("Restablecer generador auxiliar", "tech", Vector2(1800.0, 614.0), 1, "generation")
	_append_station("Desactivar cortafuegos central", "engineer", Vector2(1310.0, 614.0), 2, "cybersecurity")

func _ready() -> void:
	super._ready()
	_add_checkpoint(Vector2(640.0, 614.0), KIT_TEXTURE)

func _build_platforms() -> void:
	super._build_platforms()
	var platform_texture: String = "res://assets/level_7_9/processed/Plataformas Nivel 9.png"
	_add_platform_art(platform_texture, Vector2(470.0, 420.0), 0.18)
	_add_platform_art(platform_texture, Vector2(1700.0, 420.0), 0.18)

func _station_visual_texture(index: int) -> Texture2D:
	match index:
		0:
			return CELL_TEXTURE
		1:
			return GENERATOR_TEXTURE
		_:
			return CONSOLE_TEXTURE

func _station_visual_scale(_index: int) -> float:
	return 0.18

func _build_enemies() -> void:
	boss_guardian = NEXUS_ZERO_SCENE.instantiate() as Area2D
	boss_guardian.name = "NEXUSCoreGuardian"
	boss_guardian.position = Vector2(1086.0, 535.0)
	boss_guardian.set("arena_floor_y", 644.0)
	boss_guardian.set("arena_width", float(world_size.x))
	boss_guardian.set("max_health", 5)
	boss_guardian.connect("boss_health_changed", _on_boss_health_changed)
	boss_guardian.connect("boss_defeated", _on_boss_defeated)
	boss_guardian.connect("guardian_wave_requested", _spawn_temporary_guardians)
	add_child(boss_guardian)
	_add_core_pickup(Vector2(722.0, 317.0), "CoreCellWest")
	_add_core_pickup(Vector2(1454.0, 317.0), "CoreCellEast")

func _add_core_pickup(spawn: Vector2, node_name: String) -> void:
	var pickup: Area2D = Area2D.new()
	pickup.name = node_name
	pickup.position = spawn
	pickup.collision_layer = 0
	pickup.collision_mask = 1
	var sensor: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 30.0
	sensor.shape = circle
	pickup.add_child(sensor)
	var visual: Sprite2D = Sprite2D.new()
	visual.name = "ReactorCell"
	visual.texture = CELL_TEXTURE
	visual.scale = Vector2.ONE * 0.17
	visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pickup.add_child(visual)
	pickup.body_entered.connect(_on_core_cell_entered.bind(pickup))
	add_child(pickup)

func _on_core_cell_entered(body: Node2D, pickup: Area2D) -> void:
	if body != player or pickup == null or not is_instance_valid(pickup):
		return
	if str(player.get("active_character")) != "wolf":
		_set_hint("El lobo puede alcanzar y retirar las celdas blindadas. Cambia con 1/Q.")
		return
	recovered_cells += 1
	GameManager.record_component_recovered()
	pickup.queue_free()
	_set_hint("Módulo de reactor recuperado · %d/2." % recovered_cells)
	_update_hud()

func _build_hud() -> void:
	super._build_hud()
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "NexusZeroHUD"
	panel.position = Vector2(842.0, 12.0)
	panel.custom_minimum_size = Vector2(420.0, 112.0)
	panel.add_theme_stylebox_override("panel", _boss_panel_style())
	hud_layer.add_child(panel)
	var layout: HBoxContainer = HBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	panel.add_child(layout)
	var portrait: TextureRect = TextureRect.new()
	portrait.name = "NexusZeroPortrait"
	portrait.texture = BOSS_ART
	portrait.custom_minimum_size = Vector2(76.0, 86.0)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layout.add_child(portrait)
	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 4)
	layout.add_child(info)
	var title: Label = Label.new()
	title.text = "NEXUS ZERO · PROTOCOLO DE COMBATE"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color("#ff8191"))
	info.add_child(title)
	boss_hits_label = Label.new()
	boss_hits_label.text = "NÚCLEO · 5/5 IMPACTOS"
	boss_hits_label.add_theme_font_size_override("font_size", 12)
	info.add_child(boss_hits_label)
	boss_health_bar = ProgressBar.new()
	boss_health_bar.custom_minimum_size.y = 15.0
	boss_health_bar.min_value = 0.0
	boss_health_bar.max_value = 5.0
	boss_health_bar.value = 5.0
	boss_health_bar.show_percentage = false
	info.add_child(boss_health_bar)
	boss_status_label = Label.new()
	boss_status_label.add_theme_font_size_override("font_size", 11)
	boss_status_label.add_theme_color_override("font_color", Color("#d7e6ef"))
	boss_status_label.text = "ETAPA 1/4 · RECUPERA LAS DOS CÉLULAS CON EL LOBO"
	boss_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(boss_status_label)
	_build_finale_overlay()
	_update_boss_hud()

func _build_finale_overlay() -> void:
	finale_overlay = ColorRect.new()
	finale_overlay.name = "FinalCinematicOverlay"
	finale_overlay.color = Color(0.015, 0.035, 0.08, 0.0)
	finale_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	finale_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	finale_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	finale_overlay.visible = false
	hud_layer.add_child(finale_overlay)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	finale_overlay.add_child(center)
	var text: Label = Label.new()
	text.name = "FinalCinematicText"
	text.text = "NEXUS ZERO DESACTIVADO\n\nPROTOCOLO ZERO DESACTIVADO\nEL ITSX HA SIDO RESTAURADO\n\nSISTEMAS HUMANOS EN LÍNEA"
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.add_theme_font_size_override("font_size", 30)
	text.add_theme_color_override("font_color", Color("#a6ffd1"))
	text.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	text.add_theme_constant_override("shadow_offset_x", 2)
	text.add_theme_constant_override("shadow_offset_y", 3)
	center.add_child(text)

func _can_interact_with_station(index: int) -> bool:
	match index:
		0:
			if recovered_cells < 2:
				_set_hint("El lobo debe recuperar las dos células de reactor en las pasarelas elevadas.")
				return false
		1:
			if not station_completed[0]:
				_set_hint("Primero confirma la recuperación de las dos células del núcleo.")
				return false
		2:
			if not station_completed[1]:
				_set_hint("Primero restablece el generador auxiliar con el técnico.")
				return false
	return true

func _on_station_completed(index: int) -> void:
	if boss_guardian == null or not is_instance_valid(boss_guardian):
		return
	match index:
		0:
			boss_guardian.call("set_protocol_phase", 2)
			_set_hint("Etapa 2/4: el técnico debe restablecer el generador.")
		1:
			boss_guardian.call("set_protocol_phase", 3)
			_set_hint("Etapa 3/4: la ingeniera debe vulnerar el cortafuegos.")
		2:
			boss_guardian.call("set_protocol_phase", 4)
			checkpoint_position = Vector2(640.0, 614.0)
			_set_hint("Etapa 4/4: el núcleo expuesto requiere cinco saltos de ataque.")
	_update_boss_hud()

func _spawn_temporary_guardians() -> void:
	if guardian_spawn_total >= 4:
		return
	var active_guardians: int = get_tree().get_nodes_in_group("final_boss_guardian").size()
	if active_guardians >= 2:
		return
	var guardian: Area2D = Area2D.new()
	guardian.name = "NEXUSGuardianBot%d" % guardian_spawn_total
	guardian.set_script(GUARDIAN_SCRIPT)
	guardian.set("sprite_sheet_path", "res://assets/level_7_9/processed/retro_pc_monster_frames.png")
	guardian.set("attack_row", 2)
	guardian.set("max_health", 1)
	guardian.set("sprite_scale", 0.29)
	guardian.set("patrol_distance", 54.0)
	guardian.set("patrol_speed", 0.9)
	guardian.position = Vector2(250.0 if guardian_spawn_total % 2 == 0 else 1910.0, 614.0)
	guardian.add_to_group("final_boss_guardian")
	add_child(guardian)
	guardian_spawn_total += 1

func _on_boss_health_changed(current_health: int, max_health: int) -> void:
	if boss_health_bar == null:
		return
	boss_health_bar.max_value = float(max_health)
	boss_health_bar.value = float(current_health)
	boss_hits_label.text = "NÚCLEO · %d/5 IMPACTOS" % current_health
	_update_boss_hud()

func _on_boss_defeated() -> void:
	if finale_started:
		return
	boss_defeated = true
	finale_started = true
	_set_hint("NEXUS ZERO está desactivado. El instituto recupera el control.")
	_update_exit_state()
	_update_hud()
	if player != null:
		player.set_physics_process(false)
	if finale_overlay != null:
		finale_overlay.visible = true
		var fade: Tween = create_tween()
		fade.tween_property(finale_overlay, "color:a", 0.92, 0.6)
	_update_boss_hud()
	_finish_final_cinematic()

func _finish_final_cinematic() -> void:
	await get_tree().create_timer(2.5, true, false, true).timeout
	if not is_inside_tree():
		return
	_complete_level()

func _update_exit_state() -> void:
	if not boss_defeated:
		return
	super._update_exit_state()

func _update_hud() -> void:
	super._update_hud()
	_update_boss_hud()
	if hud_objective == null:
		return
	var phase_number: int = 1
	if station_completed.size() > 0 and station_completed[0]:
		phase_number = 2
	if station_completed.size() > 1 and station_completed[1]:
		phase_number = 3
	if station_completed.size() > 2 and station_completed[2]:
		phase_number = 4
	hud_objective.text = "ETAPA %d/4 · CÉLULAS %d/2 · GENERADOR %s · CORTAFUEGOS %s" % [
		phase_number,
		recovered_cells,
		"✓" if station_completed.size() > 1 and station_completed[1] else "○",
		"✓" if station_completed.size() > 2 and station_completed[2] else "○",
	]

func _current_objective() -> String:
	if recovered_cells < 2:
		return "Etapa 1/4 · cambia al lobo y recoge las dos células elevadas."
	if not station_completed[0]:
		return "Etapa 1/4 · confirma los módulos con el lobo en la consola central."
	if not station_completed[1]:
		return "Etapa 2/4 · restablece el generador con el técnico."
	if not station_completed[2]:
		return "Etapa 3/4 · resuelve el cortafuegos con la ingeniera."
	if not boss_defeated:
		return "Etapa 4/4 · golpea el núcleo de NEXUS cinco veces durante sus ventanas verdes."
	return "Protocolo Zero detenido · sistemas humanos restablecidos."

func _update_boss_hud() -> void:
	if boss_status_label == null:
		return
	if boss_defeated:
		boss_status_label.text = "NEXUS ZERO DESACTIVADO · FINALIZANDO SECUENCIA"
		boss_status_label.add_theme_color_override("font_color", Color("#79f1ac"))
		return
	if boss_guardian != null and is_instance_valid(boss_guardian):
		boss_status_label.text = str(boss_guardian.call("get_status_text"))
		var status_color: Color = Color("#ffb255") if str(boss_status_label.text).begins_with("¡ALERTA") else Color("#d7e6ef")
		if str(boss_status_label.text).begins_with("VENTANA ABIERTA"):
			status_color = Color("#79f1ac")
		boss_status_label.add_theme_color_override("font_color", status_color)

func _boss_panel_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.09, 0.93)
	style.border_color = Color("#b83858")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 9.0
	style.content_margin_right = 9.0
	style.content_margin_top = 7.0
	style.content_margin_bottom = 7.0
	return style
