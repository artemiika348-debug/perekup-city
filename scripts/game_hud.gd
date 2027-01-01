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
