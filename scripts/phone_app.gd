extends CanvasLayer
class_name PhoneApp

const LISTINGS := [
	{"id": 1, "title": "ВАЗ 2114, 2008", "price": 145000, "mileage": 182000, "condition": "На ходу, есть ржавчина", "seller": "Сергей", "phone": "+7 900 111-22-33", "history": "2 владельца, ДТП не указаны", "faults": "Проверить пороги и сцепление", "color": "Серебристый"},
	{"id": 2, "title": "Ford Focus, 2012", "price": 390000, "mileage": 146000, "condition": "Хорошее, косметические дефекты", "seller": "Антон", "phone": "+7 900 222-33-44", "history": "3 владельца, записи обслуживания есть", "faults": "Следы окраса на заднем крыле", "color": "Синий"},
	{"id": 3, "title": "Kia Rio, 2015", "price": 615000, "mileage": 121000, "condition": "Хорошее", "seller": "Марина", "phone": "+7 900 333-44-55", "history": "1 владелец, обслуживание у дилера", "faults": "Нужна диагностика подвески", "color": "Белый"},
	{"id": 4, "title": "Volkswagen Polo, 2011", "price": 325000, "mileage": 198000, "condition": "Среднее", "seller": "Илья", "phone": "+7 900 444-55-66", "history": "4 владельца, история неполная", "faults": "Есть подозрение на скрученный пробег", "color": "Чёрный"},
	{"id": 5, "title": "Renault Logan, 2014", "price": 280000, "mileage": 163000, "condition": "На ходу", "seller": "Олег", "phone": "+7 900 555-66-77", "history": "2 владельца", "faults": "Небольшие вложения в тормоза", "color": "Красный"}
]

var root: Control
var content: VBoxContainer
var search: LineEdit
var selected: Dictionary = {}
var current_tab := "Объявления"
var conversations: Dictionary = {}
var mail_items: Array[Dictionary] = [
	{"from": "АвтоПроверка", "subject": "Добро пожаловать", "body": "Проверяй историю и состояние автомобилей перед покупкой. Данные в прототипе игровые."},
	{"from": "Мама", "subject": "Не забудь про школу", "body": "Сегодня учебный день. Не опаздывай на уроки!"}
]

func _ready() -> void:
	add_to_group("phone_app")
	_load_phone()
	_build_shell()
	show_tab("Объявления")

