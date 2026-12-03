extends Node

const QUESTION_BANK_SCRIPT: Script = preload("res://scripts/systems/question_bank.gd")
const PLAYER_SCENE: PackedScene = preload("res://scenes/levels/player.tscn")
const STOMPABLE_ENEMY_SCRIPT: Script = preload("res://scripts/levels/stompable_enemy.gd")

var failures: Array[String] = []

func _ready() -> void:
	AudioDirector.effects_enabled = false
	call_deferred("_run_tests")

func _run_tests() -> void:
	GameManager.statistics_tracking_enabled = false
	var service: Node = QUESTION_BANK_SCRIPT.new() as Node
	service.name = "QuestionBankTestService"
	get_tree().root.add_child(service)
	await get_tree().process_frame
	if not bool(service.get("bank_ready")):
		_fail("El autoload local no cargó el banco JSON.")
		_finish()
		return
	var original_questions: Array = service.get("questions")
	for level: int in range(1, 10):
		var scene_path: String = GameManager.get_level_scene(level)
		if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
			_fail("GameManager no resuelve la escena existente del nivel %d." % level)
	if original_questions.size() != 120:
		_fail("Se esperaban 120 preguntas; encontradas: %d." % original_questions.size())
	var validation_errors: Array[String] = service.call("validate_questions", original_questions)
	if not validation_errors.is_empty():
		_fail("El banco contiene errores: " + "; ".join(validation_errors))
	for level: int in range(1, 10):
		var count: int = 0
		for question: Dictionary in original_questions:
			if _contains_level(question.get("levels", []), level):
				count += 1
		if count < 20:
			_fail("El nivel %d tiene solo %d preguntas." % [level, count])
	var required_pools: Array[Dictionary] = [
		{"level": 8, "category": "cybersecurity", "role": "wolf"},
		{"level": 8, "category": "databases", "role": "engineer"},
		{"level": 8, "category": "servers", "role": "tech"},
		{"level": 8, "category": "programming", "role": "engineer"},
		{"level": 9, "category": "maintenance", "role": "wolf"},
		{"level": 9, "category": "generation", "role": "tech"},
		{"level": 9, "category": "cybersecurity", "role": "engineer"},
	]
	for pool: Dictionary in required_pools:
		var candidate: Dictionary = service.call("get_random_question", int(pool["level"]), str(pool["category"]), str(pool["role"]))
		if candidate.is_empty():
			_fail("El Nivel %d no tiene preguntas compatibles con %s/%s." % [int(pool["level"]), str(pool["category"]), str(pool["role"])])
	if not original_questions.is_empty():
		var malformed: Dictionary = (original_questions[0] as Dictionary).duplicate(true)
		malformed["correct_option_id"] = "missing_correct_option"
		var malformed_errors: Array[String] = service.call("validate_questions", [malformed])
		if malformed_errors.is_empty():
			_fail("El validador aceptó una respuesta correcta inexistente.")
		var duplicate: Dictionary = (original_questions[0] as Dictionary).duplicate(true)
		var duplicate_errors: Array[String] = service.call("validate_questions", [original_questions[0], duplicate])
		if duplicate_errors.is_empty():
			_fail("El validador aceptó IDs duplicados.")
	service.call("set_test_seed", 20261201)
	service.call("reset_cycles")
	var wolf_first: Dictionary = service.call("get_random_question", 1, "", "wolf")
	var engineer_next: Dictionary = service.call("get_random_question", 1, "", "engineer")
	if wolf_first.get("id") == engineer_next.get("id"):
		_fail("Dos estaciones con el mismo conjunto compatible repitieron pregunta dentro del ciclo.")
	service.call("reset_cycles")
	var seen_by_level: Dictionary = {}
	var count_by_level: Dictionary = {}
	var previous_by_level: Dictionary = {}
	var correct_positions: Dictionary = {}
	for level: int in range(1, 10):
		seen_by_level[level] = {}
		count_by_level[level] = 0
	for iteration: int in range(1000):
		var level: int = (iteration % 9) + 1
		var question: Dictionary = service.call("get_random_question", level, "", "any")
		if question.is_empty():
			_fail("Selección vacía en nivel %d durante iteración %d." % [level, iteration])
			continue
		var question_id: String = str(question.get("id", ""))
		var seen: Dictionary = seen_by_level[level]
		var cycle_count: int = int(count_by_level[level])
		if seen.has(question_id):
			_fail("La pregunta %s se repitió antes de agotar el ciclo." % question_id)
		if cycle_count == 0 and previous_by_level.has(level) and previous_by_level[level] == question_id:
			_fail("La pregunta %s se repitió en el límite de ciclos." % question_id)
		seen[question_id] = true
		count_by_level[level] = cycle_count + 1
		var correct_id: String = str(question.get("correct_option_id", ""))
		var original_options: Array = question.get("options", [])
		var original_ids: Array[String] = []
		for option: Dictionary in original_options:
			original_ids.append(str(option.get("id", "")))
		var shuffled: Array[Dictionary] = service.call("shuffled_options", question)
		var shuffled_ids: Array[String] = []
		for option: Dictionary in shuffled:
			shuffled_ids.append(str(option.get("id", "")))
		if shuffled.size() != 3 or not shuffled_ids.has(correct_id) or shuffled_ids.size() != 3:
			_fail("Las opciones barajadas perdieron la respuesta correcta de %s." % question_id)
		else:
			var correct_position: int = shuffled_ids.find(correct_id)
			correct_positions[correct_position] = true
		original_ids.sort()
		shuffled_ids.sort()
		if original_ids != shuffled_ids:
			_fail("El barajado cambió las opciones del banco en %s." % question_id)
		if count_by_level[level] == 20:
			previous_by_level[level] = question_id
			seen_by_level[level] = {}
			count_by_level[level] = 0
	if correct_positions.size() != 3:
		_fail("La respuesta correcta no cambió de posición durante las pruebas aleatorias.")
	var single_question: Dictionary = (original_questions[0] as Dictionary).duplicate(true)
	var single_load_error: String = service.call("load_questions", [single_question], 57)
	if not single_load_error.is_empty():
		_fail("No se pudo cargar el fixture de una pregunta: " + single_load_error)
	else:
		var first_single: Dictionary = service.call("get_random_question", 1, "", "any")
		var second_single: Dictionary = service.call("get_random_question", 1, "", "any")
		if first_single.is_empty() or first_single.get("id") != second_single.get("id"):
			_fail("El conjunto de una sola pregunta no se reutiliza correctamente.")
	var empty_result: Dictionary = service.call("get_random_question", 9, "", "any")
	if not empty_result.is_empty():
		_fail("Un nivel fuera de rango debe devolver una pregunta vacía.")
	var empty_load_error: String = service.call("load_questions", [])
	if not empty_load_error.is_empty() or not (service.call("get_random_question", 1, "", "any") as Dictionary).is_empty():
		_fail("Un banco sin preguntas no se maneja de forma segura.")
	service.queue_free()
	await _test_character_and_combat_rules()
	await _test_level_one_question_flow()
	await _test_level_three_question_flow()
	await _test_level_seven_eight_routes()
	await _test_level_nine_boss_progression()
	_finish()

