extends Node3D

const INTRO := [
	["Сначала — белый свет", "Вокруг ослепительно белый свет. Ты только что родился."],
	["Мама и папа", "Ты впервые видишь маму и папу. Они бережно держат тебя и улыбаются."],
	["Первые годы", "Ты растёшь, учишься говорить, делать первые шаги и узнаёшь мир."],
	["Детский сад", "Ты находишь друзей, играешь и готовишься к большой школе."],
	["Первый класс", "Первый звонок, новый рюкзак и первые уроки. Начинается школьная жизнь."],
	["Школьные годы", "Ты взрослеешь, учишься, сдаёшь контрольные и проводишь время с друзьями."],
	["Девятый класс", "Тебе 15 лет. В учебные дни нужно решить: пойти на уроки или прогулять и столкнуться с последствиями."],
	["Твоя история начинается", "После школы можно помогать родителям, копить деньги и делать первые выгодные сделки. Цель — 180 000 000 ₽."]
]

var chapter_index := 0
var intro_layer: CanvasLayer
var intro_title: Label
var intro_body: Label
var intro_panel: PanelContainer

func _ready() -> void:
	_setup_input()
	_create_world()
	_create_player()
	_create_interactive_locations()
	_create_repair_stations()
	_create_hud()
	_show_chapter()

func _setup_input() -> void:
	var actions := {
		"move_forward": KEY_W, "move_back": KEY_S,
		"move_left": KEY_A, "move_right": KEY_D, "sprint": KEY_SHIFT,
		"interact": KEY_E, "brake": KEY_SPACE
	}
	for action in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = actions[action]
		InputMap.action_add_event(action, event)

func _create_world() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.58, 0.63)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.15
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment.environment = env
	add_child(environment)

	_make_box("Земля", Vector3(0, -0.55, 0), Vector3(180, 1, 180), Color(0.25, 0.42, 0.25))
	_make_box("Главная дорога", Vector3(0, 0.02, 0), Vector3(12, 0.12, 180), Color(0.12, 0.13, 0.15))
	_make_box("Поперечная дорога", Vector3(0, 0.03, 0), Vector3(180, 0.12, 10), Color(0.12, 0.13, 0.15))
	_make_box("Тротуар", Vector3(8, 0.12, 0), Vector3(4, 0.24, 180), Color(0.48, 0.49, 0.47))
	_make_box("Тротуар", Vector3(-8, 0.12, 0), Vector3(4, 0.24, 180), Color(0.48, 0.49, 0.47))
	_make_box("Тротуар", Vector3(0, 0.12, 7), Vector3(180, 0.24, 4), Color(0.48, 0.49, 0.47))
	_make_box("Тротуар", Vector3(0, 0.12, -7), Vector3(180, 0.24, 4), Color(0.48, 0.49, 0.47))
	for i in range(-8, 9):
		_make_box("Разметка", Vector3(0, 0.1, i * 10), Vector3(0.2, 0.025, 4), Color.WHITE, false)
		_make_box("Разметка", Vector3(i * 10, 0.1, 0), Vector3(4, 0.025, 0.2), Color.WHITE, false)

	var rng := RandomNumberGenerator.new()
	rng.seed = 348
	for x in range(-4, 5):
		for z in range(-4, 5):
			if abs(x) < 2 or abs(z) < 2:
				continue
			var h := rng.randf_range(5.0, 24.0)
			var size := Vector3(rng.randf_range(5, 10), h, rng.randf_range(5, 10))
			var color := Color(rng.randf_range(0.35, 0.7), rng.randf_range(0.36, 0.66), rng.randf_range(0.4, 0.7))
			_make_box("Дом", Vector3(x * 17.0, h * 0.5, z * 17.0), size, color)
	_make_box("Школа", Vector3(25, 4, 25), Vector3(18, 8, 14), Color(0.78, 0.72, 0.55))
	_make_box("Вывеска школы", Vector3(25, 8.5, 17.8), Vector3(10, 1.2, 0.25), Color(0.1, 0.2, 0.45), false)
	_create_street_furniture()
	_create_city_props()

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color, solid := true) -> void:
	var body := StaticBody3D.new() if solid else Node3D.new()
	body.name = label
	body.position = pos
	add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	if label == "Дом":
		_add_building_facade(body, size, color)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)

func _create_player() -> void:
	var player := PlayerController.new()
	player.name = "Игрок — девятый класс"
	player.position = Vector3(3, 0.2, 3)
	add_child(player)

