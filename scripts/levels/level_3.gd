extends Node2D

const MAP_PATH: String = "res://assets/nivel3/fondos/azotea_telecomunicaciones.png"
const PLAYER_SCENE_PATH: String = "res://scenes/levels/player.tscn"
const CLIMBABLE_SCRIPT: Script = preload("res://scripts/levels/climbable_area.gd")
const ANTENNA_SCENE: PackedScene = preload("res://scenes/levels/level_3_antenna.tscn")
const GENERATOR_SCENE: PackedScene = preload("res://scenes/levels/level_3_generator.tscn")
const HAZARD_SCENE: PackedScene = preload("res://scenes/levels/level_3_electric_hazard.tscn")
const WIND_SCENE: PackedScene = preload("res://scenes/levels/level_3_wind_zone.tscn")
const DRONE_SCENE: PackedScene = preload("res://scenes/levels/level_3_drone.tscn")
const CYBER_WOLF_SCENE: PackedScene = preload("res://scenes/levels/level_3_cyber_wolf.tscn")
const CRATE_SCENE: PackedScene = preload("res://scenes/levels/level_3_heavy_crate.tscn")
const MOBILE_PLATFORM_SCENE: PackedScene = preload("res://scenes/levels/level_3_mobile_platform.tscn")
const EXIT_POSITION: Vector2 = Vector2(1640.0, 358.0)

const ANTENNA_POSITIONS: Array[Vector2] = [Vector2(250.0, 410.0), Vector2(1160.0, 592.0), Vector2(1530.0, 410.0)]
const ANTENNA_NAMES: Array[String] = ["Antena del sector norte", "Antena central", "Antena de enlace exterior"]
const CHARACTER_IDS: Array[String] = ["wolf", "engineer", "tech"]
var world_size: Vector2i = Vector2i(1672, 941)
var player: CharacterBody2D
var camera: Camera2D
var background_layer: Node2D
var platform_layer: Node2D
var object_layer: Node2D
var enemy_layer: Node2D
var hazard_layer: Node2D
var checkpoint_layer: Node2D
var antennas: Array[Area2D] = []
var generator: Area2D
var crate: StaticBody2D
var fuse_area: Area2D
var speed_gate_area: Area2D
var speed_gate_blocker: StaticBody2D
var speed_gate_visual: Sprite2D
var vent_area: Area2D
var moving_platform: AnimatableBody2D
var checkpoints: Array[Area2D] = []
var checkpoint_position: Vector2 = Vector2(80.0, 382.0)

var fuse_collected: bool = false
var generator_repaired: bool = false
var crate_moved: bool = false
var speed_gate_passed: bool = false
var activated_antennas: Array[bool] = [false, false, false]
var exit_unlocked: bool = false
var is_complete: bool = false
var is_paused: bool = false
var is_respawning: bool = false
var interact_held: bool = false
var current_antenna: Area2D
var current_quiz_question: Dictionary = {}
var current_quiz_options: Array[Dictionary] = []
var current_quiz_correct_option_id: String = ""
var hint_timer: float = 0.0
var hud_refresh_timer: float = 0.0

var hud_title: Label
var hud_details: Label
var hud_objective: Label
var hud_hint: Label
var quiz_overlay: Control
var quiz_question: Label
var quiz_feedback: Label
var quiz_answer_buttons: Array[Button] = []
var pause_overlay: Control
var completion_overlay: Control

func _ready() -> void:
	add_to_group("gameplay_level")
	MobileControls.action_changed.connect(_on_mobile_action_changed)
	var panorama: Texture2D = load(MAP_PATH) as Texture2D
	if panorama == null:
		push_error("No se pudo cargar el panorama de la azotea: " + MAP_PATH)
		return
	world_size = Vector2i(panorama.get_width(), panorama.get_height())
	_build_layers(panorama)
	_build_platform_collisions()
	_build_climb_areas()
	_build_player()
	_build_speed_challenge()
	_build_vent_and_fuse()
	_build_generator_and_crate()
	_build_antennas()
	_build_electrical_hazards()
	_build_wind_zones()
	_build_moving_platform()
	_build_checkpoints()
	_build_enemies()
	_build_exit()
	_build_hud()
	_update_hud()
	_set_hint("Las comunicaciones exteriores del ITSX siguen interrumpidas. Restablece energía y enlaza las tres antenas.")

