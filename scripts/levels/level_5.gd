extends "res://scripts/levels/role_quiz_level.gd"

const DRONE_SCENE: PackedScene = preload("res://scenes/levels/level_3_drone.tscn")

func _configure_level() -> void:
	level_number = 5
	level_title = "Cafetería a oscuras"
	panorama_path = "res://assets/level_5/cafeteria_blackout_panorama.png"
	start_position = Vector2(90.0, 581.0)
	exit_position = Vector2(2100.0, 581.0)

	# Piso continuo; las chispas del panorama se corresponden con dos zonas de daño.
	solid_platforms = [Rect2(0.0, 611.0, 2172.0, 24.0)]
	one_way_platforms = [
		Rect2(42.0, 150.0, 406.0, 18.0),
		Rect2(550.0, 150.0, 1580.0, 18.0),
		Rect2(224.0, 296.0, 1813.0, 18.0),
		Rect2(1128.0, 434.0, 500.0, 18.0),
		Rect2(312.0, 502.0, 440.0, 14.0)
	]
	ladder_zones = [
		Rect2(452.0, 190.0, 42.0, 165.0),
		Rect2(1055.0, 430.0, 42.0, 170.0),
		Rect2(1665.0, 295.0, 42.0, 165.0)
	]
	hazard_zones = [
		Rect2(565.0, 620.0, 82.0, 34.0),
		Rect2(1700.0, 620.0, 92.0, 34.0)
	]

	_append_station("Centro de fusibles", "wolf", Vector2(220.0, 581.0), 0)
	_append_station("Control de emergencia", "engineer", Vector2(1190.0, 267.0), 2)
	_append_station("Diagnóstico de cocina", "tech", Vector2(1850.0, 581.0), 1)

func _build_enemies() -> void:
	var drone: Area2D = DRONE_SCENE.instantiate() as Area2D
	drone.name = "CafeteriaServiceDrone"
	drone.position = Vector2(850.0, 581.0)
	drone.set("patrol_distance", 82.0)
	drone.set("patrol_speed", 0.72)
	drone.set("chase_distance", 190.0)
	drone.set("chase_speed", 112.0)
	drone.connect("player_damaged", _on_enemy_damaged)
	add_child(drone)
