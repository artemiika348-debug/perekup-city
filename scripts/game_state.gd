extends Node

signal money_changed(amount: int)
signal status_changed(message: String)

const STARTING_MONEY := 25000
const GOAL_MONEY := 180000000
const CAR_PRICE := 18000
const CAR_SELL_PRICE := 22500

var money: int = STARTING_MONEY
var bank_balance: int = 0
var bank_transactions: Array[Dictionary] = []
var has_car := false
var owned_phones: Array[Dictionary] = []
var completed_orders: Array[String] = []
var parts_inventory: Dictionary = {}
var car_condition: int = 55
var car_repair_step: int = 0
var active_workshop := "phone"
var school_day := 1
var attended_today := false
var skipped_days := 0
var vehicle_node: Node3D

func _ready() -> void:
	_load_game()

func deposit_to_bank(amount: int) -> bool:
	if amount <= 0 or amount > money:
		return false
	money -= amount
	bank_balance += amount
	_record_bank_transaction("Пополнение", amount)
	money_changed.emit(money)
	_save_game()
	return true

func withdraw_from_bank(amount: int) -> bool:
	if amount <= 0 or amount > bank_balance:
		return false
	bank_balance -= amount
	money += amount
	_record_bank_transaction("Снятие", amount)
	money_changed.emit(money)
	_save_game()
	return true

func bank_transfer(amount: int, recipient: String) -> bool:
	if amount <= 0 or amount > bank_balance:
		return false
	bank_balance -= amount
	_record_bank_transaction("Перевод: " + recipient, -amount)
	_save_game()
	return true

func _record_bank_transaction(label: String, amount: int) -> void:
	bank_transactions.push_front({"label": label, "amount": amount, "date": "Сегодня"})
	while bank_transactions.size() > 30:
		bank_transactions.pop_back()

func buy_part(part_id: String, price: int, quantity: int = 1) -> bool:
	var total := price * quantity
	if quantity <= 0 or price <= 0 or money < total:
		return false
	money -= total
	parts_inventory[part_id] = int(parts_inventory.get(part_id, 0)) + quantity
	money_changed.emit(money)
	_save_game()
	return true

func consume_part(part_id: String) -> bool:
	var count := int(parts_inventory.get(part_id, 0))
	if count <= 0:
		return false
	parts_inventory[part_id] = count - 1
	_save_game()
	return true

func buy_phone(phone: Dictionary) -> bool:
	var price := int(phone.get("price", 0))
	if price <= 0 or money < price:
		return false
	money -= price
	var copy := phone.duplicate(true)
	copy["repair_step"] = 0
	copy["repair_done"] = false
	owned_phones.append(copy)
	money_changed.emit(money)
	_save_game()
	return true

func dismantle_phone(index: int) -> Dictionary:
	if index < 0 or index >= owned_phones.size():
		return {}
	var phone: Dictionary = owned_phones[index]
	owned_phones.remove_at(index)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var payout := int(phone.get("price", 0) * rng.randf_range(0.18, 0.48))
	var quality := "Хорошие детали" if payout > int(phone.get("price", 0) * 0.32) else "Часть деталей неисправна"
	add_money(payout)
	_save_game()
	return {"payout": payout, "quality": quality, "model": str(phone.get("title", "Телефон"))}

func advance_phone_repair(index: int) -> Dictionary:
	if index < 0 or index >= owned_phones.size():
		return {"ok": false, "message": "Телефон не найден."}
	var phone: Dictionary = owned_phones[index]
	var steps: Array[Dictionary] = [
		{"label":"Внешний осмотр и диагностика симптомов","part":"","condition":5},
		{"label":"Прогреть корпус, открыть крышку медиатором и отключить батарею","part":"tool_kit","condition":5},
		{"label":"Проверить шлейфы, разъёмы и плату под увеличением","part":"","condition":5},
		{"label":"Заменить экран, аккумулятор или разъём зарядки","part":"phone_part","condition":25},
		{"label":"Очистить контакты от пыли и окисления","part":"cleaner","condition":10},
		{"label":"Нанести клей, установить уплотнитель и собрать корпус","part":"adhesive","condition":10},
		{"label":"Проверить зарядку, звук, камеры, сенсор и сеть","part":"","condition":15}
	]
	var step := int(phone.get("repair_step", 0))
	if step >= steps.size():
		return {"ok": false, "message": "Телефон уже полностью обслужен."}
	var task: Dictionary = steps[step]
	var part_id := str(task.part)
	if not part_id.is_empty() and not consume_part(part_id):
		return {"ok": false, "message": "Не хватает расходника: " + part_id + ". Закажи его в магазине."}
	phone["repair_step"] = step + 1
	phone["repair_done"] = step + 1 >= steps.size()
	phone["condition_score"] = mini(100, int(phone.get("condition_score", 35)) + int(task.condition))
	owned_phones[index] = phone
	_save_game()
	return {"ok": true, "message": str(task.label), "done": bool(phone.repair_done), "score": int(phone.condition_score)}

