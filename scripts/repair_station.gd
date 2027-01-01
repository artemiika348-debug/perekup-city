extends StaticBody3D
class_name RepairStation

@export_enum("phone", "car") var station_kind := "phone"
@export var station_title := "Рабочий стол"

func _ready() -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, 1.1, 1.4)
	shape.shape = box
	shape.position.y = 0.55
	add_child(shape)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box.size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.35, 0.20, 0.12) if station_kind == "phone" else Color(0.18, 0.20, 0.23)
	mesh_instance.material_override = material
	mesh_instance.position.y = 0.55
	add_child(mesh_instance)
	var label := Label3D.new()
	label.text = station_title + "\nНажми E"
	label.position.y = 1.5
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 48
	add_child(label)

func interact(_player: PlayerController) -> void:
	var phone := get_tree().get_first_node_in_group("phone_app")
	if phone != null and phone.has_method("open_workshop"):
		phone.open_workshop(station_kind)
