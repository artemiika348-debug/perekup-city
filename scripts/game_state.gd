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
	school_day = int(config.get_value("school", "day", 1))
	skipped_days = int(config.get_value("school", "skipped_days", 0))
