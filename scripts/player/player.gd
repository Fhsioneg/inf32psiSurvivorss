extends CharacterBody2D

signal health_changed(current: float, max_health: float)
signal died
signal level_up(new_level: int)
signal xp_gained(amount: int)

@export var max_health: float = 100.0
@export var move_speed: float = 150.0
@export var pickup_range: float = 50.0

var current_health: float
var xp: int = 0
var level: int = 1
var xp_to_next_level: int = 10
var _is_dead = false

var invincible_time: float = 0.0
const INVINCIBILITY_DURATION := 0.5

# system ulepszeń (na później)
var owned_upgrades: Dictionary = {}
var weapons: Dictionary = {}

func _ready() -> void:
	current_health = max_health
	add_to_group("player")
	health_changed.emit(current_health, max_health)
	
func _physics_process(_delta: float) -> void:
	if invincible_time > 0.0:
		invincible_time -= _delta
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	
	move_and_slide()

func take_damage(amount: float) -> void:
	if _is_dead or invincible_time > 0.0:
		return

	invincible_time = INVINCIBILITY_DURATION
	current_health = max(current_health - amount, 0.0)
	health_changed.emit(current_health, max_health)
	queue_redraw()
	print("Player HP: ", current_health, "/", max_health)

	if current_health <= 0.0:
		_is_dead = true
		died.emit()
#		Rysuje paski zdrowia
func _draw() -> void:
	var bar_size := Vector2(128, 30)
	var bar_pos := Vector2(-64, -90)
	var ratio: float = clampf(current_health / max_health, 0.0, 1.0)
	var border_width: float = 10.0

	# Ciemne tło (widać po spadku HP)
	draw_rect(Rect2(bar_pos, bar_size), Color(0.0, 0.0, 0.0, 0.85))
	# Zielone wypełnienie HP
	draw_rect(Rect2(bar_pos, Vector2(bar_size.x * ratio, bar_size.y)), Color(0.2, 0.85, 0.3))
	# Czarna obramówka (filled = false, width = grubość)
	draw_rect(Rect2(bar_pos, bar_size), Color.BLACK, false, border_width)

func heal(amount: float) -> void:
	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)

func add_xp(amount: int) -> void:
	xp += amount
	xp_gained.emit(amount)
	while xp >= xp_to_next_level:
		xp -= xp_to_next_level
		level += 1
		xp_to_next_level = int(xp_to_next_level * 1.4)
		level_up.emit(level)
		
		
		
#test hp i xp
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		add_xp(3)
		take_damage(3)
