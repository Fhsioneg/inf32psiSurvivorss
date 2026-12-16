extends ProgressBar

func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")

	if player:
		player.health_changed.connect(update_health)

		# ustawia poczatkowe hp
		update_health(player.current_health, player.max_health)
		print("hp ustawione")

func update_health(current: float, max_hp: float) -> void:
	max_value = max_hp
	value = current
	print("hp cos robi")
