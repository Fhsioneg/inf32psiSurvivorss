extends Node2D

const MAIN_MENU_SCENE: String = "res://scenes/Ui/main_menu.tscn"

var _game_over: bool = false

func _ready() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_signal("died"):
		player.died.connect(_on_player_died)

func _on_player_died() -> void:
	if _game_over:
		return
	_game_over = true
	get_tree().paused = true
	_show_death_popup()

func _show_death_popup() -> void:
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)

	var panel := PanelContainer.new()
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var label := Label.new()
	label.text = "U DIED"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)

	var ok_button := Button.new()
	ok_button.text = "OK"
	ok_button.custom_minimum_size = Vector2(120, 36)
	ok_button.pressed.connect(_on_ok_pressed)
	box.add_child(ok_button)
	ok_button.grab_focus()

func _on_ok_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
