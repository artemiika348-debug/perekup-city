extends StaticBody3D
class_name SchoolGate

var choice_layer: CanvasLayer

func interact(_player: PlayerController) -> void:
	if choice_layer != null and is_instance_valid(choice_layer):
		return
	choice_layer = CanvasLayer.new()
	choice_layer.layer = 8
	get_tree().current_scene.add_child(choice_layer)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-260, -125)
	panel.custom_minimum_size = Vector2(520, 250)
	choice_layer.add_child(panel)
	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 16)
	panel.add_child(layout)
	var title := Label.new()
	title.text = "Школьный день №%d" % GameState.school_day
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	layout.add_child(title)
	var info := Label.new()
	info.text = "Пойдёшь на уроки или прогуляешь? Прогул стоит 500 ₽."
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(info)
	var attend := Button.new()
	attend.text = "ПОЙТИ НА УРОКИ"
	attend.pressed.connect(_choose.bind(true))
	layout.add_child(attend)
	var skip := Button.new()
	skip.text = "ПРОГУЛЯТЬ"
	skip.pressed.connect(_choose.bind(false))
	layout.add_child(skip)

func _choose(attended: bool) -> void:
	GameState.finish_school_day(attended)
	if choice_layer != null and is_instance_valid(choice_layer):
		choice_layer.queue_free()
	choice_layer = null