func _test_character_and_combat_rules() -> void:
	var player: CharacterBody2D = PLAYER_SCENE.instantiate() as CharacterBody2D
	get_tree().root.add_child(player)
	await get_tree().process_frame
	player.call("set_character", "wolf", false)
	var wolf_sprint_speed: float = float(player.get("sprint_speed"))
	player.call("set_tight_space", true)
	var changed_in_tight_space: bool = bool(player.call("set_character", "engineer", false))
	if changed_in_tight_space or str(player.get("active_character")) != "wolf":
		_fail("Se permitió cambiar personaje dentro de un conducto estrecho.")
	player.call("set_tight_space", false)
	player.call("take_damage")
	var health_after_hit: int = int(player.get("health"))
	player.call("set_character", "tech", false)
	if int(player.get("health")) != health_after_hit:
		_fail("Cambiar de personaje restauró resistencia indebidamente.")
	if wolf_sprint_speed <= float(player.get("sprint_speed")):
		_fail("El sprint del lobo no supera la velocidad del técnico.")
	var enemy: CharacterBody2D = CharacterBody2D.new()
	enemy.name = "CombatTestEnemy"
	enemy.position = Vector2(0.0, 50.0)
	var enemy_shape: CollisionShape2D = CollisionShape2D.new()
	var enemy_circle: CircleShape2D = CircleShape2D.new()
	enemy_circle.radius = 20.0
	enemy_shape.shape = enemy_circle
	enemy.add_child(enemy_shape)
	get_tree().root.add_child(enemy)
	var combat: RefCounted = STOMPABLE_ENEMY_SCRIPT.new() as RefCounted
	combat.call("configure", enemy, null, 2, 345.0)
	player.global_position = Vector2.ZERO
	player.velocity = Vector2(0.0, 120.0)
	player.set_meta("previous_bottom", 29.0)
	player.set_meta("descent_velocity", 120.0)
	var stomped: bool = bool(combat.call("apply_contact", player, true, 0.0))
	if not stomped or int(combat.get("health")) != 1 or player.velocity.y >= 0.0:
		_fail("El salto descendente no dañó al enemigo o no rebotó al jugador.")
	combat.call("apply_contact", player, true, 0.0)
	if int(combat.get("health")) != 1:
		_fail("El contacto repetido durante un solo rebote aplicó daño duplicado.")
	combat.call("tick", 0.3, &"walk")
	player.global_position = Vector2(35.0, 0.0)
	player.velocity = Vector2.ZERO
	player.set("invulnerability_time", 0.0)
	player.set_meta("previous_bottom", 42.0)
	player.set_meta("descent_velocity", 0.0)
	var side_stomp: bool = bool(combat.call("apply_contact", player, false, 0.0))
	if side_stomp or int(player.get("health")) >= health_after_hit:
		_fail("El contacto lateral no aplicó el daño al jugador.")
	combat.call("damage", 1)
	if bool(combat.get("alive")) or not enemy.is_in_group("stompable_enemy"):
		_fail("El enemigo no quedó derrotado al agotar su resistencia.")
	await get_tree().physics_frame
	if enemy.collision_layer != 0 or enemy.collision_mask != 0:
		_fail("Un enemigo derrotado mantuvo colisión activa durante su animación final.")
	combat.call("damage", 1)
	if int(combat.get("health")) != 0:
		_fail("Un enemigo derrotado volvió a recibir daño.")
	enemy.queue_free()
	player.queue_free()
	await get_tree().process_frame

