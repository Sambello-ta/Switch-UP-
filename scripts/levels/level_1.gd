extends "res://scripts/levels/role_quiz_level.gd"

const DRONE_SCENE: PackedScene = preload("res://scenes/levels/level_3_drone.tscn")
const ROBOT_SCRIPT: Script = preload("res://scripts/levels/level_2_robot.gd")

func _configure_level() -> void:
	level_number = 1
	level_title = "Taller universitario"
	panorama_path = "res://nivel uno/Laboratorio tecnológico ITSX en pixel art.png"
	start_position = Vector2(100.0, 511.0)
	exit_position = Vector2(2076.0, 526.0)

	# Las superficies se alinean con la cara superior visible del pasillo inferior.
	solid_platforms = [
		Rect2(0.0, 540.0, 350.0, 20.0),
		Rect2(390.0, 555.0, 170.0, 20.0),
		Rect2(650.0, 555.0, 140.0, 20.0),
		Rect2(900.0, 555.0, 220.0, 20.0),
		Rect2(1220.0, 555.0, 150.0, 20.0),
		Rect2(1380.0, 555.0, 792.0, 20.0)
	]
	one_way_platforms = [
		Rect2(191.0, 475.0, 188.0, 14.0),
		Rect2(274.0, 360.0, 116.0, 14.0),
		Rect2(395.0, 360.0, 470.0, 14.0),
		Rect2(902.5, 360.0, 235.0, 14.0),
		Rect2(1177.5, 300.0, 255.0, 14.0),
		Rect2(1440.0, 280.0, 280.0, 14.0),
		Rect2(1712.5, 290.0, 265.0, 14.0)
	]
	ladder_zones = [
		Rect2(189.0, 320.0, 42.0, 220.0),
		Rect2(714.0, 315.0, 42.0, 270.0),
		Rect2(1419.0, 280.0, 42.0, 300.0),
		Rect2(1705.0, 295.0, 42.0, 270.0)
	]
	hazard_zones = [Rect2(390.0, 616.0, 400.0, 46.0), Rect2(900.0, 616.0, 470.0, 46.0)]

	_append_station("Fusibles del taller", "wolf", Vector2(220.0, 511.0), 0)
	_append_station("Banco de pruebas", "engineer", Vector2(1010.0, 526.0), 1)
	_append_station("Tablero principal", "tech", Vector2(1710.0, 526.0), 2)

func _build_enemies() -> void:
	_add_robot("WorkshopSpider", Vector2(475.0, 530.0), 52.0, 0.72)
	var drone: Area2D = DRONE_SCENE.instantiate() as Area2D
	drone.name = "WorkshopPatrolDrone"
	drone.position = Vector2(1035.0, 526.0)
	drone.set("patrol_distance", 58.0)
	drone.set("patrol_speed", 0.8)
	drone.connect("player_damaged", _on_enemy_damaged)
	add_child(drone)

func _add_robot(node_name: String, spawn: Vector2, patrol_range: float, patrol_rate: float) -> void:
	var robot: Area2D = Area2D.new()
	robot.name = node_name
	robot.set_script(ROBOT_SCRIPT)
	robot.set("sprite_sheet_path", "res://assets/level_2/processed/spider_sheet.png")
	robot.set("locomotion_row", 0)
	robot.set("patrol_distance", patrol_range)
	robot.set("patrol_speed", patrol_rate)
	robot.set("sprite_scale", 0.24)
	robot.position = spawn
	add_child(robot)
