extends ProgressBar

var player: Node

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

	if player:
		player.xp_gained.connect(_on_xp_gained)
		player.level_up.connect(_on_level_up)

		# set starting xp
		update_xp()

func _on_xp_gained(_amount: int) -> void:
	update_xp()

func _on_level_up(_new_level: int) -> void:
	update_xp()

func update_xp() -> void:
	max_value = player.xp_to_next_level
	value = player.xp
