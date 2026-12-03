extends "res://scripts/levels/role_quiz_level.gd"

const ROBOT_SCRIPT: Script = preload("res://scripts/levels/level_2_robot.gd")

func _configure_level() -> void:
	level_number = 2
	level_title = "Laboratorio de servidores"
	panorama_path = "res://assets/level_2/processed/level_2_panorama.png"
	start_position = Vector2(100.0, 476.0)
	exit_position = Vector2(2135.0, 291.0)

	# Tramos inferiores alineados a la misma cubierta pintada del panorama.
	solid_platforms = [
		Rect2(0.0, 505.0, 510.0, 18.0),
		Rect2(510.0, 505.0, 490.0, 18.0),
		Rect2(1000.0, 505.0, 740.0, 18.0)
	]
	one_way_platforms = [
		Rect2(345.0, 365.0, 490.0, 14.0),
		Rect2(769.5, 311.0, 245.0, 14.0),
		Rect2(977.0, 256.0, 466.0, 14.0),
		Rect2(1704.0, 320.0, 468.0, 14.0)
	]
	ladder_zones = [
		Rect2(553.0, 330.0, 34.0, 190.0),
		Rect2(933.0, 245.0, 34.0, 280.0),
		Rect2(1383.0, 220.0, 34.0, 310.0),
		Rect2(1718.0, 275.0, 34.0, 250.0)
	]
	hazard_zones = [Rect2(540.0, 628.0, 420.0, 48.0), Rect2(1210.0, 628.0, 500.0, 48.0)]

	_append_station("Respaldo de energía", "wolf", Vector2(250.0, 476.0), 2)
	_append_station("Consola de redes", "engineer", Vector2(1210.0, 227.0), 4)
	_append_station("Diagnóstico de racks", "tech", Vector2(1510.0, 476.0), 3)

func _build_enemies() -> void:
	_add_robot("SpiderPatrol", "res://assets/level_2/processed/spider_sheet.png", 0, Vector2(830.0, 480.0), 80.0, 0.9)
	_add_robot("WaspPatrol", "res://assets/level_2/processed/wasp_sheet.png", 0, Vector2(1330.0, 420.0), 105.0, 1.1)

func _add_robot(node_name: String, sheet_path: String, animation_row: int, spawn: Vector2, patrol_range: float, patrol_rate: float) -> void:
	var robot: Area2D = Area2D.new()
	robot.name = node_name
	robot.set_script(ROBOT_SCRIPT)
	robot.set("sprite_sheet_path", sheet_path)
	robot.set("locomotion_row", animation_row)
	robot.set("patrol_distance", patrol_range)
	robot.set("patrol_speed", patrol_rate)
	robot.set("sprite_scale", 0.3)
	robot.position = spawn
	add_child(robot)
