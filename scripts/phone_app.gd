extends CanvasLayer
class_name PhoneApp

const LISTINGS := [
	{"id": 1, "title": "ВАЗ 2114, 2008", "price": 145000, "mileage": 182000, "condition": "На ходу, есть ржавчина", "seller": "Сергей", "phone": "+7 900 111-22-33", "history": "2 владельца, ДТП не указаны", "faults": "Проверить пороги и сцепление", "color": "Серебристый"},
	{"id": 2, "title": "Ford Focus, 2012", "price": 390000, "mileage": 146000, "condition": "Хорошее, косметические дефекты", "seller": "Антон", "phone": "+7 900 222-33-44", "history": "3 владельца, записи обслуживания есть", "faults": "Следы окраса на заднем крыле", "color": "Синий"},
	{"id": 3, "title": "Kia Rio, 2015", "price": 615000, "mileage": 121000, "condition": "Хорошее", "seller": "Марина", "phone": "+7 900 333-44-55", "history": "1 владелец, обслуживание у дилера", "faults": "Нужна диагностика подвески", "color": "Белый"},
	{"id": 4, "title": "Volkswagen Polo, 2011", "price": 325000, "mileage": 198000, "condition": "Среднее", "seller": "Илья", "phone": "+7 900 444-55-66", "history": "4 владельца, история неполная", "faults": "Есть подозрение на скрученный пробег", "color": "Чёрный"},
	{"id": 5, "title": "Renault Logan, 2014", "price": 280000, "mileage": 163000, "condition": "На ходу", "seller": "Олег", "phone": "+7 900 555-66-77", "history": "2 владельца", "faults": "Небольшие вложения в тормоза", "color": "Красный"}
]

const PHONE_LISTINGS := [
	{"id":101,"kind":"phone","title":"iPhone 12, 128 ГБ","price":28500,"mileage":0,"condition":"Экран с царапинами, работает","seller":"Денис","phone":"+7 900 600-10-10","history":"Б/у, один владелец","faults":"Проверить аккумулятор и Face ID","color":"Чёрный"},
	{"id":102,"kind":"phone","title":"Samsung Galaxy S21","price":22000,"mileage":0,"condition":"Хорошее состояние","seller":"Алина","phone":"+7 900 600-20-20","history":"Коробка и кабель в комплекте","faults":"Есть выгорание экрана","color":"Фиолетовый"},
	{"id":103,"kind":"phone","title":"Xiaomi Redmi Note 11","price":8500,"mileage":0,"condition":"Не включается","seller":"Роман","phone":"+7 900 600-30-30","history":"После падения","faults":"Возможна неисправность платы","color":"Синий"}
]
const PARTS := [
	{"id":"phone_part","title":"Экран / аккумулятор / разъём (набор)","price":3200,"category":"Телефоны"},
	{"id":"tool_kit","title":"Набор отвёрток и медиаторов","price":1800,"category":"Инструменты"},
	{"id":"cleaner","title":"Изопропиловый очиститель и щётки","price":650,"category":"Расходники"},
	{"id":"adhesive","title":"Клей, проклейка и уплотнитель корпуса","price":900,"category":"Телефоны"},
	{"id":"oil_filter","title":"Масло и фильтр двигателя","price":4200,"category":"Авто"},
	{"id":"brake_kit","title":"Комплект тормозных колодок и жидкости","price":5600,"category":"Авто"},
	{"id":"suspension_kit","title":"Комплект деталей подвески","price":8900,"category":"Авто"},
	{"id":"car_electrics","title":"Автомобильные предохранители и клеммы","price":1900,"category":"Авто"},
	{"id":"cooling_kit","title":"Патрубки и охлаждающая жидкость","price":2600,"category":"Авто"}
]
const REPAIR_TASKS := [
	"Внешний осмотр и диагностика симптомов",
	"Прогреть корпус, открыть крышку медиатором и отключить батарею",
	"Проверить шлейфы, разъёмы и плату под увеличением",
	"Заменить экран, аккумулятор или разъём зарядки",
	"Очистить контакты от пыли и окисления",
	"Нанести клей, установить уплотнитель и собрать корпус",
	"Проверить зарядку, звук, камеры, сенсор и сеть"
]
const CAR_TASKS := [
	"Осмотр и диагностика двигателя сканером",
	"Замена масла и фильтров",
	"Проверка аккумулятора, генератора и проводки",
	"Замена колодок и прокачка тормозов",
	"Осмотр подвески и замена деталей",
	"Проверка охлаждения, ремней и утечек",
	"Финальный запуск и тест-драйв"
]
const ORDERS := [
	{"id":"ord_phone_01","title":"Найти iPhone 12 или новее","kind":"phone","target":"iPhone","reward":12000,"deadline":"3 игровых дня","description":"Клиент ищет исправный iPhone. Купи подходящий телефон и сдай заказ."},
	{"id":"ord_phone_02","title":"Найти Samsung Galaxy","kind":"phone","target":"Samsung","reward":8500,"deadline":"2 игровых дня","description":"Нужен Samsung Galaxy в рабочем состоянии."},
	{"id":"ord_car_01","title":"Подобрать автомобиль","kind":"car","target":"car","reward":25000,"deadline":"4 игровых дня","description":"Клиенту нужен любой автомобиль из объявлений."}
]

