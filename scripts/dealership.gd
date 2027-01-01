extends StaticBody3D
class_name Dealership

var player_ref: PlayerController

func interact(_player: PlayerController) -> void:
	if GameState.has_car:
		GameState.sell_car()
		return
	if GameState.buy_first_car():
		_spawn_car()

func _spawn_car() -> void:
	if is_instance_valid(GameState.vehicle_node):
		GameState.vehicle_node.queue_free()
	var car := VehicleController.new()
	car.name = "Первая машина"
	get_tree().current_scene.add_child(car)
	car.global_position = global_position + Vector3(4, 0.8, 0)
	GameState.vehicle_node = car
