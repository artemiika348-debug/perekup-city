extends CharacterBody3D
class_name PlayerController

@export var walk_speed := 5.0
@export var sprint_speed := 8.0
@export var gravity := 22.0
@export var look_sensitivity := 0.006

var camera_pivot: Node3D
var move_touch_id := -1
var look_touch_id := -1
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var look_delta := Vector2.ZERO
var camera_yaw := 0.0
var camera_pitch := -0.22

func _ready() -> void:
	add_to_group("player")
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 1.8
	visual.mesh = mesh
	visual.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.32, 0.72)
	visual.material_override = material
	add_child(visual)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.1, 5.8)
	camera.current = true
	camera_pivot.add_child(camera)
	camera_pivot.rotation.x = camera_pitch

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and move_touch_id == -1:
				move_touch_id = event.index
				move_origin = event.position
				move_vector = Vector2.ZERO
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
			move_vector = (event.position - move_origin).limit_length(90.0) / 90.0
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
	if move_vector.length() > 0.05:
		input_vector = move_vector
	input_vector = input_vector.limit_length(1.0)

	camera_yaw -= look_delta.x * look_sensitivity
	camera_pitch = clamp(camera_pitch - look_delta.y * look_sensitivity, -0.85, 0.2)
	look_delta = Vector2.ZERO
	camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0)

	var camera_basis := Basis(Vector3.UP, camera_yaw)
	var direction := camera_basis * Vector3(input_vector.x, 0, input_vector.y)
	if direction.length() > 0.08:
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, delta * 10.0)

	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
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
