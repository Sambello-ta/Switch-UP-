extends "res://scripts/levels/role_quiz_level.gd"

const INDUSTRIAL_ENEMY_SCRIPT: Script = preload("res://scripts/levels/level_4_enemy.gd")

func _configure_level() -> void:
	level_number = 4
	level_title = "Complejo industrial"
	panorama_path = "res://assets/nivel4/fondo/fabrica_abandonada.png"
	start_position = Vector2(82.0, 306.0)
	exit_position = Vector2(2085.0, 600.0)

	# El piso de seguridad continuo recibe al jugador si baja de una pasarela;
	# los tramos elevados siguen las plataformas visibles del arte industrial.
	solid_platforms = [
		Rect2(0.0, 335.0, 380.0, 18.0),
		Rect2(0.0, 621.0, 2172.0, 18.0)
	]
	one_way_platforms = [
		Rect2(366.0, 452.0, 440.0, 16.0),
		Rect2(812.0, 508.0, 166.0, 16.0),
		Rect2(975.0, 452.0, 704.0, 16.0),
		Rect2(1170.0, 192.0, 276.0, 16.0),
		Rect2(1509.0, 218.0, 208.0, 16.0),
		Rect2(1908.0, 294.0, 264.0, 16.0)
	]
	for index: int in range(6):
		var segment_x: float = 1688.0 + float(index) * 40.0
		var segment_top: float = 382.0 - float(index) * 13.0
		one_way_platforms.append(Rect2(segment_x - 24.0, segment_top, 48.0, 16.0))
	ladder_zones = [
		Rect2(509.0, 155.0, 34.0, 180.0),
		Rect2(1399.0, 190.0, 34.0, 175.0),
		Rect2(1520.0, 392.0, 34.0, 286.0)
	]
	hazard_zones = [Rect2(1070.0, 427.0, 120.0, 25.0)]

	_append_station("Control de pasillos", "wolf", Vector2(190.0, 306.0), 0)
	_append_station("Panel de automatización", "engineer", Vector2(1300.0, 423.0), 2)
	_append_station("Bloqueo del motor", "tech", Vector2(1800.0, 592.0), 3)

func _build_enemies() -> void:
	_add_industrial_enemy("ConveyorRobot", Vector2(620.0, 429.0), 92.0)
	_add_industrial_enemy("MotorRoomRobot", Vector2(1370.0, 429.0), 78.0)

func _add_industrial_enemy(node_name: String, spawn: Vector2, patrol_range: float) -> void:
	var enemy: CharacterBody2D = CharacterBody2D.new()
	enemy.name = node_name
	enemy.set_script(INDUSTRIAL_ENEMY_SCRIPT)
	enemy.position = spawn
	enemy.set("patrol_distance", patrol_range)
	enemy.set("patrol_speed", 48.0)
	enemy.connect("player_damaged", _on_enemy_damaged)
	add_child(enemy)