func _test_level_one_question_flow() -> void:
	var packed: PackedScene = load("res://scenes/levels/level_1.tscn") as PackedScene
	if packed == null:
		_fail("No se pudo instanciar el Nivel 1 para la prueba de interacción.")
		return
	var level: Node2D = packed.instantiate() as Node2D
	get_tree().root.add_child(level)
	await get_tree().process_frame
	var player: CharacterBody2D = level.get("player") as CharacterBody2D
	if player == null:
		_fail("El Nivel 1 no construyó al jugador.")
		level.queue_free()
		return
	player.call("set_character", "wolf", false)
	level.set("nearby_station_index", 0)
	level.call("_try_interact")
	var overlay: Control = level.get("quiz_overlay") as Control
	if overlay == null or not overlay.visible:
		_fail("La terminal del Nivel 1 no abrió la pregunta.")
		level.queue_free()
		return
	var question: Dictionary = level.get("current_question")
	var original_prompt: String = str(question.get("prompt", ""))
	var options: Array[Dictionary] = level.get("current_display_options")
	var correct_id: String = str(level.get("current_correct_option_id"))
	var correct_index: int = -1
	var wrong_index: int = -1
	for index: int in range(options.size()):
		if str(options[index].get("id", "")) == correct_id:
			correct_index = index
		else:
			wrong_index = index
	level.call("_submit_answer", wrong_index)
	if bool((level.get("station_completed") as Array)[0]) or not overlay.visible:
		_fail("Una respuesta incorrecta completó la terminal o cerró la pregunta.")
	if str((level.get("current_question") as Dictionary).get("prompt", "")) != original_prompt:
		_fail("La pregunta cambió después de una respuesta incorrecta.")
	level.call("_submit_answer", correct_index)
	if not bool((level.get("station_completed") as Array)[0]) or overlay.visible:
		_fail("La respuesta correcta no completó exactamente la terminal.")
	level.call("_submit_answer", correct_index)
	if not bool((level.get("station_completed") as Array)[0]):
		_fail("La segunda pulsación alteró el estado de la terminal completada.")
	get_tree().paused = false
	level.queue_free()
	await get_tree().process_frame

