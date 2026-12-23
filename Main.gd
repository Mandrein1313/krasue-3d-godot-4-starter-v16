extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var flashlight: SpotLight3D
var scream_player: AudioStreamPlayer3D

var speed := 5.0
var yaw := 0.0
var pitch := 0.0
var touch_move := Vector2.ZERO
var is_mobile_ui := true

# ระบบเลือดและเกม
var player_hp := 100.0
var max_hp := 100.0
var is_game_over := false
var survival_time := 0.0
var hp_label: Label
var time_label: Label
var gameover_label: Label
var restart_btn: Button

# กระสือหลายตัว
var krasues: Array[Node3D] = []
var krasue_speed := 2.3
const MAX_KRASUES := 3

const COLOR_GREEN := Color(0.08, 1.0, 0.25)
const COLOR_RED := Color(1.0, 0.08, 0.08)

func _ready() -> void:
	_setup_environment()
	_setup_ground()
	_setup_player()
	_setup_krasues()
	_setup_hud()

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.10, 0.13, 0.20)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.78)
	env.ambient_light_energy = 1.65
	env.fog_enabled = true
	env.fog_light_color = Color(0.18, 0.22, 0.30)
	env.fog_density = 0.014

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.85, 0.90, 1.0)
	moon.light_energy = 1.35
	moon.rotation_degrees = Vector3(-48, -32, 0)
	add_child(moon)

func _setup_ground() -> void:
	var ground_body := StaticBody3D.new()
	var mesh_inst := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 80)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.31, 0.22)
	mat.roughness = 0.90
	plane.material = mat
	mesh_inst.mesh = plane
	ground_body.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(80, 0.2, 80)
	col.shape = box
	col.position = Vector3(0, -0.1, 0)
	ground_body.add_child(col)
	add_child(ground_body)

	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(28):
		var angle := rng.randf() * TAU
		var dist := rng.randf_range(8.0, 32.0)
		var tx := cos(angle) * dist
		var tz := sin(angle) * dist
		var tree := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.25
		cyl.bottom_radius = 0.4
		cyl.height = 5.0
		var tmat := StandardMaterial3D.new()
		tmat.albedo_color = Color(0.32, 0.22, 0.16)
		cyl.material = tmat
		tree.mesh = cyl
		tree.position = Vector3(tx, 2.5, tz)
		add_child(tree)

func _setup_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 1.0, 10)
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	col.shape = cap
	col.position = Vector3(0, 0.9, 0)
	player.add_child(col)

	camera = Camera3D.new()
	camera.position = Vector3(0, 1.6, 0)
	player.add_child(camera)

	flashlight = SpotLight3D.new()
	flashlight.light_color = Color(1.0, 0.97, 0.88)
	flashlight.light_energy = 7.0
	flashlight.spot_range = 34.0
	flashlight.spot_angle = 40.0
	camera.add_child(flashlight)

	add_child(player)

func _create_one_krasue(pos: Vector3) -> Node3D:
	var krasue_node := Node3D.new()
	krasue_node.position = pos

	var model_path := "res://models/krasue.glb"
	if ResourceLoader.exists(model_path):
		var packed := load(model_path) as PackedScene
		if packed != null:
			var model := packed.instantiate()
			model.scale = Vector3(1.0, 1.0, 1.0)
			_apply_krasue_materials(model)
			krasue_node.add_child(model)
	else:
		var fallback := MeshInstance3D.new()
		fallback.mesh = SphereMesh.new()
		krasue_node.add_child(fallback)

	_setup_fire_orb(krasue_node)

	var light := OmniLight3D.new()
	light.light_color = COLOR_GREEN
	light.light_energy = 5.5
	light.omni_range = 13.0
	light.position = Vector3(0, 0.35, 0)
	krasue_node.add_child(light)
	krasue_node.set_meta("light", light)
	krasue_node.set_meta("time", randf() * 10.0)
	krasue_node.set_meta("attack_cooldown", 0.0)

	add_child(krasue_node)
	return krasue_node

