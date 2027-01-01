extends CharacterBody3D
class_name PlayerController

@export var walk_speed := 5.2
@export var sprint_speed := 8.5
@export var acceleration := 24.0
@export var gravity := 22.0
@export var look_sensitivity := 0.0038

var camera_pivot: Node3D
var move_touch_id := -1
var look_touch_id := -1
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var look_delta := Vector2.ZERO
var camera_yaw := 0.0
var camera_pitch := -0.48
var joystick_radius := 92.0

func _ready() -> void:
	add_to_group("player")
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	_create_character_visual()
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.85, 4.2)
	camera.current = true
	camera.fov = 75.0
	camera_pivot.add_child(camera)
	camera_pivot.rotation.x = camera_pitch

func _create_character_visual() -> void:
	var skin := _material(Color(0.72, 0.48, 0.34))
	var shirt := _material(Color(0.12, 0.24, 0.52))
	var pants := _material(Color(0.055, 0.075, 0.12))
	var hair := _material(Color(0.09, 0.055, 0.035))
	_add_capsule_part(0.29, 0.72, shirt, Vector3(0, 1.08, 0))
	_add_sphere_part(0.235, skin, Vector3(0, 1.67, 0))
	_add_sphere_part(0.24, hair, Vector3(0, 1.79, -0.025))
	for side in [-1.0, 1.0]:
		var arm := _add_capsule_part(0.105, 0.58, shirt, Vector3(side * 0.34, 1.08, 0))
		arm.rotation.z = side * -0.12
		_add_capsule_part(0.13, 0.68, pants, Vector3(side * 0.15, 0.43, 0))
		var shoe := MeshInstance3D.new()
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.23, 0.12, 0.34)
		shoe.mesh = shoe_mesh
		shoe.material_override = _material(Color(0.025, 0.025, 0.03))
		shoe.position = Vector3(side * 0.15, 0.09, -0.06)
		add_child(shoe)

func _material(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.78
	return mat

func _add_capsule_part(radius_value: float, height_value: float, mat: Material, pos: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var shape := CapsuleMesh.new()
	shape.radius = radius_value
	shape.height = height_value
	part.mesh = shape
	part.material_override = mat
	part.position = pos
	add_child(part)
	return part

func _add_sphere_part(radius_value: float, mat: Material, pos: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radius = radius_value
	shape.height = radius_value * 2.0
	part.mesh = shape
	part.material_override = mat
	part.position = pos
	add_child(part)
	return part

func _unhandled_input(event: InputEvent) -> void:
	var screen_width := get_viewport().get_visible_rect().size.x
	var screen_height := get_viewport().get_visible_rect().size.y
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < screen_width * 0.48 and move_touch_id == -1:
				move_touch_id = event.index
				move_origin = Vector2(screen_width * 0.14, screen_height * 0.78)
				move_vector = ((event.position - move_origin) / joystick_radius).limit_length(1.0)
			elif look_touch_id == -1:
				look_touch_id = event.index
		else:
			if event.index == move_touch_id:
				move_touch_id = -1
				move_vector = Vector2.ZERO
			if event.index == look_touch_id:
				look_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch_id:
			move_vector = ((event.position - move_origin) / joystick_radius).limit_length(1.0)
		elif event.index == look_touch_id:
			look_delta += event.relative
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		look_delta += event.relative
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_try_interact()

func _physics_process(delta: float) -> void:
	var phone := get_tree().get_first_node_in_group("phone_app")
	if phone != null and phone.root.visible:
		velocity = Vector3.ZERO
		return
	var input_vector := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	if move_touch_id != -1:
		input_vector = move_vector
	input_vector = input_vector.limit_length(1.0)
	camera_yaw -= look_delta.x * look_sensitivity
	camera_pitch = clamp(camera_pitch - look_delta.y * look_sensitivity, -0.9, 0.28)
	look_delta = Vector2.ZERO
	camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0)
	var direction := Basis(Vector3.UP, camera_yaw) * Vector3(input_vector.x, 0, input_vector.y)
	if direction.length() > 0.08:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 12.0)
	var sprinting := Input.is_action_pressed("sprint")
	var target_speed := sprint_speed if sprinting else walk_speed
	var target_velocity := direction * target_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()

func _try_interact() -> void:
	if camera_pivot == null:
		return
	var camera := camera_pivot.get_child(0) as Camera3D
	if camera == null:
		return
	var origin := camera.global_position
	var target := origin + (-camera.global_transform.basis.z * 5.0)
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var collider := hit.get("collider") as Node
	if collider != null and collider.has_method("interact"):
		collider.interact(self)
	elif collider != null and collider.get_parent() != null and collider.get_parent().has_method("interact"):
		collider.get_parent().interact(self)
