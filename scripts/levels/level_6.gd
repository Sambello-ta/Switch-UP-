extends "res://scripts/levels/role_quiz_level.gd"

const DRONE_SCENE: PackedScene = preload("res://scenes/levels/level_3_drone.tscn")
const ROBOT_SCRIPT: Script = preload("res://scripts/levels/level_2_robot.gd")
const SPIDER_SHEET_PATH: String = "res://assets/level_2/processed/spider_sheet.png"

func _configure_level() -> void:
	level_number = 6
	level_title = "Plaza central: núcleo de energía"
	panorama_path = "res://assets/level_6/campus_energy_plaza.png"
	start_position = Vector2(82.0, 719.0)
	exit_position = Vector2(1705.0, 719.0)

	# Recorrido de tres alturas. Las cajas pequeñas dibujan los escalones de las rampas del arte.
	solid_platforms = [Rect2(0.0, 748.0, 1774.0, 22.0)]
	one_way_platforms = [
		Rect2(0.0, 502.0, 1516.0, 16.0),
		Rect2(240.0, 299.0, 1275.0, 16.0),
		Rect2(328.0, 715.0, 55.0, 14.0),
		Rect2(360.0, 681.0, 55.0, 14.0),
		Rect2(392.0, 647.0, 55.0, 14.0),
		Rect2(424.0, 613.0, 55.0, 14.0),
		Rect2(456.0, 579.0, 55.0, 14.0),
		Rect2(488.0, 545.0, 55.0, 14.0),
		Rect2(520.0, 511.0, 55.0, 14.0),
		Rect2(920.0, 468.0, 55.0, 14.0),
		Rect2(950.0, 435.0, 55.0, 14.0),
		Rect2(980.0, 402.0, 55.0, 14.0),
		Rect2(1010.0, 369.0, 55.0, 14.0),
		Rect2(1040.0, 336.0, 55.0, 14.0),
		Rect2(1070.0, 303.0, 55.0, 14.0)
	]
	ladder_zones = [
		Rect2(401.0, 290.0, 38.0, 224.0),
		Rect2(1292.0, 488.0, 38.0, 266.0)
	]
	hazard_zones = [
		Rect2(552.0, 755.0, 92.0, 30.0),
		Rect2(1220.0, 755.0, 108.0, 30.0)
	]

	_append_station("Tablero de entrada", "wolf", Vector2(265.0, 719.0), 0)
	_append_station("Control del generador", "engineer", Vector2(730.0, 473.0), 2)
	_append_station("Unión de cables", "tech", Vector2(1165.0, 473.0), 4)
	_append_station("Relés de distribución", "engineer", Vector2(1370.0, 270.0), 3)
	_append_station("Consola del campus", "tech", Vector2(1545.0, 719.0), 2)

func _build_enemies() -> void:
	_add_drone("UpperPatrolDrone", Vector2(710.0, 270.0), 74.0, 0.75)
	_add_spider("TransformerSpider", Vector2(875.0, 473.0), 78.0)
	_add_drone("ExitServiceDrone", Vector2(1438.0, 719.0), 62.0, 0.68)

func _add_drone(node_name: String, spawn: Vector2, patrol_range: float, patrol_rate: float) -> void:
	var drone: Area2D = DRONE_SCENE.instantiate() as Area2D
	drone.name = node_name
	drone.position = spawn
	drone.set("patrol_distance", patrol_range)
	drone.set("patrol_speed", patrol_rate)
	drone.set("chase_distance", 205.0)
	drone.set("chase_speed", 118.0)
	drone.connect("player_damaged", _on_enemy_damaged)
	add_child(drone)

func _add_spider(node_name: String, spawn: Vector2, patrol_range: float) -> void:
	var spider: Area2D = Area2D.new()
	spider.name = node_name
	spider.set_script(ROBOT_SCRIPT)
	spider.set("sprite_sheet_path", SPIDER_SHEET_PATH)
	spider.set("locomotion_row", 0)
	spider.set("patrol_distance", patrol_range)
	spider.set("patrol_speed", 0.68)
	spider.set("sprite_scale", 0.28)
	spider.position = spawn
	add_child(spider)