func _setup_krasues() -> void:
	var positions = [
		Vector3(0, 1.8, -8),
		Vector3(12, 1.8, -5),
		Vector3(-10, 1.8, -12)
	]
	for p in positions:
		krasues.append(_create_one_krasue(p))

	scream_player = AudioStreamPlayer3D.new()
	var audio_path := "res://audio/krasue.mp3"
	if ResourceLoader.exists(audio_path):
		scream_player.stream = load(audio_path)
	scream_player.unit_size = 6.0
	scream_player.max_distance = 35.0
	add_child(scream_player)

func _apply_krasue_materials(root: Node) -> void:
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.08, 0.08)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.05, 0.05)
	eye_mat.emission_energy_multiplier = 4.5

	var hair_mat := StandardMaterial3D.new()
	hair_mat.albedo_color = Color(0.05, 0.05, 0.06)
	hair_mat.roughness = 0.85

	_walk_nodes(root, eye_mat, hair_mat)

func _walk_nodes(node: Node, eye_mat: StandardMaterial3D, hair_mat: StandardMaterial3D) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var nname := mi.name.to_lower()
		if "eye" in nname:
			mi.material_override = eye_mat
		elif "hair" in nname:
			mi.material_override = hair_mat
	for child in node.get_children():
		_walk_nodes(child, eye_mat, hair_mat)

func _setup_fire_orb(parent: Node3D) -> void:
	var orb_anchor := Node3D.new()
	orb_anchor.position = Vector3(0.0, 0.15, 0.0)
	parent.add_child(orb_anchor)

	var core := MeshInstance3D.new()
	var core_sphere := SphereMesh.new()
	core_sphere.radius = 0.34
	core_sphere.height = 0.68
	core.mesh = core_sphere
	var core_mat := StandardMaterial3D.new()
	core_mat.albedo_color = COLOR_GREEN
	core_mat.emission_enabled = true
	core_mat.emission = COLOR_GREEN
	core_mat.emission_energy_multiplier = 4.5
	core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core.material_override = core_mat
	orb_anchor.add_child(core)
	parent.set_meta("orb_core", core)
	parent.set_meta("orb_core_mat", core_mat)

func _setup_hud() -> void:
	var canvas := CanvasLayer.new()

	hp_label = Label.new()
	hp_label.text = "เลือด: 100"
	hp_label.position = Vector2(20, 18)
	hp_label.add_theme_font_size_override("font_size", 28)
	canvas.add_child(hp_label)

	time_label = Label.new()
	time_label.text = "เวลา: 0 วิ"
	time_label.position = Vector2(20, 55)
	time_label.add_theme_font_size_override("font_size", 24)
	canvas.add_child(time_label)

	gameover_label = Label.new()
	gameover_label.text = "คุณถูกกระสือกิน!\nกดปุ่มด้านล่างเพื่อเริ่มใหม่"
	gameover_label.position = Vector2(200, 280)
	gameover_label.add_theme_font_size_override("font_size", 32)
	gameover_label.visible = false
	canvas.add_child(gameover_label)

	restart_btn = Button.new()
	restart_btn.text = "เริ่มใหม่"
	restart_btn.position = Vector2(500, 420)
	restart_btn.size = Vector2(200, 70)
	restart_btn.visible = false
	restart_btn.pressed.connect(_restart_game)
	canvas.add_child(restart_btn)

	if is_mobile_ui:
		var btn_up := _make_btn("▲", Vector2(95, 510), Vector2(68, 68))
		btn_up.button_down.connect(func(): touch_move.y = -1.0)
		btn_up.button_up.connect(func(): touch_move.y = 0.0)
		canvas.add_child(btn_up)

		var btn_dn := _make_btn("▼", Vector2(95, 625), Vector2(68, 68))
		btn_dn.button_down.connect(func(): touch_move.y = 1.0)
		btn_dn.button_up.connect(func(): touch_move.y = 0.0)
		canvas.add_child(btn_dn)

		var btn_l := _make_btn("◄", Vector2(20, 568), Vector2(68, 68))
		btn_l.button_down.connect(func(): touch_move.x = -1.0)
		btn_l.button_up.connect(func(): touch_move.x = 0.0)
		canvas.add_child(btn_l)

		var btn_r := _make_btn("►", Vector2(170, 568), Vector2(68, 68))
		btn_r.button_down.connect(func(): touch_move.x = 1.0)
		btn_r.button_up.connect(func(): touch_move.x = 0.0)
		canvas.add_child(btn_r)

		var btn_light := _make_btn("ไฟฉาย", Vector2(1110, 580), Vector2(130, 72))
		btn_light.pressed.connect(func(): flashlight.visible = not flashlight.visible)
		canvas.add_child(btn_light)

	add_child(canvas)

