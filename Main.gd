extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var flashlight: SpotLight3D
var krasue_node: Node3D
var krasue_light: OmniLight3D
var scream_player: AudioStreamPlayer3D

var orb_core_mesh: MeshInstance3D
var orb_halo_mesh: MeshInstance3D
var orb_core_mat: StandardMaterial3D
var orb_halo_mat: StandardMaterial3D
var orb_rings: Array[MeshInstance3D] = []

var speed := 5.0
var yaw := 0.0
var pitch := 0.0
var krasue_speed := 2.4
var krasue_time := 0.0
var scream_cooldown := 0.0
var touch_move := Vector2.ZERO
var is_mobile_ui := true

const COLOR_GREEN := Color(0.08, 1.0, 0.25)
const COLOR_RED := Color(1.0, 0.08, 0.08)

func _ready() -> void:
	_setup_environment()
	_setup_ground()
	_setup_player()
	_setup_krasue()
	_setup_hud()

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	# ปรับพื้นหลังและแสงแวดล้อมให้สว่างขึ้น มองเห็นฉากชัดเจน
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

	# เพิ่มแสงจันทร์ (DirectionalLight3D) ช่วยให้มองเห็นพื้นและต้นไม้รอบตัวชัดขึ้น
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
	# ปรับสีพื้นให้สว่างขึ้นเล็กน้อยเพื่อให้แยกกับเงาและต้นไม้ได้ชัด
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

	# เพิ่มความสว่างและระยะไฟฉาย
	flashlight = SpotLight3D.new()
	flashlight.light_color = Color(1.0, 0.97, 0.88)
	flashlight.light_energy = 7.0
	flashlight.spot_range = 34.0
	flashlight.spot_angle = 40.0
	camera.add_child(flashlight)

	add_child(player)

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

	orb_core_mesh = MeshInstance3D.new()
	var core_sphere := SphereMesh.new()
	core_sphere.radius = 0.34
	core_sphere.height = 0.68
	core_sphere.radial_segments = 24
	core_sphere.rings = 16
	orb_core_mesh.mesh = core_sphere

	orb_core_mat = StandardMaterial3D.new()
	orb_core_mat.albedo_color = COLOR_GREEN
	orb_core_mat.emission_enabled = true
	orb_core_mat.emission = COLOR_GREEN
	orb_core_mat.emission_energy_multiplier = 4.5
	orb_core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	orb_core_mesh.material_override = orb_core_mat
	orb_anchor.add_child(orb_core_mesh)

	orb_halo_mesh = MeshInstance3D.new()
	var halo_sphere := SphereMesh.new()
	halo_sphere.radius = 0.68
	halo_sphere.height = 1.36
	halo_sphere.radial_segments = 24
	halo_sphere.rings = 16
	orb_halo_mesh.mesh = halo_sphere

	orb_halo_mat = StandardMaterial3D.new()
	orb_halo_mat.albedo_color = Color(0.1, 1.0, 0.3, 0.28)
	orb_halo_mat.emission_enabled = true
	orb_halo_mat.emission = COLOR_GREEN
	orb_halo_mat.emission_energy_multiplier = 2.2
	orb_halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	orb_halo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	orb_halo_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	orb_halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	orb_halo_mesh.material_override = orb_halo_mat
	orb_anchor.add_child(orb_halo_mesh)

	for i in range(2):
		var ring_inst := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.56 + i * 0.14
		torus.outer_radius = 0.63 + i * 0.14
		torus.rings = 28
		torus.ring_segments = 12
		ring_inst.mesh = torus
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = COLOR_RED if i == 1 else COLOR_GREEN
		rmat.emission_enabled = true
		rmat.emission = COLOR_RED if i == 1 else COLOR_GREEN
		rmat.emission_energy_multiplier = 3.0
		rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		ring_inst.material_override = rmat
		orb_anchor.add_child(ring_inst)
		orb_rings.append(ring_inst)

func _setup_krasue() -> void:
	krasue_node = Node3D.new()
	krasue_node.position = Vector3(0, 1.8, -8)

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

	krasue_light = OmniLight3D.new()
	krasue_light.light_color = COLOR_GREEN
	krasue_light.light_energy = 5.5
	krasue_light.omni_range = 13.0
	krasue_light.position = Vector3(0, 0.35, 0)
	krasue_node.add_child(krasue_light)

	scream_player = AudioStreamPlayer3D.new()
	var audio_path := "res://audio/krasue.mp3"
	if ResourceLoader.exists(audio_path):
		scream_player.stream = load(audio_path)
	scream_player.unit_size = 6.0
	scream_player.max_distance = 35.0
	krasue_node.add_child(scream_player)

	add_child(krasue_node)

func _setup_hud() -> void:
	var canvas := CanvasLayer.new()
	var label := Label.new()
	label.text = "ล่ากระสือ 3D | ลากหน้าจอเพื่อหันมุมกล้อง | กดปุ่มเดินหรือใช้ WASD"
	label.position = Vector2(20, 18)
	canvas.add_child(label)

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
	if event is InputEventScreenDrag:
		yaw -= event.relative.x * 0.005
		pitch = clamp(pitch - event.relative.y * 0.004, -1.0, 1.0)
		player.rotation.y = yaw
		camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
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

	krasue_time += delta
	var to_player := player.global_position - krasue_node.global_position
	var flat_to_player := Vector3(to_player.x, 0, to_player.z)
	var dist := flat_to_player.length()

	if dist > 2.2:
		var move_dir := flat_to_player.normalized()
		krasue_node.global_position += move_dir * krasue_speed * delta

	krasue_node.global_position.y = 1.65 + sin(krasue_time * 2.6) * 0.25
	krasue_node.look_at(Vector3(player.global_position.x, krasue_node.global_position.y, player.global_position.z), Vector3.UP)

	var t := 0.5 + 0.5 * sin(krasue_time * 4.2)
	var active_color := COLOR_GREEN.lerp(COLOR_RED, t)
	krasue_light.light_color = active_color
	krasue_light.light_energy = 4.6 + abs(sin(krasue_time * 4.2)) * 2.6

	var pulse := 1.0 + sin(krasue_time * 7.5) * 0.14
	if orb_core_mesh != null:
		orb_core_mesh.scale = Vector3.ONE * pulse
		orb_core_mat.albedo_color = active_color
		orb_core_mat.emission = active_color
	if orb_halo_mesh != null:
		orb_halo_mesh.scale = Vector3.ONE * (1.05 + sin(krasue_time * 5.0) * 0.18)
		var halo_col := Color(active_color.r, active_color.g, active_color.b, 0.28)
		orb_halo_mat.albedo_color = halo_col
		orb_halo_mat.emission = active_color

	if orb_rings.size() >= 2:
		orb_rings[0].rotation = Vector3(krasue_time * 2.2, krasue_time * 1.4, 0.4)
		orb_rings[1].rotation = Vector3(-krasue_time * 1.8, krasue_time * 2.5, -0.5)
		var r0_mat := orb_rings[0].material_override as StandardMaterial3D
		var r1_mat := orb_rings[1].material_override as StandardMaterial3D
		if r0_mat != null:
			r0_mat.albedo_color = active_color
			r0_mat.emission = active_color
		if r1_mat != null:
			var opp := COLOR_RED.lerp(COLOR_GREEN, t)
			r1_mat.albedo_color = opp
			r1_mat.emission = opp

	if scream_cooldown > 0.0:
		scream_cooldown -= delta
	if dist < 10.0 and scream_cooldown <= 0.0 and scream_player.stream != null:
		scream_player.play()
		scream_cooldown = 7.0
