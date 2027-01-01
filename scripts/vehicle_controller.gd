extends CharacterBody3D
class_name VehicleController

@export var acceleration := 16.0
@export var max_speed := 22.0
@export var reverse_speed := 8.0
@export var steering_speed := 1.8
@export var brake_power := 24.0

var driver: PlayerController
var camera_pivot: Node3D
var current_speed := 0.0
var gravity := 22.0

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 1.1, 3.8)
	collision.shape = shape
	collision.position.y = 0.75
	add_child(collision)
	var body_mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.9, 1.1, 3.8)
	body_mesh.mesh = box
	body_mesh.position.y = 0.75
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.75, 0.12, 0.08)
	body_mesh.material_override = paint
	add_child(body_mesh)
	for x in [-0.95, 0.95]:
		for z in [-1.15, 1.15]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.34
			wheel_mesh.bottom_radius = 0.34
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(x, 0.35, z)
			wheel.rotation.z = PI / 2.0
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.035, 0.035, 0.04)
			wheel.material_override = rubber
			add_child(wheel)

func interact(player: PlayerController) -> void:
	if driver != null:
		return
	if not GameState.has_car:
		GameState.status_changed.emit("Сначала купи машину в автосалоне.")
		return
	driver = player
	player.visible = false
	player.set_physics_process(false)
	camera_pivot = player.camera_pivot
	camera_pivot.reparent(self)
	camera_pivot.position = Vector3(0, 2.8, 6.5)
	camera_pivot.rotation = Vector3(-0.2, 0, 0)
	GameState.status_changed.emit("Ты за рулём. WASD — ехать, E — выйти.")

func _physics_process(delta: float) -> void:
	if driver == null:
		return
	var throttle := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	var steer := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	if driver.move_vector.length() > 0.05:
		throttle = -driver.move_vector.y
		steer = driver.move_vector.x
	camera_pivot.rotation.y -= driver.look_delta.x * driver.look_sensitivity
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - driver.look_delta.y * driver.look_sensitivity, -0.75, 0.15)
	driver.look_delta = Vector2.ZERO
	if Input.is_action_pressed("brake"):
		current_speed = move_toward(current_speed, 0.0, brake_power * delta)
	else:
		var limit := max_speed if throttle >= 0.0 else reverse_speed
		current_speed = move_toward(current_speed, throttle * limit, acceleration * delta)
	if absf(current_speed) > 0.5:
		rotation.y -= steer * steering_speed * delta * signf(current_speed) * clampf(absf(current_speed) / max_speed, 0.25, 1.0)
	velocity.x = -global_transform.basis.z.x * current_speed
	velocity.z = -global_transform.basis.z.z * current_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()
	if Input.is_action_just_pressed("interact"):
		_exit_vehicle()

func _exit_vehicle() -> void:
	if driver == null:
		return
	var player := driver
	camera_pivot.reparent(player)
	camera_pivot.position = Vector3(0, 1.55, 0)
	camera_pivot.rotation = Vector3(-0.22, 0, 0)
	player.global_position = global_position + global_transform.basis.x * 2.0 + Vector3.UP * 0.2
	player.visible = true
	player.set_physics_process(true)
	driver = null
	GameState.status_changed.emit("Ты вышел из машины.")


func is_driven() -> bool:
	return driver != null

func mobile_exit() -> void:
	_exit_vehicle()

func _add_box_visual(box_size: Vector3, pos: Vector3, tint: Color, transparent := false) -> void:
	var part := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = box_size
	part.mesh = shape
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.28 if transparent else 0.55
	if transparent:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	part.material_override = mat
	part.position = pos
	add_child(part)