var root: Control
var content: VBoxContainer
var search: LineEdit
var selected: Dictionary = {}
var current_tab := "Объявления"
var conversations: Dictionary = {}
var mail_items: Array[Dictionary] = [
	{"from": "АвтоПроверка", "subject": "Добро пожаловать", "body": "Проверяй историю и состояние автомобилей перед покупкой. Данные в прототипе игровые."},
	{"from": "Мама", "subject": "Не забудь про школу", "body": "Сегодня учебный день. Не опаздывай на уроки!"},
	{"from": "Заказы", "subject": "Новые заказы доступны", "body": "Открой вкладку «Заказы». Клиенты ищут автомобили и смартфоны. Купи подходящую технику и сдай заказ за вознаграждение."}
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
	for tab in ["Объявления", "Заказы", "OZON", "Wildberries", "Мастерская", "Гараж", "Разборка", "Сообщения", "Почта", "Банк"]:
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
		"Заказы":
			_show_orders()
		"Разборка":
			_show_dismantling()
		"OZON":
			_show_parts_shop("OZON")
		"Wildberries":
			_show_parts_shop("Wildberries")
		"Мастерская":
			_show_phone_workbench()
		"Гараж":
			_show_car_garage()
		"Сообщения":
			_show_messages()
		"Почта":
			_show_mail()
		"Банк":
			_show_bank()

func _show_listings() -> void:
	var heading := Label.new()
	heading.text = "Маркет — автомобили и телефоны"
	heading.add_theme_font_size_override("font_size", 19)
	content.add_child(heading)
	search = LineEdit.new()
	search.placeholder_text = "Поиск: авто, телефон, модель или продавец"
	search.text_changed.connect(_filter_listings)
	content.add_child(search)
	var hint := Label.new()
	hint.text = "Нажми на объявление, чтобы посмотреть детали и написать продавцу."
	content.add_child(hint)
	_render_listing_rows(LISTINGS + PHONE_LISTINGS)

func _filter_listings(query: String) -> void:
	var filtered: Array[Dictionary] = []
	for listing in LISTINGS + PHONE_LISTINGS:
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
		var metric := "%s км" % _money(int(listing.mileage)) if str(listing.get("kind", "car")) == "car" else "Смартфон"
		button.text = "%s\n%s ₽   •   %s   •   Продавец: %s" % [listing.title, _money(int(listing.price)), metric, listing.seller]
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
	var is_phone := str(listing.get("kind", "car")) == "phone"
	details.text = "Цена: %s ₽\n%s\nСостояние: %s\nЦвет: %s\nПродавец: %s (%s)\nИстория: %s\nЧто проверить: %s" % [_money(int(listing.price)), "Категория: смартфон" if is_phone else "Пробег: %s км" % _money(int(listing.mileage)), listing.condition, listing.color, listing.seller, listing.phone, listing.history, listing.faults]
	content.add_child(details)
	var check := Button.new()
	check.text = "ПРОВЕРИТЬ ТЕЛЕФОН" if str(listing.get("kind", "car")) == "phone" else "ПРОВЕРИТЬ АВТОМОБИЛЬ"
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
	report.title = "Отчёт проверки устройства"
	report.dialog_text = "Игровая проверка: %s\nИстория: %s\nОбнаруженные риски: %s\n\nЭто внутриигровая информация, а не реальная техническая или юридическая проверка." % [selected.title, selected.history, selected.faults]
	add_child(report)
	report.popup_centered()

func _buy_selected() -> void:
	var price := int(selected.price)
	if str(selected.get("kind", "car")) == "phone":
		if GameState.buy_phone(selected):
			mail_items.push_front({"from":"Маркет","subject":"Покупка оформлена: " + str(selected.title),"body":"Ты купил " + str(selected.title) + ". Устройство добавлено в домашнюю мастерскую."})
			_save_phone()
			_show_notice("Телефон куплен и добавлен в инвентарь.")
		else:
			_show_notice("Не хватает денег. Нужно ещё %s ₽." % _money(maxi(0, price - GameState.money)))
		return
	if GameState.has_car:
		_show_notice("У тебя уже есть машина. Сначала продай её.")
		return
	if not GameState.can_afford(price):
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
	_show_notice("Поздравляем! Ты купил %s." % selected.title)

func open_workshop(kind: String) -> void:
	root.visible = true
	show_tab("Гараж" if kind == "car" else "Мастерская")

func _show_parts_shop(shop: String) -> void:
	var heading := Label.new()
	heading.text = shop + " — магазин запчастей"
	heading.add_theme_font_size_override("font_size", 22)
	content.add_child(heading)
	var note := Label.new()
	note.text = "Игровой магазин. Выбери деталь, оплати заказ — она сразу появится в инвентаре мастерской."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)
	for part in PARTS:
		var row := PanelContainer.new()
		var layout := VBoxContainer.new()
		row.add_child(layout)
		var title := Label.new()
		title.text = str(part.title) + " • " + str(part.category)
		layout.add_child(title)
		var buy := Button.new()
		buy.text = "ЗАКАЗАТЬ ЗА %s ₽" % _money(int(part.price))
		buy.pressed.connect(_buy_part.bind(part))
		layout.add_child(buy)
		content.add_child(row)
	var stock := Label.new()
	stock.text = "На складе: " + str(GameState.parts_inventory)
	stock.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(stock)

