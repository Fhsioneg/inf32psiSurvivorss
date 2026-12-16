extends CharacterBody2D
class_name EnemyBase

signal enemy_died(position: Vector2)

@export var max_health: float = 30.0
@export var move_speed: float = 80.0
@export var damage: float = 5.0
@export var xp_reward: int = 1
@export var retarget_interval: float = 0.25 # jak często odświeżać cel
@export var attack_range: float = 20.0
@export var attack_cooldown: float = 0.5

var current_health: float
var player: Node2D = null
var _retarget_timer: float = 0.0
var _contact_attack_timer: float = 0.0

@onready var agent: NavigationAgent2D = $NavigationAgent2D

func _ready() -> void:
	current_health = max_health
	add_to_group("enemy")
	player = get_tree().get_first_node_in_group("player")

	agent.path_desired_distance = 2.0
	agent.target_desired_distance = 4.0
	 #agent.avoidance_enabled = true # włącz, gdy wielu wrogów
	var col := get_node_or_null("CollisionShape2D") as CollisionShape2D
	print(name, " | scale=", scale, " | shape=", col.shape if col else null, " | r=", col.shape.radius if col and col.shape is CircleShape2D else "n/a", " | col_pos=", col.position if col else "n/a", " | disabled=", col.disabled if col else "n/a", " | mask=", collision_mask, " | motion_mode=", motion_mode)


func take_damage(amount: float) -> void:
	current_health -= amount
	queue_redraw()
	if current_health <= 0.0:
		_die()

# Rysuje pasek zdrowia
func _draw() -> void:
	var inv_scale: float = 1.0 / maxf(absf(scale.x), 0.001)
	var bar_size: Vector2 = Vector2(24.0, 3.0) * inv_scale
	var bar_pos: Vector2 = Vector2(-12.0, -14.0) * inv_scale
	var ratio: float = clampf(current_health / max_health, 0.0, 1.0)
	var border_width: float = 1.0 * inv_scale

	draw_rect(Rect2(bar_pos, bar_size), Color(0.0, 0.0, 0.0, 0.85))
	draw_rect(Rect2(bar_pos, Vector2(bar_size.x * ratio, bar_size.y)), Color(0.9, 0.2, 0.2))
	draw_rect(Rect2(bar_pos, bar_size), Color.BLACK, false, border_width)

func _die() -> void:
	enemy_died.emit(global_position)
	queue_free()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		return

	if _contact_attack_timer > 0.0:
		_contact_attack_timer -= delta
	elif global_position.distance_to(player.global_position) <= attack_range:
		if player.has_method("take_damage"):
			player.take_damage(damage)
			_contact_attack_timer = attack_cooldown

	_retarget_timer -= delta
	if _retarget_timer <= 0.0:
		_retarget_timer = retarget_interval
		agent.target_position = player.global_position

	if agent.is_navigation_finished():
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var next_pos := agent.get_next_path_position()
	var direction := global_position.direction_to(next_pos)
	velocity = direction * move_speed
	move_and_slide()