func _test_level_three_question_flow() -> void:
	var packed: PackedScene = load("res://scenes/levels/level_3.tscn") as PackedScene
	if packed == null:
		_fail("No se pudo instanciar el Nivel 3 para la prueba de interacción.")
		return
	var level: Node2D = packed.instantiate() as Node2D
	get_tree().root.add_child(level)
	await get_tree().process_frame
	var antennas: Array = level.get("antennas")
	if antennas.is_empty():
		_fail("El Nivel 3 no construyó antenas para la prueba.")
		level.queue_free()
		return
	var antenna: Area2D = antennas[0] as Area2D
	level.call("_begin_antenna_quiz", antenna)
	var overlay: Control = level.get("quiz_overlay") as Control
	if overlay == null or not overlay.visible:
		_fail("La antena del Nivel 3 no abrió la pregunta centralizada.")
		level.queue_free()
		return
	var original_prompt: String = str((level.get("current_quiz_question") as Dictionary).get("prompt", ""))
	var options: Array[Dictionary] = level.get("current_quiz_options")
	var correct_id: String = str(level.get("current_quiz_correct_option_id"))
	var correct_index: int = -1
	var wrong_index: int = -1
	for index: int in range(options.size()):
		if str(options[index].get("id", "")) == correct_id:
			correct_index = index
		else:
			wrong_index = index
	level.call("_submit_quiz_answer", wrong_index)
	if str((level.get("current_quiz_question") as Dictionary).get("prompt", "")) != original_prompt or not overlay.visible:
		_fail("La pregunta de antena no se conservó tras un error.")
	level.call("_submit_quiz_answer", correct_index)
	if int(antenna.get("state")) != 2 or not bool((level.get("activated_antennas") as Array)[0]):
		_fail("La respuesta correcta no activó la antena una sola vez.")
	level.call("_submit_quiz_answer", correct_index)
	if int(antenna.get("state")) != 2:
		_fail("Una segunda respuesta cambió el estado de la antena completada.")
	get_tree().paused = false
	level.queue_free()
	await get_tree().process_frame

func _test_level_seven_eight_routes() -> void:
	for level_number: int in [7, 8]:
		var scene_path: String = GameManager.get_level_scene(level_number)
		var packed: PackedScene = load(scene_path) as PackedScene
		if packed == null:
			_fail("No se pudo cargar la escena del Nivel %d." % level_number)
			continue
		var level: Node2D = packed.instantiate() as Node2D
		get_tree().root.add_child(level)
		await get_tree().process_frame
		var background: Sprite2D = level.get_node_or_null("PixelArtPanorama") as Sprite2D
		var expected_name: String = "Escenario Nivel %d.png" % level_number
		if background == null or background.texture == null or not background.texture.resource_path.ends_with(expected_name):
			_fail("El Nivel %d no utiliza su panorama original." % level_number)
		var world: Vector2i = level.get("world_size")
		if world != Vector2i(2172, 724):
			_fail("El Nivel %d no adoptó las dimensiones reales de su escenario." % level_number)
		var stations: Array = level.get("station_specs")
		if stations.size() != 4:
			_fail("El Nivel %d debe tener cuatro estaciones distribuidas." % level_number)
		var ladders: Array = level.get("ladder_zones")
		var platforms: Array = level.get("one_way_platforms")
		if ladders.size() < 3 or platforms.size() < 4:
			_fail("El Nivel %d no tiene suficientes rutas verticales y pasarelas." % level_number)
		if level_number == 7 and level.get_node_or_null("SecurityWarden") == null:
			_fail("El Nivel 7 no creó su minijefe guardián.")
		if level_number == 7:
			var warden: Area2D = level.get_node_or_null("SecurityWarden") as Area2D
			if warden != null:
				if int(warden.call("get_health")) != 4 or bool(level.call("_can_interact_with_station", 3)):
					_fail("El minijefe o el bloqueo de salida del Nivel 7 no se inicializaron correctamente.")
				var test_player: CharacterBody2D = level.get("player") as CharacterBody2D
				var combat: RefCounted = warden.get("combat") as RefCounted
				if test_player != null and combat != null:
					for hit_index: int in range(4):
						test_player.global_position = warden.global_position + Vector2(0.0, -90.0)
						test_player.velocity = Vector2(0.0, 120.0)
						test_player.set_meta("previous_bottom", test_player.global_position.y + 29.0)
						test_player.set_meta("descent_velocity", 120.0)
						combat.set("contact_cooldown", 0.0)
						var stomped: bool = bool(warden.call("receive_player_contact", test_player, test_player.global_position.y + 29.0))
						if not stomped or int(warden.call("get_health")) != 3 - hit_index:
							_fail("El salto %d no dañó correctamente al guardián del Nivel 7." % (hit_index + 1))
				if not bool(level.get("mini_boss_defeated")):
					_fail("El guardián del Nivel 7 no desbloqueó la consola final al ser derrotado.")
				var completed: Array = level.get("station_completed")
				for station_index: int in range(3):
					completed[station_index] = true
				level.call("_update_exit_state")
				if bool(level.get("exit_unlocked")):
					_fail("El Nivel 7 abrió la salida antes de resolver la consola final.")
				completed[3] = true
				level.call("_update_exit_state")
				if not bool(level.get("exit_unlocked")):
					_fail("El Nivel 7 no abrió la salida al completar las credenciales y el minijefe.")
		if level_number == 8 and level.get_node_or_null("ContainmentLift") == null:
			_fail("El Nivel 8 no creó su plataforma móvil.")
		level.queue_free()
		await get_tree().process_frame
	if GameManager.presentation_mode and not GameManager.is_level_available(9):
		_fail("El modo presentación no ofrece acceso directo al Nivel 9.")