func _buy_part(part: Dictionary) -> void:
	if GameState.buy_part(str(part.id), int(part.price)):
		mail_items.push_front({"from":"Доставка " + current_tab,"subject":"Заказ запчасти доставлен","body":"Заказ «%s» оплачен и доставлен в мастерскую. Деталь добавлена в инвентарь." % part.title})
		_save_phone()
		_show_notice("Заказ оплачен. Деталь уже в инвентаре.")
		show_tab(current_tab)
	else:
		_show_notice("Не хватает денег или неверное количество.")

func _show_phone_workbench() -> void:
	var heading := Label.new()
	heading.text = "Рабочий стол — ремонт телефонов"
	heading.add_theme_font_size_override("font_size", 22)
	content.add_child(heading)
	var note := Label.new()
	note.text = "Принеси телефон домой, положи на рабочий стол и выполняй этапы по порядку. Для некоторых этапов нужны инструменты и запчасти."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)
	if GameState.owned_phones.is_empty():
		var empty := Label.new()
		empty.text = "Нет телефонов. Купи устройство в объявлениях."
		content.add_child(empty)
		return
	for i in range(GameState.owned_phones.size()):
		var phone: Dictionary = GameState.owned_phones[i]
		var step := int(phone.get("repair_step", 0))
		var done := bool(phone.get("repair_done", false))
		var panel := PanelContainer.new()
		var layout := VBoxContainer.new()
		panel.add_child(layout)
		var title := Label.new()
		title.text = str(phone.get("title", "Телефон")) + (" — ИСПРАВЕН" if done else " — требуется ремонт")
		layout.add_child(title)
		var progress := Label.new()
		progress.text = "Прогресс: %d / %d • Состояние: %d%%" % [step, REPAIR_TASKS.size(), int(phone.get("condition_score", 35))]
		layout.add_child(progress)
		if not done:
			var task := Label.new()
			task.text = "Следующая операция: " + REPAIR_TASKS[step]
			task.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			layout.add_child(task)
			var repair := Button.new()
			repair.text = "ВЫПОЛНИТЬ ОПЕРАЦИЮ"
			repair.pressed.connect(_repair_phone_step.bind(i))
			layout.add_child(repair)
		content.add_child(panel)

func _repair_phone_step(index: int) -> void:
	var result := GameState.advance_phone_repair(index)
	_show_notice(str(result.get("message", "Ошибка ремонта.")) + ("\nГотово! Телефон восстановлен." if bool(result.get("done", false)) else ""))
	if bool(result.get("ok", false)):
		if bool(result.get("done", false)):
			mail_items.push_front({"from":"Мастерская","subject":"Телефон успешно отремонтирован","body":"Ремонт завершён. Устройство готово к продаже или дальнейшему использованию."})
			_save_phone()
		show_tab("Мастерская")