func _build_layers(panorama: Texture2D) -> void:
	background_layer = Node2D.new()
	background_layer.name = "Background"
	background_layer.z_index = -10
	add_child(background_layer)
	var background: Sprite2D = Sprite2D.new()
	background.name = "TelecommunicationsRooftop"
	background.texture = panorama
	background.position = Vector2(world_size) * 0.5
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background_layer.add_child(background)
	platform_layer = Node2D.new()
	platform_layer.name = "PlatformsAndCollision"
	add_child(platform_layer)
	object_layer = Node2D.new()
	object_layer.name = "InteractablesAndDecor"
	object_layer.z_index = 2
	add_child(object_layer)
	hazard_layer = Node2D.new()
	hazard_layer.name = "ElectricalHazardsAndWind"
	hazard_layer.z_index = 2
	add_child(hazard_layer)
	enemy_layer = Node2D.new()
	enemy_layer.name = "Enemies"
	enemy_layer.z_index = 3
	add_child(enemy_layer)
	checkpoint_layer = Node2D.new()
	checkpoint_layer.name = "Checkpoints"
	checkpoint_layer.z_index = 3
	add_child(checkpoint_layer)

func _build_platform_collisions() -> void:
	# Las superficies se sitúan sobre la cara superior visible de cada cubierta del panorama.
	_add_platform("RoofNorth", Vector2(258.0, 419.0), Vector2(520.0, 18.0), false)
	# No hay una superficie física en la malla del cercado (x 512–974, y 493).
	# Se omite la colisión que dejaba al jugador caminando sobre el fondo.
	_add_platform("DishServiceDeck", Vector2(1180.0, 600.0), Vector2(530.0, 16.0), true)
	_add_platform("RoofEast", Vector2(1537.0, 413.0), Vector2(270.0, 18.0), false)
	_add_platform("LowerServiceDeck", Vector2(485.0, 733.0), Vector2(970.0, 18.0), false)
	_add_platform("LowerServiceEast", Vector2(1536.0, 733.0), Vector2(272.0, 18.0), false)
	_add_platform("MaintenancePitDeck", Vector2(1235.0, 880.0), Vector2(300.0, 16.0), true)

func _add_platform(node_name: String, center: Vector2, size: Vector2, one_way: bool) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.name = node_name
	body.position = center
	body.collision_layer = 8 if one_way else 1
	body.collision_mask = 0
	var shape_node: CollisionShape2D = CollisionShape2D.new()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = size
	shape_node.shape = rectangle
	shape_node.one_way_collision = one_way
	body.add_child(shape_node)
	platform_layer.add_child(body)

func _build_climb_areas() -> void:
	var ladder_texture: Texture2D = load("res://assets/nivel3/escaleras/escalera_vertical.png") as Texture2D
	_add_climb_area("DrawnNorthLadder", Vector2(340.0, 545.0), Vector2(38.0, 300.0), ladder_texture)
	_add_climb_area("AntennaNorthLadder", Vector2(250.0, 562.0), Vector2(38.0, 324.0), ladder_texture)
	_add_climb_area("CatwalkLadder", Vector2(955.0, 612.0), Vector2(38.0, 225.0), ladder_texture)
	_add_climb_area("EastTowerLadder", Vector2(1392.0, 550.0), Vector2(38.0, 300.0), ladder_texture)
	_add_climb_area("ServiceShaftLadder", Vector2(1165.0, 740.0), Vector2(38.0, 285.0), ladder_texture)

func _add_climb_area(node_name: String, center: Vector2, size: Vector2, texture: Texture2D) -> void:
	var ladder: Area2D = Area2D.new()
	ladder.name = node_name
	ladder.set_script(CLIMBABLE_SCRIPT)
	ladder.position = center
	ladder.collision_layer = 2
	ladder.collision_mask = 1
	var shape_node: CollisionShape2D = CollisionShape2D.new()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = size
	shape_node.shape = rectangle
	ladder.add_child(shape_node)
	platform_layer.add_child(ladder)
	if texture == null:
		return
	var sprite: Sprite2D = Sprite2D.new()
	sprite.name = node_name + "Texture"
	sprite.texture = texture
	sprite.position = center
	sprite.scale = Vector2(0.43, size.y / 322.0)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.z_as_relative = false
	sprite.z_index = -1
	object_layer.add_child(sprite)

func _build_player() -> void:
	var packed: PackedScene = load(PLAYER_SCENE_PATH) as PackedScene
	player = packed.instantiate() as CharacterBody2D
	player.name = "Player"
	player.position = checkpoint_position
	add_child(player)
	camera = player.get_node("Camera2D") as Camera2D
	camera.limit_left = 0
	camera.limit_right = world_size.x
	camera.limit_top = 0
	camera.limit_bottom = world_size.y
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.5
	camera.make_current()

func _build_speed_challenge() -> void:
	speed_gate_blocker = StaticBody2D.new()
	speed_gate_blocker.name = "SprintJumpGateBlocker"
	speed_gate_blocker.position = Vector2(470.0, 366.0)
	speed_gate_blocker.collision_layer = 1
	var block_shape: CollisionShape2D = CollisionShape2D.new()
	var block_rect: RectangleShape2D = RectangleShape2D.new()
	block_rect.size = Vector2(24.0, 90.0)
	block_shape.shape = block_rect
	speed_gate_blocker.add_child(block_shape)
	platform_layer.add_child(speed_gate_blocker)
	speed_gate_visual = Sprite2D.new()
	speed_gate_visual.name = "SprintGateVisual"
	speed_gate_visual.texture = load("res://assets/nivel3/peligros/electricidad/electricidad_barrera_vertical_01.png") as Texture2D
	speed_gate_visual.position = speed_gate_blocker.position
	speed_gate_visual.scale = Vector2(0.14, 0.36)
	speed_gate_visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	object_layer.add_child(speed_gate_visual)
	speed_gate_area = _make_area("SprintJumpChallenge", Vector2(438.0, 373.0), Vector2(42.0, 120.0), 1)
	object_layer.add_child(speed_gate_area)