func advance_car_repair(step: int) -> Dictionary:
	var tasks: Array[Dictionary] = [
		{"label":"Осмотр, диагностика двигателя и чтение ошибок сканером","part":"","condition":5},
		{"label":"Замена масла, масляного и воздушного фильтров","part":"oil_filter","condition":10},
		{"label":"Проверка аккумулятора, генератора и проводки","part":"car_electrics","condition":10},
		{"label":"Замена колодок и прокачка тормозной системы","part":"brake_kit","condition":15},
		{"label":"Осмотр подвески и замена изношенных деталей","part":"suspension_kit","condition":15},
		{"label":"Проверка охлаждения, ремней и утечек","part":"cooling_kit","condition":10},
		{"label":"Финальный запуск, проверка и тест-драйв","part":"","condition":10}
	]
	if step != car_repair_step or step >= tasks.size():
		return {"ok": false, "message": "Этот этап уже пройден или недоступен."}
	var task: Dictionary = tasks[step]
	if not str(task.part).is_empty() and not consume_part(str(task.part)):
		return {"ok": false, "message": "Не хватает детали: " + str(task.part) + ". Закажи её в магазине."}
	car_condition = mini(100, car_condition + int(task.condition))
	car_repair_step += 1
	_save_game()
	return {"ok": true, "message": str(task.label), "done": car_repair_step >= tasks.size(), "score": car_condition}

func complete_order(order_id: String, reward: int) -> bool:
	if completed_orders.has(order_id):
		return false
	completed_orders.append(order_id)
	add_money(reward)
	_save_game()
	return true

func can_afford(amount: int) -> bool:
	return money >= amount

func add_money(amount: int) -> void:
	money = maxi(0, money + amount)
	money_changed.emit(money)
	_save_game()

func buy_first_car() -> bool:
	if has_car:
		status_changed.emit("У тебя уже есть машина. Можно продать её автосалону.")
		return false
	if not can_afford(CAR_PRICE):
		status_changed.emit("Не хватает денег на первую машину: нужно 18 000 ₽.")
		return false
	money -= CAR_PRICE
	has_car = true
	money_changed.emit(money)
	status_changed.emit("Машина куплена! Подойди к ней и нажми E, чтобы сесть.")
	_save_game()
	return true

func sell_car() -> bool:
	if not has_car:
		status_changed.emit("У тебя пока нет машины для продажи.")
		return false
	if is_instance_valid(vehicle_node):
		vehicle_node.queue_free()
	vehicle_node = null
	has_car = false
	money += CAR_SELL_PRICE
	money_changed.emit(money)
	status_changed.emit("Машина продана за 22 500 ₽. Прибыль — 4 500 ₽.")
	_save_game()
	return true

func finish_school_day(attended: bool) -> void:
	attended_today = attended
	if attended:
		status_changed.emit("Ты посетил школу. День засчитан.")
	else:
		skipped_days += 1
		money = maxi(0, money - 500)
		money_changed.emit(money)
		status_changed.emit("Ты прогулял школу. Родители лишили тебя 500 ₽ карманных денег.")
	school_day += 1
	_save_game()

func _save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "money", money)
	config.set_value("bank", "balance", bank_balance)
	config.set_value("bank", "transactions", bank_transactions)
	config.set_value("player", "has_car", has_car)
	config.set_value("player", "owned_phones", owned_phones)
	config.set_value("orders", "completed", completed_orders)
	config.set_value("workshop", "parts", parts_inventory)
	config.set_value("workshop", "car_condition", car_condition)
	config.set_value("workshop", "car_repair_step", car_repair_step)
	config.set_value("school", "day", school_day)
	config.set_value("school", "skipped_days", skipped_days)
	config.save("user://savegame.cfg")

func _load_game() -> void:
	var config := ConfigFile.new()
	if config.load("user://savegame.cfg") != OK:
		return
	money = int(config.get_value("player", "money", STARTING_MONEY))
	bank_balance = int(config.get_value("bank", "balance", 0))
	bank_transactions = config.get_value("bank", "transactions", [])
	has_car = bool(config.get_value("player", "has_car", false))
	owned_phones = config.get_value("player", "owned_phones", [])
	completed_orders = config.get_value("orders", "completed", [])
	parts_inventory = config.get_value("workshop", "parts", {})
	car_condition = int(config.get_value("workshop", "car_condition", 55))
	car_repair_step = int(config.get_value("workshop", "car_repair_step", 0))
	school_day = int(config.get_value("school", "day", 1))
	skipped_days = int(config.get_value("school", "skipped_days", 0))