func _make_btn(txt: String, pos: Vector2, sz: Vector2) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = pos
	b.size = sz
	b.modulate = Color(1, 1, 1, 0.72)
	return b

func _input(event: InputEvent) -> void:
	if is_game_over:
		return
	if event is InputEventScreenDrag:
		yaw -= event.relative.x * 0.005
		pitch = clamp(pitch - event.relative.y * 0.004, -1.0, 1.0)
		player.rotation.y = yaw
		camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
	if is_game_over:
		return

	survival_time += delta
	time_label.text = "เวลา: %d วิ" % int(survival_time)

	# ควบคุมผู้เล่น
	var input_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W): input_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S): input_dir.y += 1.0
	if Input.is_key_pressed(KEY_A): input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D): input_dir.x += 1.0
	if touch_move.length() > 0.01:
		input_dir = touch_move

	var dir := (player.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	player.velocity.x = dir.x * speed
	player.velocity.z = dir.z * speed
	player.move_and_slide()

	# อัปเดตกระสือทุกตัว
	for k in krasues:
		_update_krasue(k, delta)

	hp_label.text = "เลือด: %d" % int(player_hp)
	if player_hp <= 0.0:
		_game_over()

func _update_krasue(k: Node3D, delta: float) -> void:
	var t: float = k.get_meta("time") + delta
	k.set_meta("time", t)

	var to_player := player.global_position - k.global_position
	var flat := Vector3(to_player.x, 0, to_player.z)
	var dist := flat.length()

	if dist > 1.8:
		var move_dir := flat.normalized()
		k.global_position += move_dir * krasue_speed * delta

	k.global_position.y = 1.65 + sin(t * 2.6) * 0.25
	k.look_at(Vector3(player.global_position.x, k.global_position.y, player.global_position.z), Vector3.UP)

	# แสงกระพริบ
	var light: OmniLight3D = k.get_meta("light")
	var pulse_t := 0.5 + 0.5 * sin(t * 4.2)
	var active_color := COLOR_GREEN.lerp(COLOR_RED, pulse_t)
	light.light_color = active_color
	light.light_energy = 4.6 + abs(sin(t * 4.2)) * 2.6

	# โจมตีเมื่อใกล้
	var atk_cd: float = k.get_meta("attack_cooldown")
	if atk_cd > 0.0:
		k.set_meta("attack_cooldown", atk_cd - delta)
	elif dist < 2.2:
		player_hp -= 18.0
		k.set_meta("attack_cooldown", 1.4)
		if scream_player.stream != null and not scream_player.playing:
			scream_player.global_position = k.global_position
			scream_player.play()

func _game_over() -> void:
	is_game_over = true
	gameover_label.visible = true
	restart_btn.visible = true
	hp_label.text = "เลือด: 0"

func _restart_game() -> void:
	# รีเซ็ตค่า
	player_hp = max_hp
	survival_time = 0.0
	is_game_over = false
	gameover_label.visible = false
	restart_btn.visible = false
	player.position = Vector3(0, 1.0, 10)
	yaw = 0.0
	pitch = 0.0
	player.rotation.y = 0.0
	camera.rotation.x = 0.0

	# ลบกระสือเก่าแล้วสร้างใหม่
	for k in krasues:
		k.queue_free()
	krasues.clear()
	_setup_krasues()