func _build_vent_and_fuse() -> void:
	# El fondo ya tiene un extractor aquí; esta textura de rejilla sólo refuerza la boca baja.
	var vent_roof: StaticBody2D = StaticBody2D.new()
	vent_roof.name = "LowClearanceDuctRoof"
	vent_roof.position = Vector2(525.0, 666.0)
	vent_roof.collision_layer = 1
	var roof_shape: CollisionShape2D = CollisionShape2D.new()
	var roof_rect: RectangleShape2D = RectangleShape2D.new()
	roof_rect.size = Vector2(170.0, 14.0)
	roof_shape.shape = roof_rect
	vent_roof.add_child(roof_shape)
	platform_layer.add_child(vent_roof)
	# El sensor rebasa ambos extremos del techo para activarse antes de que el
	# personaje choque con él y permanecer activo hasta que haya salido por completo.
	vent_area = _make_area("WolfOnlyVentSpace", Vector2(525.0, 695.0), Vector2(250.0, 58.0), 1)
	vent_area.body_entered.connect(_on_vent_entered)
	vent_area.body_exited.connect(_on_vent_exited)
	object_layer.add_child(vent_area)
	var vent_texture: Texture2D = load("res://assets/nivel3/decoraciones/rejilla_ventilacion.png") as Texture2D
	if vent_texture != null:
		var vent_visual: Sprite2D = Sprite2D.new()
		vent_visual.texture = vent_texture
		vent_visual.position = Vector2(525.0, 666.0)
		vent_visual.scale = Vector2(0.72, 0.35)
		vent_visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		object_layer.add_child(vent_visual)
	fuse_area = _make_area("FuseCollectible", Vector2(565.0, 700.0), Vector2(40.0, 42.0), 1)
	var fuse_icon: Sprite2D = Sprite2D.new()
	fuse_icon.texture = load("res://assets/nivel3/objetos/bateria_fusible.png") as Texture2D
	fuse_icon.scale = Vector2(0.09, 0.09)
	fuse_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fuse_area.add_child(fuse_icon)
	object_layer.add_child(fuse_area)

func _on_vent_entered(body: Node2D) -> void:
	if body.is_in_group("player") and bool(body.call("has_ability", &"vent_access")):
		body.call("set_tight_space", true)
		_set_hint("Conducto estrecho: el lobo puede agacharse y cambiar de personaje al salir.")

func _on_vent_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.call("set_tight_space", false)

func _build_generator_and_crate() -> void:
	crate = CRATE_SCENE.instantiate() as StaticBody2D
	crate.name = "MovableMaintenanceCabinet"
	crate.position = Vector2(675.0, 679.0)
	crate.connect("moved_enough", _on_crate_moved)
	object_layer.add_child(crate)
	generator = GENERATOR_SCENE.instantiate() as Area2D
	generator.name = "MainPowerGenerator"
	generator.position = Vector2(820.0, 684.0)
	generator.connect("repaired", _on_generator_repaired)
	object_layer.add_child(generator)

func _build_antennas() -> void:
	for index: int in range(ANTENNA_POSITIONS.size()):
		var antenna: Area2D = ANTENNA_SCENE.instantiate() as Area2D
		antenna.name = "TelecomAntenna%d" % (index + 1)
		antenna.set("antenna_index", index)
		antenna.set("antenna_name", ANTENNA_NAMES[index])
		antenna.set("view_row", 0 if index != 1 else 1)
		antenna.position = ANTENNA_POSITIONS[index]
		antenna.connect("activated", _on_antenna_activated)
		object_layer.add_child(antenna)
		antennas.append(antenna)

func _build_electrical_hazards() -> void:
	_add_electrical_hazard("CatwalkBarrier", Vector2(740.0, 474.0), 0, Vector2(230.0, 44.0), Vector2(1.2, 0.38))
	_add_electrical_hazard("DishTowerVerticalDischarge", Vector2(1010.0, 530.0), 2, Vector2(48.0, 180.0), Vector2(0.38, 0.8))
	_add_electrical_hazard("LowerPlatformDischarge", Vector2(1235.0, 858.0), 3, Vector2(210.0, 42.0), Vector2(1.05, 0.32))