func _show_car_garage() -> void:
	var heading := Label.new()
	heading.text = "Гараж / сарай — ремонт автомобиля"
	heading.add_theme_font_size_override("font_size", 22)
	content.add_child(heading)
	if not GameState.has_car:
		var empty := Label.new()
		empty.text = "У тебя пока нет автомобиля для ремонта."
		content.add_child(empty)
		return
	var score := Label.new()
	score.text = "Текущее техническое состояние: %d%%" % GameState.car_condition
	content.add_child(score)
	for i in range(CAR_TASKS.size()):
		var button := Button.new()
		if i < GameState.car_repair_step:
			button.text = "✓ " + CAR_TASKS[i]
			button.disabled = true
		elif i == GameState.car_repair_step:
			button.text = "ВЫПОЛНИТЬ: " + CAR_TASKS[i]
			button.pressed.connect(_repair_car_step.bind(i))
		else:
			button.text = "ЗАКРЫТО: " + CAR_TASKS[i]
			button.disabled = true
		button.custom_minimum_size.y = 48
		content.add_child(button)

func _repair_car_step(step: int) -> void:
	var result := GameState.advance_car_repair(step)
	_show_notice(str(result.get("message", "Ошибка ремонта.")) + "\nСостояние: %d%%" % int(result.get("score", GameState.car_condition)))
	if bool(result.get("ok", false)):
		show_tab("Гараж")

func _show_orders() -> void:
	var heading := Label.new()
	heading.text = "Заказы клиентов"
	heading.add_theme_font_size_override("font_size", 20)
	content.add_child(heading)
	for order in ORDERS:
		var panel := PanelContainer.new()
		var layout := VBoxContainer.new()
		panel.add_child(layout)
		var title := Label.new()
		title.text = str(order.title)
		layout.add_child(title)
		var info := Label.new()
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.text = "%s\nСрок: %s\nОплата: %s ₽" % [order.description, order.deadline, _money(int(order.reward))]
		layout.add_child(info)
		var button := Button.new()
		if GameState.completed_orders.has(str(order.id)):
			button.text = "ЗАКАЗ ВЫПОЛНЕН"
			button.disabled = true
		else:
			button.text = "СДАТЬ ЗАКАЗ"
			button.pressed.connect(_complete_order.bind(order))
		layout.add_child(button)
		content.add_child(panel)

func _complete_order(order: Dictionary) -> void:
	var found := false
	if str(order.kind) == "car":
		found = GameState.has_car
	else:
		for phone in GameState.owned_phones:
			if str(phone.get("title", "")).to_lower().contains(str(order.target).to_lower()):
				found = true
				break
	if not found:
		_show_notice("Условия заказа не выполнены. Сначала купи подходящую технику.")
		return
	if GameState.complete_order(str(order.id), int(order.reward)):
		mail_items.push_front({"from":"Заказы","subject":"Заказ выполнен — оплата получена","body":"Клиент принял заказ «%s». Начислено %s ₽." % [order.title, _money(int(order.reward))]})
		_save_phone()
		_show_notice("Заказ выполнен! Получено %s ₽." % _money(int(order.reward)))
		show_tab("Заказы")

func _show_dismantling() -> void:
	var heading := Label.new()
	heading.text = "Домашняя мастерская"
	heading.add_theme_font_size_override("font_size", 22)
	content.add_child(heading)
	var note := Label.new()
	note.text = "Ты дома. Выбери купленный телефон, чтобы разобрать его и продать пригодные детали. Разборка необратима."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)
	if GameState.owned_phones.is_empty():
		var empty := Label.new()
		empty.text = "Телефонов для разборки пока нет. Купи устройство в объявлениях."
		content.add_child(empty)
		return
	for i in range(GameState.owned_phones.size()):
		var phone: Dictionary = GameState.owned_phones[i]
		var button := Button.new()
		button.text = "РАЗОБРАТЬ: %s" % str(phone.get("title", "Телефон"))
		button.custom_minimum_size.y = 56
		button.pressed.connect(_dismantle_phone.bind(i))
		content.add_child(button)

func _dismantle_phone(index: int) -> void:
	var result := GameState.dismantle_phone(index)
	if result.is_empty():
		_show_notice("Не удалось разобрать устройство.")
		return
	mail_items.push_front({"from":"Домашняя мастерская","subject":"Разборка завершена","body":"%s разобран. %s. Продажа деталей принесла %s ₽." % [result.model, result.quality, _money(int(result.payout))]})
	_save_phone()
	_show_notice("Разборка завершена. Получено %s ₽.\n%s" % [_money(int(result.payout)), result.quality])
	show_tab("Разборка")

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
	config.set_value("phone", "mail_items", mail_items)
	config.save("user://phone.cfg")