func _build_shell() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.visible = false
	add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.62)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-330, -330)
	panel.custom_minimum_size = Vector2(660, 660)
	root.add_child(panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	panel.add_child(outer)
	var header := HBoxContainer.new()
	outer.add_child(header)
	var brand := Label.new()
	brand.text = "МОБИЛЬНЫЙ ТЕЛЕФОН"
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.add_theme_font_size_override("font_size", 22)
	header.add_child(brand)
	var close := Button.new()
	close.text = "Закрыть ✕"
	close.pressed.connect(func(): root.visible = false)
	header.add_child(close)
	var tabs := HBoxContainer.new()
	outer.add_child(tabs)
	for tab in ["Объявления", "Сообщения", "Почта"]:
		var button := Button.new()
		button.text = tab
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(show_tab.bind(tab))
		tabs.add_child(button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	scroll.add_child(content)

func toggle() -> void:
	root.visible = not root.visible
	if root.visible:
		show_tab(current_tab)

func _clear_content() -> void:
	for child in content.get_children():
		child.queue_free()

func show_tab(tab: String) -> void:
	current_tab = tab
	_clear_content()
	match tab:
		"Объявления":
			_show_listings()
		"Сообщения":
			_show_messages()
		"Почта":
			_show_mail()

func _show_listings() -> void:
	var heading := Label.new()
	heading.text = "АвтоМаркет — объявления автомобилей"
	heading.add_theme_font_size_override("font_size", 19)
	content.add_child(heading)
	search = LineEdit.new()
	search.placeholder_text = "Поиск: марка, модель или продавец"
	search.text_changed.connect(_filter_listings)
	content.add_child(search)
	var hint := Label.new()
	hint.text = "Нажми на объявление, чтобы посмотреть детали и написать продавцу."
	content.add_child(hint)
	_render_listing_rows(LISTINGS)

func _filter_listings(query: String) -> void:
	var filtered: Array[Dictionary] = []
	for listing in LISTINGS:
		var haystack := (str(listing.title) + " " + str(listing.seller) + " " + str(listing.condition)).to_lower()
		if query.strip_edges().is_empty() or haystack.contains(query.to_lower()):
			filtered.append(listing)
	_render_listing_rows(filtered)

func _render_listing_rows(items: Array) -> void:
	for child in content.get_children():
		if child != search and child != null:
			if child is Label and (child.text.begins_with("АвтоМаркет") or child.text.begins_with("Нажми")):
				continue
			child.queue_free()
	for listing in items:
		var button := Button.new()
		button.text = "%s\n%s ₽   •   %s км   •   Продавец: %s" % [listing.title, _money(int(listing.price)), _money(int(listing.mileage)), listing.seller]
		button.custom_minimum_size.y = 68
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_open_listing.bind(listing))
		content.add_child(button)
	if items.is_empty():
		var empty := Label.new()
		empty.text = "Ничего не найдено."
		content.add_child(empty)

func _open_listing(listing: Dictionary) -> void:
	selected = listing
	_clear_content()
	var title := Label.new()
	title.text = str(listing.title)
	title.add_theme_font_size_override("font_size", 24)
	content.add_child(title)
	var details := Label.new()
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.text = "Цена: %s ₽\nПробег: %s км\nСостояние: %s\nЦвет: %s\nПродавец: %s (%s)\nИстория: %s\nЧто проверить: %s" % [_money(int(listing.price)), _money(int(listing.mileage)), listing.condition, listing.color, listing.seller, listing.phone, listing.history, listing.faults]
	content.add_child(details)
	var check := Button.new()
	check.text = "ПРОВЕРИТЬ АВТОМОБИЛЬ"
	check.pressed.connect(_show_check_report)
	content.add_child(check)
	var message := Button.new()
	message.text = "НАПИСАТЬ ПРОДАВЦУ"
	message.pressed.connect(_open_chat.bind(str(listing.seller)))
	content.add_child(message)
	var offer := Button.new()
	offer.text = "ТОРГОВАТЬСЯ / ПРЕДЛОЖИТЬ ЦЕНУ"
	offer.pressed.connect(_show_offer_input)
	content.add_child(offer)
	var buy := Button.new()
	buy.text = "КУПИТЬ ЗА %s ₽" % _money(int(listing.price))
	buy.pressed.connect(_buy_selected)
	content.add_child(buy)
	var back := Button.new()
	back.text = "← К объявлениям"
	back.pressed.connect(show_tab.bind("Объявления"))
	content.add_child(back)

func _show_check_report() -> void:
	var report := AcceptDialog.new()
	report.title = "Отчёт проверки автомобиля"
	report.dialog_text = "Игровая проверка: %s\nИстория: %s\nОбнаруженные риски: %s\n\nЭто внутриигровая информация, а не реальная проверка по базам ГИБДД." % [selected.title, selected.history, selected.faults]
	add_child(report)
	report.popup_centered()

func _buy_selected() -> void:
	var price := int(selected.price)
	if GameState.has_car:
		_show_notice("У тебя уже есть машина. Сначала продай её.")
		return
	if GameState.money < price:
		_show_notice("Не хватает денег. Нужно ещё %s ₽." % _money(price - GameState.money))
		return
	GameState.add_money(-price)
	GameState.has_car = true
	var car := VehicleController.new()
	car.name = str(selected.title)
	get_tree().current_scene.add_child(car)
	car.global_position = Vector3(8, 0.8, 8)
	GameState.vehicle_node = car
	GameState._save_game()
	GameState.status_changed.emit("Куплена машина: %s" % selected.title)
	_show_notice("Поздравляем! Ты купил %s. Теперь найди покупателя и продай дороже." % selected.title)

func _show_messages() -> void:
	var heading := Label.new()
	heading.text = "Сообщения с продавцами"
	heading.add_theme_font_size_override("font_size", 20)
	content.add_child(heading)
	if conversations.is_empty():
		var empty := Label.new()
		empty.text = "Пока нет переписок. Открой объявление и нажми «Написать продавцу»."
		content.add_child(empty)
	for seller in conversations:
		var button := Button.new()
		button.text = str(seller) + " — " + str(conversations[seller].size()) + " сообщений"
		button.pressed.connect(_open_chat.bind(str(seller)))
		content.add_child(button)

func _open_chat(seller: String) -> void:
	if not conversations.has(seller):
		conversations[seller] = [{"from": seller, "text": "Здравствуйте! Машина ещё продаётся. Готов ответить на вопросы."}]
	_clear_content()
	var heading := Label.new()
	heading.text = "Чат с " + seller
	heading.add_theme_font_size_override("font_size", 22)
	content.add_child(heading)
	for item in conversations[seller]:
		var line := Label.new()
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.text = "%s: %s" % [item.from, item.text]
		content.add_child(line)
	var input := LineEdit.new()
	input.placeholder_text = "Напиши сообщение или предложи цену..."
	content.add_child(input)
	var send := Button.new()
	send.text = "ОТПРАВИТЬ"
	send.pressed.connect(_send_message.bind(seller, input))
	content.add_child(send)
	var back := Button.new()
	back.text = "← К сообщениям"
	back.pressed.connect(show_tab.bind("Сообщения"))
	content.add_child(back)

func _send_message(seller: String, input: LineEdit) -> void:
	var message := input.text.strip_edges()
	if message.is_empty():
		return
	conversations[seller].append({"from": "Ты", "text": message})
	var reply := "Понял, спасибо за предложение. Давай обсудим при встрече."
	if message.to_lower().contains("цена") or message.to_lower().contains("скид"):
		reply = "Небольшой торг возможен. Предложи конкретную сумму."
	conversations[seller].append({"from": seller, "text": reply})
	_save_phone()
	_open_chat(seller)

func _show_mail() -> void:
	var heading := Label.new()
	heading.text = "Почта"
	heading.add_theme_font_size_override("font_size", 22)
	content.add_child(heading)
	for mail in mail_items:
		var button := Button.new()
		button.text = "%s\n%s" % [mail.from, mail.subject]
		button.custom_minimum_size.y = 58
		button.pressed.connect(_open_mail.bind(mail))
		content.add_child(button)

func _open_mail(mail: Dictionary) -> void:
	_clear_content()
	var title := Label.new()
	title.text = str(mail.subject)
	title.add_theme_font_size_override("font_size", 22)
	content.add_child(title)
	var sender := Label.new()
	sender.text = "От: " + str(mail.from)
	content.add_child(sender)
	var body := Label.new()
	body.text = str(mail.body)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(body)
	var back := Button.new()
	back.text = "← В почту"
	back.pressed.connect(show_tab.bind("Почта"))
	content.add_child(back)

func _show_notice(message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.dialog_text = message
	add_child(dialog)
	dialog.popup_centered()

func _money(value: int) -> String:
	var raw := str(value)
	var result := ""
	while raw.length() > 3:
		result = " " + raw.substr(raw.length() - 3) + result
		raw = raw.substr(0, raw.length() - 3)
	return raw + result


func _show_offer_input() -> void:
	var input := LineEdit.new()
	input.placeholder_text = "Твоя цена в рублях"
	content.add_child(input)
	var submit := Button.new()
	submit.text = "ОТПРАВИТЬ ПРЕДЛОЖЕНИЕ"
	submit.pressed.connect(_submit_offer.bind(input))
	content.add_child(submit)

func _submit_offer(input: LineEdit) -> void:
	var offer_price := int(input.text)
	if offer_price <= 0:
		_show_notice("Введи корректную сумму.")
		return
	var seller := str(selected.seller)
	if not conversations.has(seller):
		conversations[seller] = []
	conversations[seller].append({"from": "Ты", "text": "Предлагаю %s ₽ за автомобиль." % _money(offer_price)})
	var asking := int(selected.price)
	var reply := "Спасибо, но это слишком мало. Могу немного уступить."
	if offer_price >= int(asking * 0.9):
		reply = "Договорились! Готов продать за %s ₽. Можем встретиться." % _money(offer_price)
	elif offer_price >= int(asking * 0.8):
		reply = "Почти договорились. Давай сойдёмся на %s ₽." % _money(int(asking * 0.95))
	conversations[seller].append({"from": seller, "text": reply})
	_save_phone()
	_open_chat(seller)


func _save_phone() -> void:
	var config := ConfigFile.new()
	config.set_value("phone", "conversations", conversations)
	config.save("user://phone.cfg")

func _load_phone() -> void:
	var config := ConfigFile.new()
	if config.load("user://phone.cfg") == OK:
		conversations = config.get_value("phone", "conversations", {})