func _add_electrical_hazard(node_name: String, center: Vector2, row: int, size: Vector2, art_scale: Vector2) -> void:
	var hazard: Area2D = HAZARD_SCENE.instantiate() as Area2D
	hazard.name = node_name
	hazard.position = center
	hazard.set("sheet_row", row)
	hazard.set("hazard_size", size)
	hazard.set("sprite_scale", art_scale)
	hazard.connect("player_damaged", _on_hazard_damaged)
	hazard_layer.add_child(hazard)

func _build_wind_zones() -> void:
	var fan_texture: Texture2D = load("res://assets/nivel3/decoraciones/ventilador.png") as Texture2D
	if fan_texture != null:
		var fan: Sprite2D = Sprite2D.new()
		fan.texture = fan_texture
		fan.position = Vector2(486.0, 624.0)
		fan.scale = Vector2(0.46, 0.46)
		fan.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		object_layer.add_child(fan)
	var wind: Area2D = WIND_SCENE.instantiate() as Area2D
	wind.name = "NorthFanCrosswind"
	wind.position = Vector2(525.0, 632.0)
	# La corriente empuja, pero todas las clases pueden contrarrestarla para no quedar contra el gabinete.
	wind.set("wind_force", Vector2(150.0, -70.0))
	wind.set("zone_size", Vector2(190.0, 128.0))
	hazard_layer.add_child(wind)
	var second_wind: Area2D = WIND_SCENE.instantiate() as Area2D
	second_wind.name = "TowerUpdraft"
	second_wind.position = Vector2(1390.0, 505.0)
	second_wind.set("wind_force", Vector2(0.0, -310.0))
	second_wind.set("zone_size", Vector2(145.0, 180.0))
	hazard_layer.add_child(second_wind)

func _build_moving_platform() -> void:
	moving_platform = MOBILE_PLATFORM_SCENE.instantiate() as AnimatableBody2D
	moving_platform.name = "ElevatorPlatform"
	moving_platform.position = Vector2(1030.0, 710.0)
	moving_platform.set("start_position", Vector2(1030.0, 710.0))
	moving_platform.set("end_position", Vector2(135.0, -128.0))
	moving_platform.set("travel_time", 2.5)
	object_layer.add_child(moving_platform)

func _build_checkpoints() -> void:
	_add_checkpoint("VentCheckpoint", Vector2(620.0, 695.0), Vector2(650.0, 695.0))
	_add_checkpoint("GeneratorCheckpoint", Vector2(930.0, 695.0), Vector2(930.0, 695.0))
	_add_checkpoint("AntennaCheckpoint", Vector2(1350.0, 574.0), Vector2(1350.0, 563.0))
	_add_checkpoint("ExitCheckpoint", Vector2(1570.0, 382.0), Vector2(1570.0, 375.0))

func _add_checkpoint(node_name: String, center: Vector2, respawn_point: Vector2) -> void:
	var checkpoint: Area2D = _make_area(node_name, center, Vector2(42.0, 68.0), 1)
	checkpoint.body_entered.connect(_on_checkpoint_entered.bind(respawn_point, node_name))
	checkpoint_layer.add_child(checkpoint)
	checkpoints.append(checkpoint)

func _on_checkpoint_entered(body: Node2D, respawn_point: Vector2, checkpoint_name: String) -> void:
	if not body.is_in_group("player"):
		return
	if checkpoint_position.distance_to(respawn_point) > 4.0:
		checkpoint_position = respawn_point
		_set_hint("Checkpoint activado: %s." % checkpoint_name)

func _build_enemies() -> void:
	_add_drone("NorthPatrolDrone", Vector2(275.0, 323.0), 105.0, 0.9)
	_add_drone("DishPatrolDrone", Vector2(1250.0, 510.0), 115.0, 1.0)
	_add_cyber_wolf("RooftopCyberWolf", Vector2(1040.0, 563.0), 115.0)
	_add_cyber_wolf("GeneratorCyberWolf", Vector2(860.0, 695.0), 80.0)

func _add_drone(node_name: String, center: Vector2, range_x: float, speed: float) -> void:
	var drone: Area2D = DRONE_SCENE.instantiate() as Area2D
	drone.name = node_name
	drone.position = center
	drone.set("patrol_distance", range_x)
	drone.set("patrol_speed", speed)
	drone.connect("player_damaged", _on_hazard_damaged)
	enemy_layer.add_child(drone)

func _add_cyber_wolf(node_name: String, center: Vector2, patrol: float) -> void:
	var enemy: CharacterBody2D = CYBER_WOLF_SCENE.instantiate() as CharacterBody2D
	enemy.name = node_name
	enemy.position = center
	enemy.set("patrol_distance", patrol)
	enemy.connect("player_damaged", _on_hazard_damaged)
	enemy_layer.add_child(enemy)