func _create_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	add_child(hud)
	var heading := Label.new()
	heading.text = "ПЕРЕКУП: БОЛЬШОЙ ГОРОД"
	heading.position = Vector2(24, 20)
	heading.add_theme_font_size_override("font_size", 28)
	hud.add_child(heading)
	var controls := Label.new()
	controls.text = "WASD — движение  |  Shift — бег  |  ПКМ + мышь — камера\nНа телефоне: левый палец — движение, правый — обзор"
	controls.position = Vector2(24, 650)
	controls.add_theme_font_size_override("font_size", 18)
	hud.add_child(controls)
	var game_hud := GameHud.new()
	hud.add_child(game_hud)

	intro_layer = CanvasLayer.new()
	intro_layer.layer = 5
	add_child(intro_layer)
	intro_panel = PanelContainer.new()
	intro_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_panel.add_theme_stylebox_override("panel", _panel_style())
	intro_layer.add_child(intro_panel)
	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 28)
	intro_panel.add_child(layout)
	intro_title = Label.new()
	intro_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_title.add_theme_font_size_override("font_size", 42)
	layout.add_child(intro_title)
	intro_body = Label.new()
	intro_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_body.custom_minimum_size = Vector2(850, 130)
	intro_body.add_theme_font_size_override("font_size", 25)
	layout.add_child(intro_body)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	layout.add_child(buttons)
	var next := Button.new()
	next.text = "ДАЛЕЕ"
	next.custom_minimum_size = Vector2(180, 55)
	next.pressed.connect(_next_chapter)
	buttons.add_child(next)
	var skip := Button.new()
	skip.text = "ПРОПУСТИТЬ"
	skip.custom_minimum_size = Vector2(180, 55)
	skip.pressed.connect(_finish_intro)
	buttons.add_child(skip)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.07, 0.97)
	style.content_margin_left = 40
	style.content_margin_right = 40
	return style

func _show_chapter() -> void:
	if chapter_index >= INTRO.size():
		_finish_intro()
		return
	intro_title.text = INTRO[chapter_index][0]
	intro_body.text = INTRO[chapter_index][1]

func _next_chapter() -> void:
	chapter_index += 1
	_show_chapter()

func _finish_intro() -> void:
	intro_layer.queue_free()


func _create_interactive_locations() -> void:
	var dealer := Dealership.new()
	dealer.name = "Автосалон"
	add_child(dealer)
	dealer.position = Vector3(-12, 1, 5)
	var dealer_mesh := MeshInstance3D.new()
	var dealer_box := BoxMesh.new()
	dealer_box.size = Vector3(8, 2, 6)
	dealer_mesh.mesh = dealer_box
	var dealer_material := StandardMaterial3D.new()
	dealer_material.albedo_color = Color(0.12, 0.32, 0.58)
	dealer_mesh.material_override = dealer_material
	dealer.add_child(dealer_mesh)
	var dealer_shape := CollisionShape3D.new()
	var dealer_collision := BoxShape3D.new()
	dealer_collision.size = Vector3(8, 2, 6)
	dealer_shape.shape = dealer_collision
	dealer.add_child(dealer_shape)

	var school_gate := SchoolGate.new()
	school_gate.name = "Вход в школу"
	add_child(school_gate)
	school_gate.position = Vector3(25, 1, 15)
	var gate_mesh := MeshInstance3D.new()
	var gate_box := BoxMesh.new()
	gate_box.size = Vector3(3, 2, 1)
	gate_mesh.mesh = gate_box
	var gate_material := StandardMaterial3D.new()
	gate_material.albedo_color = Color(0.15, 0.45, 0.2)
	gate_mesh.material_override = gate_material
	school_gate.add_child(gate_mesh)
	var gate_shape := CollisionShape3D.new()
	var gate_collision := BoxShape3D.new()
	gate_collision.size = Vector3(3, 2, 1)
	gate_shape.shape = gate_collision
	school_gate.add_child(gate_shape)


func _create_repair_stations() -> void:
	var home_desk := RepairStation.new()
	home_desk.name = "Домашний рабочий стол"
	home_desk.station_kind = "phone"
	home_desk.station_title = "ДОМАШНИЙ СТОЛ • РЕМОНТ ТЕЛЕФОНОВ"
	add_child(home_desk)
	home_desk.position = Vector3(-12, 0, -25)

	var garage := RepairStation.new()
	garage.name = "Гараж / сарай"
	garage.station_kind = "car"
	garage.station_title = "ГАРАЖ • РЕМОНТ АВТО"
	add_child(garage)
	garage.position = Vector3(-12, 0, -10)

