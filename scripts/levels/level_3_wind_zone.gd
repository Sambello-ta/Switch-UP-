extends Area2D

@export var wind_force: Vector2 = Vector2(220.0, -70.0)
@export var zone_size: Vector2 = Vector2(170.0, 120.0)

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape_node: CollisionShape2D = CollisionShape2D.new()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = zone_size
	shape_node.shape = rectangle
	add_child(shape_node)
	queue_redraw()

func _physics_process(_delta: float) -> void:
	for body: Node2D in get_overlapping_bodies():
		if body.has_method("apply_environmental_force"):
			body.call("apply_environmental_force", wind_force)

func _draw() -> void:
	var direction: Vector2 = wind_force.normalized()
	var center: Vector2 = Vector2.ZERO
	var color: Color = Color(0.39, 0.84, 1.0, 0.74)
	for index: int in range(4):
		var row_y: float = -zone_size.y * 0.36 + float(index) * zone_size.y * 0.24
		var start: Vector2 = Vector2(-zone_size.x * 0.4, row_y)
		var finish: Vector2 = start + direction * minf(zone_size.x * 0.62, 95.0)
		draw_line(start, finish, color, 2.0, false)
		draw_line(finish, finish - direction.rotated(0.65) * 10.0, color, 2.0, false)
		draw_line(finish, finish - direction.rotated(-0.65) * 10.0, color, 2.0, false)