func _build_exit() -> void:
	var door_center: Vector2 = EXIT_POSITION
	var blocker: StaticBody2D = StaticBody2D.new()
	blocker.name = "CommunicationsExitBlocker"
	blocker.position = door_center
	blocker.collision_layer = 1
	var shape_node: CollisionShape2D = CollisionShape2D.new()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = Vector2(16.0, 96.0)
	shape_node.shape = rectangle
	blocker.add_child(shape_node)
	platform_layer.add_child(blocker)
	var exit_area: Area2D = _make_area("ExitArea", door_center, Vector2(78.0, 110.0), 1)
	exit_area.body_entered.connect(_on_exit_entered)
	object_layer.add_child(exit_area)
	set_meta("exit_blocker", blocker)

func _make_area(node_name: String, center: Vector2, size: Vector2, mask: int) -> Area2D:
	var area: Area2D = Area2D.new()
	area.name = node_name
	area.position = center
	area.collision_layer = 0
	area.collision_mask = mask
	var shape_node: CollisionShape2D = CollisionShape2D.new()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = size
	shape_node.shape = rectangle
	area.add_child(shape_node)
	return area

func _process(delta: float) -> void:
	if player == null or is_complete or is_paused or quiz_overlay == null or quiz_overlay.visible:
		return
	if hint_timer > 0.0:
		hint_timer = maxf(hint_timer - delta, 0.0)
	if fuse_area != null and is_instance_valid(fuse_area) and not fuse_collected and fuse_area.overlaps_body(player):
		if bool(player.call("has_ability", &"vent_access")) and bool(player.get("crouching")):
			_collect_fuse()
		elif not bool(player.call("has_ability", &"vent_access")):
			_set_hint("Necesitas utilizar al lobo y agacharte para entrar al conducto.")
	if speed_gate_area != null and speed_gate_area.overlaps_body(player) and not speed_gate_passed:
		if bool(player.call("has_ability", &"long_sprint_jump")) and bool(player.call("is_sprinting")) and not player.is_on_floor() and player.velocity.x > 250.0:
			_open_speed_gate()
		else:
			_set_hint("Salta y cruza este tramo con el sprint del lobo.")
	var repairing: bool = false
	if generator != null and bool(generator.get("player_in_range")) and not generator_repaired and interact_held:
		if not fuse_collected:
			_set_hint("Falta el fusible recuperable dentro del conducto bajo.")
		elif not crate_moved:
			_set_hint("Desplaza el gabinete con A/D; el técnico puede moverlo más rápido.")
		elif not bool(player.call("has_ability", &"repair_generator")):
			_set_hint("Necesitas utilizar al técnico para instalar el fusible y reparar el generador.")
		else:
			repairing = true
			generator.call("advance_repair", delta, float(player.get("repair_multiplier")))
	player.call("set_repairing", repairing)
	if player.global_position.y > float(world_size.y) + 24.0:
		_apply_fall_penalty()
	if int(player.get("health")) <= 0 and not is_respawning:
		_respawn_at_checkpoint(true)
	if exit_unlocked and player.global_position.distance_to(EXIT_POSITION) < 56.0:
		_complete_level()
		return
	hud_refresh_timer -= delta
	if hud_refresh_timer <= 0.0:
		hud_refresh_timer = 0.1
		_update_hud()

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key: InputEventKey = event as InputEventKey
	if key.physical_keycode == KEY_E:
		interact_held = key.pressed
		if key.pressed and not key.echo:
			_try_interaction()
		return
	if not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_1: _select_character("wolf")
		KEY_2: _select_character("engineer")
		KEY_3: _select_character("tech")
		KEY_Q: _cycle_character()
		KEY_R: _restart_level()
		KEY_ESCAPE:
			if not is_complete:
				_toggle_pause()

func _on_mobile_action_changed(action: StringName, pressed: bool) -> void:
	if action == &"swup_interact":
		interact_held = pressed
		if pressed and not is_complete and not is_paused and quiz_overlay != null and not quiz_overlay.visible:
			_try_interaction()
		return
	if not pressed or is_complete:
		return
	match action:
		&"swup_role_1":
			_select_character("wolf")
		&"swup_role_2":
			_select_character("engineer")
		&"swup_role_3":
			_select_character("tech")
		&"swup_cycle_role":
			_cycle_character()
		&"swup_restart":
			_restart_level()
		&"swup_pause":
			_toggle_pause()