func _test_level_nine_boss_progression() -> void:
	var packed: PackedScene = load("res://scenes/levels/level_9.tscn") as PackedScene
	if packed == null:
		_fail("No se pudo instanciar el Nivel 9 para la prueba del guardián.")
		return
	var level: Node2D = packed.instantiate() as Node2D
	get_tree().root.add_child(level)
	await get_tree().process_frame
	var boss: Area2D = level.get_node_or_null("NEXUSCoreGuardian") as Area2D
	if boss == null:
		_fail("El Nivel 9 no construyó el guardián NEXUS.")
		level.queue_free()
		return
	if not boss.has_method("get_health") or not boss.has_method("set_protocol_phase"):
		_fail("El guardián NEXUS no cargó su script de combate y fases.")
		level.queue_free()
		return
	if int(boss.call("get_health")) != 5:
		_fail("NEXUS ZERO no inicia con cinco impactos de resistencia.")
	if bool(level.call("_can_interact_with_station", 1)):
		_fail("El Nivel 9 permitió activar energía antes de confirmar la recuperación de componentes.")
	var stations: Array = level.get("station_completed")
	stations[0] = true
	level.call("_on_station_completed", 0)
	stations[1] = true
	level.call("_on_station_completed", 1)
	stations[2] = true
	level.call("_on_station_completed", 2)
	if int(boss.get("protocol_phase")) != 4:
		_fail("NEXUS ZERO no pasó por las tres tareas hasta su cuarta etapa.")
	var player: CharacterBody2D = level.get("player") as CharacterBody2D
	if player != null:
		for hit_index: int in range(5):
			player.global_position = boss.global_position + Vector2(0.0, -100.0)
			player.velocity = Vector2(0.0, 120.0)
			player.set_meta("previous_bottom", player.global_position.y + 29.0)
			player.set_meta("descent_velocity", 120.0)
			boss.set("is_vulnerable", true)
			boss.set("attack_state", 3)
			boss.set("contact_cooldown", 0.0)
			var valid_stomp: bool = bool(boss.call("receive_player_contact", player, player.global_position.y + 29.0))
			if not valid_stomp or int(boss.call("get_health")) != 4 - hit_index:
				_fail("El impacto %d no se aplicó correctamente durante una ventana vulnerable." % (hit_index + 1))
		if not bool(level.get("boss_defeated")) or not bool(level.get("finale_started")):
			_fail("Cinco impactos no iniciaron la cinemática final de NEXUS ZERO.")
	get_tree().paused = false
	level.queue_free()
	await get_tree().process_frame

func _fail(message: String) -> void:
	if failures.size() < 25:
		failures.append(message)
	elif failures.size() == 25:
		failures.append("Se omitieron errores adicionales para acortar el reporte.")

func _contains_level(levels: Array, target: int) -> bool:
	for value: Variant in levels:
		if int(value) == target:
			return true
	return false

func _finish() -> void:
	GameManager.statistics_tracking_enabled = true
	var audio_director: Node = get_node_or_null("/root/AudioDirector")
	if audio_director != null and audio_director.has_method("stop_all_sfx"):
		audio_director.call("stop_all_sfx")
	if failures.is_empty():
		print("PASS: 120 preguntas; 1,000 selecciones; L1/L3; minijefe L7; elevador L8; cuatro etapas y cinco golpes de NEXUS ZERO; colisiones de enemigos derrotados.")
		get_tree().quit(0)
		return
	for message: String in failures:
		push_error(message)
	print("FAIL: %d errores en pruebas del banco." % failures.size())
	get_tree().quit(1)