func _load_phone() -> void:
	var config := ConfigFile.new()
	if config.load("user://phone.cfg") == OK:
		conversations = config.get_value("phone", "conversations", {})
		mail_items = config.get_value("phone", "mail_items", mail_items)


func _show_bank() -> void:
	var hero := PanelContainer.new()
	var hero_layout := VBoxContainer.new()
	hero.add_child(hero_layout)
	var brand := Label.new()
	brand.text = "БАНК"
	brand.add_theme_font_size_override("font_size", 28)
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_layout.add_child(brand)
	var card_title := Label.new()
	card_title.text = "МОЙ СЧЁТ  •  DEBIT"
	card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_layout.add_child(card_title)
	var balance := Label.new()
	balance.text = "%s ₽" % _money(GameState.bank_balance)
	balance.add_theme_font_size_override("font_size", 34)
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_layout.add_child(balance)
	var account := Label.new()
	account.text = "Счёт •••• 4821     Владелец: Игрок"
	account.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_layout.add_child(account)
	content.add_child(hero)

	var cash_info := Label.new()
	cash_info.text = "Наличные: %s ₽" % _money(GameState.money)
	cash_info.add_theme_font_size_override("font_size", 18)
	content.add_child(cash_info)
	var amount := LineEdit.new()
	amount.placeholder_text = "Сумма в рублях"
	amount.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	content.add_child(amount)
	var buttons := HBoxContainer.new()
	content.add_child(buttons)
	var deposit := Button.new()
	deposit.text = "ПОПОЛНИТЬ"
	deposit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deposit.pressed.connect(_bank_deposit.bind(amount))
	buttons.add_child(deposit)
	var withdraw := Button.new()
	withdraw.text = "СНЯТЬ"
	withdraw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	withdraw.pressed.connect(_bank_withdraw.bind(amount))
	buttons.add_child(withdraw)
	var transfer_title := Label.new()
	transfer_title.text = "Перевод игроку"
	transfer_title.add_theme_font_size_override("font_size", 19)
	content.add_child(transfer_title)
	var recipient := LineEdit.new()
	recipient.placeholder_text = "Имя получателя"
	content.add_child(recipient)
	var transfer := Button.new()
	transfer.text = "ПЕРЕВЕСТИ"
	transfer.pressed.connect(_bank_transfer.bind(amount, recipient))
	content.add_child(transfer)
	var history_title := Label.new()
	history_title.text = "История операций"
	history_title.add_theme_font_size_override("font_size", 19)
	content.add_child(history_title)
	if GameState.bank_transactions.is_empty():
		var empty := Label.new()
		empty.text = "Операций пока нет."
		content.add_child(empty)
	else:
		for transaction in GameState.bank_transactions:
			var line := Label.new()
			var value := int(transaction.amount)
			var sign := "+" if value > 0 else ""
			line.text = "%s\n%s%s ₽" % [transaction.label, sign, _money(value)]
			content.add_child(line)
	var note := Label.new()
	note.text = "Игровой банк. Операции влияют только на виртуальные деньги персонажа."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)

func _bank_deposit(input: LineEdit) -> void:
	var amount := int(input.text)
	if GameState.deposit_to_bank(amount):
		_show_notice("Счёт пополнен на %s ₽." % _money(amount))
		show_tab("Банк")
	else:
		_show_notice("Проверь сумму и количество наличных.")

func _bank_withdraw(input: LineEdit) -> void:
	var amount := int(input.text)
	if GameState.withdraw_from_bank(amount):
		_show_notice("Снято со счёта: %s ₽." % _money(amount))
		show_tab("Банк")
	else:
		_show_notice("Недостаточно денег на счёте или неверная сумма.")

func _bank_transfer(input: LineEdit, recipient: LineEdit) -> void:
	var amount := int(input.text)
	var name := recipient.text.strip_edges()
	if name.is_empty():
		_show_notice("Укажи имя получателя.")
		return
	if GameState.bank_transfer(amount, name):
		_show_notice("Перевод %s ₽ отправлен: %s." % [_money(amount), name])
		show_tab("Банк")
	else:
		_show_notice("Недостаточно средств или неверная сумма.")