func _try_interaction() -> void:
	for antenna: Area2D in antennas:
		if not bool(antenna.get("player_in_range")) or bool(activated_antennas[int(antenna.get("antenna_index"))]):
			continue
		if not generator_repaired:
			_set_hint("Primero necesitas restablecer la energía en el generador.")
			return
		if not bool(player.call("has_ability", &"configure_antennas")):
			_set_hint("Necesitas utilizar a la ingeniera para configurar antenas.")
			return
		_begin_antenna_quiz(antenna)
		return
	if generator != null and bool(generator.get("player_in_range")) and not generator_repaired:
		if not fuse_collected:
			_set_hint("Necesitas el fusible del conducto de ventilación.")
		elif not crate_moved:
			_set_hint("Desplaza el gabinete con A/D; el técnico puede moverlo más rápido.")
		elif not bool(player.call("has_ability", &"repair_generator")):
			_set_hint("Necesitas utilizar al técnico para reparar el generador.")
		else:
			_set_hint("Mantén E para reparar el generador.")
		return
	if moving_platform != null and not bool(moving_platform.get("is_active")) and player.global_position.distance_to(moving_platform.global_position) < 130.0:
		if bool(player.call("has_ability", &"computer_terminals")):
			moving_platform.call("activate")
			_set_hint("La ingeniera activó la plataforma móvil.")
		else:
			_set_hint("Necesitas utilizar a la ingeniera para activar la plataforma móvil.")
		return
	if not speed_gate_passed:
		_set_hint("Usa al lobo: corre con SHIFT y salta el bloqueo del techo.")

func _collect_fuse() -> void:
	if fuse_collected:
		return
	fuse_collected = true
	AudioDirector.play_sfx(&"ui")
	GameManager.record_component_recovered()
	fuse_area.queue_free()
	checkpoint_position = Vector2(650.0, 695.0)
	_set_hint("Fusible recuperado. El técnico puede instalarlo en el generador.")
	_update_exit_state()
	_update_hud()

func _open_speed_gate() -> void:
	speed_gate_passed = true
	if is_instance_valid(speed_gate_blocker):
		speed_gate_blocker.queue_free()
	if is_instance_valid(speed_gate_visual):
		speed_gate_visual.queue_free()
	_set_hint("El impulso del lobo abrió el paso de la azotea.")
	_update_exit_state()

func _on_crate_moved() -> void:
	crate_moved = true
	_set_hint("Gabinete desplazado. El generador ya está accesible.")
	_update_hud()

func _on_generator_repaired() -> void:
	generator_repaired = true
	AudioDirector.play_sfx(&"repair")
	_set_hint("Generador reparado: suministro eléctrico restablecido.")
	_update_exit_state()
	_update_hud()

func _begin_antenna_quiz(antenna: Area2D) -> void:
	if quiz_overlay.visible or int(antenna.get("state")) == 2:
		return
	current_antenna = antenna
	antenna.call("set_configuring")
	current_quiz_question = QuestionBank.get_random_question(3, "", "engineer")
	current_quiz_options = QuestionBank.shuffled_options(current_quiz_question)
	current_quiz_correct_option_id = str(current_quiz_question.get("correct_option_id", ""))
	if current_quiz_question.is_empty() or current_quiz_options.size() != quiz_answer_buttons.size() or current_quiz_correct_option_id.is_empty():
		current_antenna.call("set_idle")
		current_antenna = null
		current_quiz_question.clear()
		current_quiz_options.clear()
		current_quiz_correct_option_id = ""
		_set_hint("No se pudo preparar la pregunta de red. Inténtalo de nuevo.")
		return
	quiz_question.text = str(current_quiz_question.get("prompt", "Configura el enlace de radio."))
	quiz_feedback.text = "Configura la antena para restablecer el enlace."
	for index: int in range(quiz_answer_buttons.size()):
		quiz_answer_buttons[index].text = str(current_quiz_options[index].get("text", ""))
	quiz_overlay.visible = true
	get_tree().paused = true

func _submit_quiz_answer(answer_index: int) -> void:
	if not quiz_overlay.visible or current_antenna == null or answer_index < 0 or answer_index >= current_quiz_options.size():
		return
	var selected_option_id: String = str(current_quiz_options[answer_index].get("id", ""))
	if selected_option_id != current_quiz_correct_option_id:
		AudioDirector.play_sfx(&"answer_wrong")
		quiz_feedback.text = "Respuesta incorrecta. %s Inténtalo de nuevo." % str(current_quiz_question.get("explanation", "Revisa el tema e inténtalo de nuevo."))
		return
	AudioDirector.play_sfx(&"answer_correct")
	GameManager.record_question_correct()
	var completed_antenna: Area2D = current_antenna
	_close_quiz()
	completed_antenna.call("activate")
	if exit_unlocked:
		_set_hint("Salida desbloqueada. Comunicaciones del ITSX restablecidas.")
	else:
		_set_hint("Antena activada · %d/3." % _antenna_count())

func _close_quiz() -> void:
	quiz_overlay.visible = false
	get_tree().paused = false
	if current_antenna != null and int(current_antenna.get("state")) != 2:
		current_antenna.call("set_idle")
	current_antenna = null
	current_quiz_question.clear()
	current_quiz_options.clear()
	current_quiz_correct_option_id = ""
	_update_hud()

func _on_antenna_activated(index: int) -> void:
	if index < 0 or index >= activated_antennas.size() or activated_antennas[index]:
		return
	activated_antennas[index] = true
	if _antenna_count() == activated_antennas.size():
		_set_hint("Comunicaciones restablecidas. Dirígete a la salida del extremo este.")
	_update_exit_state()
	_update_hud()