func _add_building_facade(parent: Node3D, size: Vector3, base_color: Color) -> void:
	var floors := max(2, int(size.y / 3.2))
	var columns := max(2, int(size.x / 2.8))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.24, 0.34)
	glass.metallic = 0.35
	glass.roughness = 0.22
	var trim := StandardMaterial3D.new()
	trim.albedo_color = base_color.lightened(0.16)
	for floor_index in range(floors):
		for col in range(columns):
			var window := MeshInstance3D.new()
			var pane := BoxMesh.new()
			pane.size = Vector3(0.95, 1.25, 0.08)
			window.mesh = pane
			window.material_override = glass
			window.position = Vector3(-size.x * 0.5 + 1.4 + col * (size.x - 2.0) / columns, -size.y * 0.5 + 1.9 + floor_index * 3.0, -size.z * 0.5 - 0.05)
			parent.add_child(window)
			var frame := MeshInstance3D.new()
			var frame_mesh := BoxMesh.new()
			frame_mesh.size = Vector3(1.12, 1.42, 0.07)
			frame.mesh = frame_mesh
			frame.material_override = trim
			frame.position = window.position + Vector3(0, 0, 0.07)
			parent.add_child(frame)
			window.position.z -= 0.08

func _create_street_furniture() -> void:
	for z in range(-75, 76, 15):
		for side in [-1.0, 1.0]:
			var pole := MeshInstance3D.new()
			var pole_mesh := CylinderMesh.new()
			pole_mesh.top_radius = 0.09
			pole_mesh.bottom_radius = 0.13
			pole_mesh.height = 5.2
			pole.mesh = pole_mesh
			pole.position = Vector3(side * 9.2, 2.6, z)
			var metal := StandardMaterial3D.new()
			metal.albedo_color = Color(0.12, 0.14, 0.17)
			pole.material_override = metal
			add_child(pole)
			var lamp := MeshInstance3D.new()
			var lamp_mesh := BoxMesh.new()
			lamp_mesh.size = Vector3(0.8, 0.12, 0.35)
			lamp.mesh = lamp_mesh
			lamp.position = Vector3(side * 8.9, 5.15, z)
			var glow := StandardMaterial3D.new()
			glow.albedo_color = Color(1.0, 0.83, 0.55)
			glow.emission_enabled = true
			glow.emission = Color(1.0, 0.72, 0.38)
			glow.emission_energy_multiplier = 1.4
			lamp.material_override = glow
			add_child(lamp)
	for x in range(-65, 66, 13):
		for z in [-10.5, 10.5]:
			_create_tree(Vector3(x, 0, z))

func _create_tree(pos: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.28
	trunk_mesh.height = 2.2
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 1.1, 0)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.25, 0.14, 0.08)
	trunk.material_override = bark
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.35
	crown_mesh.height = 2.5
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0, 3.0, 0)
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.12, 0.32, 0.16)
	leaves.roughness = 0.9
	crown.material_override = leaves
	add_child(crown)

func _create_city_props() -> void:
	var white := _simple_material(Color(0.88, 0.88, 0.82))
	var yellow := _simple_material(Color(0.95, 0.72, 0.12))
	var dark := _simple_material(Color(0.12, 0.14, 0.16))
	var wood := _simple_material(Color(0.32, 0.19, 0.10))
	for i in range(7):
		var z := -30.0 + i * 1.0
		_make_decor_box(Vector3(0, 0.11, z), Vector3(7.5, 0.035, 0.42), white)
	for side in [-1.0, 1.0]:
		for i in range(5):
			var z := -38.0 + i * 5.5
			_make_decor_box(Vector3(side * 10.4, 0.1, z), Vector3(0.12, 0.03, 3.8), yellow)
	for z in range(-65, 66, 22):
		_make_bench(Vector3( side_sign(z) * 10.8, 0, float(z)))
	for z in [-42.0, -18.0, 18.0, 42.0]:
		_make_decor_box(Vector3(11.0, 0.65, z), Vector3(0.7, 1.3, 0.7), dark)
		_make_decor_box(Vector3(11.0, 1.34, z), Vector3(0.72, 0.08, 0.72), yellow)
	for x in [-42.0, -21.0, 21.0, 42.0]:
		_make_decor_box(Vector3(x, 0.08, 11.0), Vector3(3.0, 0.03, 0.12), white)

func side_sign(value: int) -> float:
	return -1.0 if value % 2 == 0 else 1.0

func _simple_material(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.85
	return mat

func _make_decor_box(pos: Vector3, size: Vector3, mat: Material) -> void:
	var item := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	item.mesh = shape
	item.material_override = mat
	item.position = pos
	add_child(item)

func _make_bench(pos: Vector3) -> void:
	var wood := _simple_material(Color(0.34, 0.20, 0.11))
	var metal := _simple_material(Color(0.10, 0.12, 0.14))
	_make_decor_box(pos + Vector3(0, 0.55, 0), Vector3(1.8, 0.12, 0.55), wood)
	_make_decor_box(pos + Vector3(0, 0.95, 0.23), Vector3(1.8, 0.65, 0.12), wood)
	for x in [-0.7, 0.7]:
		_make_decor_box(pos + Vector3(x, 0.28, 0), Vector3(0.12, 0.55, 0.48), metal)
