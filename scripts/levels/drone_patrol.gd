extends Area2D

@export var patrol_distance: float = 150.0
@export var patrol_speed: float = 0.8
@export var hover_height: float = 12.0
@export var damage_interval: float = 0.8

var home_position: Vector2 = Vector2.ZERO
var elapsed: float = 0.0
var last_hit_time: float = -10.0
var sprite: Sprite2D
var combat: StompableEnemy

func _ready() -> void:
	home_position = position
	collision_layer = 4
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	sprite = get_node_or_null("DroneSprite") as Sprite2D
	combat = StompableEnemy.new()
	combat.configure(self, null, 1, 340.0)

func _exit_tree() -> void:
	if combat != null:
		combat.dispose()

func _process(delta: float) -> void:
	if combat != null and not combat.tick(delta, &"idle"):
		return
	if combat != null and not combat.alive:
		return
	elapsed += delta
	position.x = home_position.x + sin(elapsed * patrol_speed) * patrol_distance
	position.y = home_position.y + sin(elapsed * patrol_speed * 1.7) * hover_height
	if sprite != null and absf(cos(elapsed * patrol_speed)) > 0.05:
		sprite.flip_h = cos(elapsed * patrol_speed) < 0.0

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or not body is CharacterBody2D or combat == null or not combat.alive:
		return
	var stomped: bool = combat.apply_contact(body as CharacterBody2D, true, 0.0)
	if stomped:
		return
	if Time.get_ticks_msec() * 0.001 - last_hit_time < damage_interval:
		return
	last_hit_time = Time.get_ticks_msec() * 0.001

func receive_player_contact(player: CharacterBody2D, _previous_bottom: float) -> bool:
	if combat == null:
		return false
	return combat.apply_contact(player, float(player.get_meta("descent_velocity", player.velocity.y)) > 0.0, 0.0)

func take_stomp_damage(amount: int = 1) -> void:
	if combat != null:
		combat.damage(amount)