func _antenna_count() -> int:
	var count: int = 0
	for active: bool in activated_antennas:
		if active:
			count += 1
	return count

func _update_exit_state() -> void:
	if not fuse_collected or not generator_repaired or _antenna_count() < 3:
		return
	exit_unlocked = true
	var blocker: StaticBody2D = get_meta("exit_blocker") as StaticBody2D
	if is_instance_valid(blocker):
		blocker.queue_free()
	_set_hint("Salida desbloqueada. Comunicaciones del ITSX restablecidas.")

func _build_hud() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "Level3HUD"
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	var panel: PanelContainer = PanelContainer.new()
	panel.position = Vector2(14.0, 12.0)
	panel.custom_minimum_size = Vector2(575.0, 128.0)
	layer.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	panel.add_child(column)
	hud_title = Label.new()
	hud_title.text = "NIVEL 3 · TELECOMUNICACIONES"
	hud_title.add_theme_font_size_override("font_size", 19)
	column.add_child(hud_title)
	hud_details = Label.new()
	column.add_child(hud_details)
	hud_objective = Label.new()
	hud_objective.add_theme_font_size_override("font_size", 14)
	column.add_child(hud_objective)
	hud_hint = Label.new()
	hud_hint.add_theme_color_override("font_color", Color("#8cecff"))
	hud_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hud_hint)
	var controls: Label = Label.new()
	controls.text = "A/D mover · ESPACIO saltar · cae sobre drones y lobos robóticos para derrotarlos · W/S escaleras · S agacharse · E interactuar · 1/2/3/Q cambiar · SHIFT correr · ESC pausa"
	controls.position = Vector2(14.0, 687.0)
	controls.add_theme_font_size_override("font_size", 12)
	layer.add_child(controls)
	pause_overlay = _make_overlay(layer, "PAUSA", "AZOTEA ITSX · CENTRO DE TELECOMUNICACIONES", "REANUDAR", _resume, "REINICIAR NIVEL", _restart_level, "VOLVER A NIVELES", _return_to_selector)
	completion_overlay = _make_overlay(layer, "COMUNICACIONES RESTABLECIDAS", "Nivel 3 completado · Nivel 4 desbloqueado: complejo industrial abandonado.", "VOLVER AL SELECTOR", _return_to_selector, "REINICIAR NIVEL", _restart_level)
	pause_overlay.visible = false
	completion_overlay.visible = false
	_build_quiz_overlay(layer)

func _build_quiz_overlay(layer: CanvasLayer) -> void:
	quiz_overlay = ColorRect.new()
	quiz_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	quiz_overlay.color = Color(0.01, 0.02, 0.08, 0.86)
	quiz_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(quiz_overlay)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	quiz_overlay.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(620.0, 345.0)
	center.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var title: Label = Label.new()
	title.text = "CONFIGURACIÓN DE ANTENA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 23)
	column.add_child(title)
	quiz_question = Label.new()
	quiz_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quiz_question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(quiz_question)
	for index: int in range(3):
		var answer: Button = Button.new()
		answer.custom_minimum_size.y = 42.0
		answer.pressed.connect(_submit_quiz_answer.bind(index))
		column.add_child(answer)
		quiz_answer_buttons.append(answer)
	quiz_feedback = Label.new()
	quiz_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quiz_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(quiz_feedback)
	var cancel: Button = Button.new()
	cancel.text = "VOLVER A LA AZOTEA"
	cancel.pressed.connect(_close_quiz)
	column.add_child(cancel)
	quiz_overlay.visible = false

func _make_overlay(parent: CanvasLayer, title_text: String, body_text: String, primary_text: String, primary_action: Callable, secondary_text: String, secondary_action: Callable, tertiary_text: String = "", tertiary_action: Callable = Callable()) -> Control:
	var overlay: ColorRect = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.01, 0.03, 0.08, 0.86)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(overlay)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(520.0, 320.0 if not tertiary_text.is_empty() else 245.0)
	center.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	var title: Label = Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	column.add_child(title)
	var body: Label = Label.new()
	body.text = body_text
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(body)
	var primary: Button = Button.new()
	primary.text = primary_text
	primary.pressed.connect(primary_action)
	column.add_child(primary)
	var secondary: Button = Button.new()
	secondary.text = secondary_text
	secondary.pressed.connect(secondary_action)
	column.add_child(secondary)
	if not tertiary_text.is_empty() and tertiary_action.is_valid():
		var tertiary: Button = Button.new()
		tertiary.text = tertiary_text
		tertiary.custom_minimum_size.y = 44.0
		tertiary.pressed.connect(tertiary_action)
		column.add_child(tertiary)
	return overlay

