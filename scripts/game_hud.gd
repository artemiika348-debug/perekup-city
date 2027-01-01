extends CanvasLayer
class_name GameHud

var money_label: Label
var status_label: Label

func _ready() -> void:
	money_label = Label.new()
	money_label.position = Vector2(24, 58)
	money_label.add_theme_font_size_override("font_size", 24)
	add_child(money_label)
	status_label = Label.new()
	status_label.position = Vector2(24, 105)
	status_label.custom_minimum_size = Vector2(900, 45)
	status_label.add_theme_font_size_override("font_size", 20)
	add_child(status_label)
	GameState.money_changed.connect(_update_money)
	GameState.status_changed.connect(_show_status)
	_update_money(GameState.money)
	_show_status("Подойди к автосалону или школе. Наведи камеру и нажми E.")
	var action_button := Button.new()
	action_button.text = "ДЕЙСТВИЕ / ВЫЙТИ"
	action_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	action_button.position = Vector2(-250, -105)
	action_button.custom_minimum_size = Vector2(180, 62)
	action_button.add_theme_font_size_override("font_size", 18)
	action_button.pressed.connect(_on_action_pressed)
	add_child(action_button)
	var sprint_button := Button.new()
	sprint_button.text = "БЕГ"
	sprint_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	sprint_button.position = Vector2(165, -145)
	sprint_button.custom_minimum_size = Vector2(120, 62)
	sprint_button.button_down.connect(func(): Input.action_press("sprint"))
	sprint_button.button_up.connect(func(): Input.action_release("sprint"))
	add_child(sprint_button)
	var phone_button := Button.new()
	phone_button.text = "ТЕЛЕФОН"
	phone_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	phone_button.position = Vector2(-250, -185)
	phone_button.custom_minimum_size = Vector2(180, 62)
	phone_button.add_theme_font_size_override("font_size", 18)
	add_child(phone_button)
	var phone := PhoneApp.new()
	add_child(phone)
	phone_button.pressed.connect(phone.toggle)

func _update_money(amount: int) -> void:
	money_label.text = "Деньги: %s ₽   |   Цель: 180 000 000 ₽" % _format_money(amount)

func _show_status(message: String) -> void:
	status_label.text = message

func _format_money(value: int) -> String:
	var raw := str(value)
	var result := ""
	while raw.length() > 3:
		result = " " + raw.substr(raw.length() - 3) + result
		raw = raw.substr(0, raw.length() - 3)
	return raw + result


func _on_action_pressed() -> void:
	if is_instance_valid(GameState.vehicle_node) and GameState.vehicle_node.has_method("mobile_exit"):
		if GameState.vehicle_node.has_method("is_driven") and GameState.vehicle_node.is_driven():
			GameState.vehicle_node.mobile_exit()
			return
	var player := get_tree().get_first_node_in_group("player") as PlayerController
	if player != null:
		player._try_interact()