func _update_hud() -> void:
	if player == null or hud_details == null:
		return
	hud_details.text = "%s · RESISTENCIA %d/4 · HABILIDAD: %s" % [str(player.call("get_character_name")), int(player.get("health")), str(player.call("get_ability_description"))]
	var generator_state: String = "ACTIVO" if generator_repaired else "SIN ENERGÍA"
	var fuse_state: String = "INSTALADO" if generator_repaired else ("RECUPERADO" if fuse_collected else "PENDIENTE")
	var gate_state: String = "SUPERADO" if speed_gate_passed else "OPCIONAL"
	hud_objective.text = "ANTENAS %d/3 · GENERADOR %s · FUSIBLE %s · IMPULSO LOBO %s" % [_antenna_count(), generator_state, fuse_state, gate_state]
	if hint_timer <= 0.0:
		hud_hint.text = _current_objective()
		for antenna: Area2D in antennas:
			var antenna_prompt: String = str(antenna.call("prompt"))
			if not antenna_prompt.is_empty():
				hud_hint.text = antenna_prompt
				break
		if generator != null:
			var generator_prompt: String = str(generator.call("prompt", fuse_collected, bool(player.call("has_ability", &"repair_generator"))))
			if not generator_prompt.is_empty() and bool(generator.get("player_in_range")):
				hud_hint.text = generator_prompt
		if not crate_moved and crate != null and player.global_position.distance_to(crate.global_position) < 145.0:
			var push_key: String = "D" if player.global_position.x < crate.global_position.x else "A"
			if bool(player.call("has_ability", &"push_heavy_objects")):
				hud_hint.text = "TÉCNICO · mantén %s para mover el gabinete rápido" % push_key
			else:
				hud_hint.text = "Mantén %s para mover el gabinete · el técnico (3) lo mueve más rápido" % push_key
		if moving_platform != null and not bool(moving_platform.get("is_active")) and player.global_position.distance_to(moving_platform.global_position) < 130.0:
			hud_hint.text = "E · ACTIVAR PLATAFORMA MÓVIL (INGENIERA)"

func _current_objective() -> String:
	if not fuse_collected:
		return "Objetivo: agáchate en el conducto y recupera el fusible con el lobo."
	if not crate_moved:
		return "Objetivo: desplaza el gabinete con A/D; el técnico lo mueve más rápido."
	if not generator_repaired:
		return "Objetivo: el técnico debe instalar el fusible y reparar el generador."
	if _antenna_count() < 3:
		return "Objetivo: usa a la ingeniera, configura las tres antenas y responde sus preguntas."
	if not speed_gate_passed:
		return "Objetivo: misión lista; el salto de sprint del lobo es opcional. Ve a la salida."
	return "Objetivo: cruza la azotea hasta la puerta de salida."

func _set_hint(message: String) -> void:
	if hud_hint == null:
		return
	hud_hint.text = message
	hint_timer = 3.0

func _select_character(character_id: String) -> void:
	if player == null or is_complete:
		return
	var selected: bool = bool(player.call("set_character", character_id))
	if not selected:
		_set_hint("No hay espacio para cambiar de personaje dentro del conducto; sal primero.")
	_update_hud()

func _cycle_character() -> void:
	var current: int = CHARACTER_IDS.find(str(player.get("active_character")))
	_select_character(CHARACTER_IDS[posmod(current + 1, CHARACTER_IDS.size())])

func _on_hazard_damaged(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.call("take_damage")
		if int(body.get("health")) <= 0:
			_respawn_at_checkpoint(true)
		else:
			_set_hint("Descarga o enemigo: busca cobertura y espera a que pase la alerta.")

func _apply_fall_penalty() -> void:
	if is_respawning or player == null:
		return
	player.call("take_damage")
	_set_hint("Caída: regresaste al último checkpoint y conservaste tus objetivos.")
	_respawn_at_checkpoint(int(player.get("health")) <= 0)

func _respawn_at_checkpoint(restore_health: bool) -> void:
	if is_respawning or player == null:
		return
	is_respawning = true
	player.global_position = checkpoint_position
	player.velocity = Vector2.ZERO
	if restore_health:
		player.call("restore_health_at_checkpoint")
	if camera != null:
		camera.reset_smoothing()
	call_deferred("_finish_respawn")

func _finish_respawn() -> void:
	is_respawning = false
	_update_hud()

func _on_exit_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if not exit_unlocked:
		_set_hint("La salida requiere fusible instalado, generador reparado y tres antenas enlazadas.")
		return
	_complete_level()

func _complete_level() -> void:
	if is_complete:
		return
	is_complete = true
	GameManager.complete_level(3)
	get_tree().paused = true
	completion_overlay.visible = true

func _toggle_pause() -> void:
	is_paused = not is_paused
	get_tree().paused = is_paused
	pause_overlay.visible = is_paused

func _resume() -> void:
	is_paused = false
	get_tree().paused = false
	pause_overlay.visible = false

func _restart_level() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _return_to_selector() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/level_selector.tscn")
