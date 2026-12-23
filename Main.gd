func _setup_ground() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42

	# ========== พื้นหลัก ==========
	var ground_body := StaticBody3D.new()
	var mesh_inst := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(120, 120)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.28, 0.18)
	mat.roughness = 0.92
	plane.material = mat
	mesh_inst.mesh = plane
	ground_body.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(120, 0.2, 120)
	col.shape = box
	col.position = Vector3(0, -0.1, 0)
	ground_body.add_child(col)
	add_child(ground_body)

	# ========== ทุ่งนา (พื้นสีเขียวเข้ม + ต้นข้าว) ==========
	_create_rice_field(Vector3(18, 0.02, 12), 22, 16, rng)
	_create_rice_field(Vector3(-25, 0.02, -8), 18, 14, rng)

	# ========== ป่ากล้วย ==========
	_create_banana_forest(Vector3(-15, 0, 20), 18, rng)
	_create_banana_forest(Vector3(25, 0, -22), 14, rng)
	_create_banana_forest(Vector3(-30, 0, -25), 12, rng)

	# ========== หมู่บ้านร้าง ==========
	_create_abandoned_village(Vector3(5, 0, -18), rng)

	# ต้นไม้ทั่วไปเพิ่มเติมรอบ ๆ
	for i in range(35):
		var angle := rng.randf() * TAU
		var dist := rng.randf_range(18.0, 48.0)
		var tx := cos(angle) * dist
		var tz := sin(angle) * dist
		_create_simple_tree(Vector3(tx, 0, tz), rng)

func _create_rice_field(center: Vector3, width: float, depth: float, rng: RandomNumberGenerator) -> void:
	# พื้นทุ่งนา
	var field := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(width, depth)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.38, 0.15)
	mat.roughness = 0.95
	plane.material = mat
	field.mesh = plane
	field.position = center
	add_child(field)

	# ต้นข้าวสั้น ๆ
	var count := int(width * depth * 0.35)
	for i in range(count):
		var x := center.x + rng.randf_range(-width * 0.45, width * 0.45)
		var z := center.z + rng.randf_range(-depth * 0.45, depth * 0.45)
		var rice := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.03
		cyl.bottom_radius = 0.04
		cyl.height = rng.randf_range(0.35, 0.55)
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = Color(0.25, 0.48, 0.18)
		cyl.material = rmat
		rice.mesh = cyl
		rice.position = Vector3(x, cyl.height * 0.5, z)
		add_child(rice)

func _create_banana_forest(center: Vector3, radius: float, rng: RandomNumberGenerator) -> void:
	var count := rng.randi_range(14, 22)
	for i in range(count):
		var angle := rng.randf() * TAU
		var dist := rng.randf_range(1.5, radius)
		var pos := center + Vector3(cos(angle) * dist, 0, sin(angle) * dist)
		_create_banana_tree(pos, rng)

func _create_banana_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new()
	root.position = pos

	# ลำต้น
	var trunk := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.12
	cyl.bottom_radius = 0.18
	cyl.height = rng.randf_range(3.8, 5.2)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.35, 0.28, 0.12)
	cyl.material = tmat
	trunk.mesh = cyl
	trunk.position.y = cyl.height * 0.5
	root.add_child(trunk)

	# ใบกล้วย (ใช้กล่องแบน ๆ เอียง)
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.20, 0.45, 0.16)
	leaf_mat.roughness = 0.8

	for j in range(5):
		var leaf := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.15, 0.04, rng.randf_range(1.6, 2.4))
		leaf.mesh = box
		leaf.material_override = leaf_mat
		leaf.position = Vector3(0, cyl.height - 0.3, 0)
		leaf.rotation_degrees = Vector3(
			rng.randf_range(-25, 25),
			j * 72.0 + rng.randf_range(-15, 15),
			rng.randf_range(-40, 40)
		)
		root.add_child(leaf)

	add_child(root)

func _create_simple_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var trunk := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.18
	cyl.bottom_radius = 0.28
	cyl.height = rng.randf_range(4.0, 6.0)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.30, 0.20, 0.14)
	cyl.material = tmat
	trunk.mesh = cyl
	trunk.position = pos + Vector3(0, cyl.height * 0.5, 0)
	add_child(trunk)

	# ทรงพุ่มง่าย ๆ
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = rng.randf_range(1.3, 1.9)
	sphere.height = sphere.radius * 2.0
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.18, 0.35, 0.14)
	sphere.material = cmat
	crown.mesh = sphere
	crown.position = pos + Vector3(0, cyl.height + 0.6, 0)
	add_child(crown)

func _create_abandoned_village(center: Vector3, rng: RandomNumberGenerator) -> void:
	# บ้าน 1
	_create_ruined_house(center + Vector3(-6, 0, 0), 0, rng)
	# บ้าน 2
	_create_ruined_house(center + Vector3(7, 0, -4), 25, rng)
	# บ้าน 3 (พังกว่า)
	_create_ruined_house(center + Vector3(1, 0, 8), -15, rng)

	# รั้วไม้เก่า
	for i in range(8):
		var post := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.08
		cyl.bottom_radius = 0.10
		cyl.height = 1.4
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.28, 0.18, 0.10)
		cyl.material = mat
		post.mesh = cyl
		post.position = center + Vector3(-12 + i * 1.8, 0.7, 12)
		add_child(post)

func _create_ruined_house(pos: Vector3, rot_y: float, rng: RandomNumberGenerator) -> void:
	var house := Node3D.new()
	house.position = pos
	house.rotation_degrees.y = rot_y

	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.45, 0.38, 0.28)
	wall_mat.roughness = 0.95

	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.25, 0.18, 0.12)

	# พื้นบ้าน
	var floor := MeshInstance3D.new()
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(5.5, 0.25, 4.5)
	floor.mesh = floor_mesh
	floor.material_override = wall_mat
	floor.position.y = 0.12
	house.add_child(floor)

	# ผนัง 4 ด้าน (บางด้านพัง)
	var walls = [
		{"size": Vector3(5.5, 2.4, 0.25), "pos": Vector3(0, 1.3, -2.1)},
		{"size": Vector3(5.5, 2.4, 0.25), "pos": Vector3(0, 1.3, 2.1)},
		{"size": Vector3(0.25, 2.4, 4.2), "pos": Vector3(-2.6, 1.3, 0)},
		{"size": Vector3(0.25, 2.0, 4.2), "pos": Vector3(2.6, 1.1, 0)}  # ผนังพังต่ำกว่า
	]
	for w in walls:
		var wall := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = w["size"]
		wall.mesh = bm
		wall.material_override = wall_mat
		wall.position = w["pos"]
		house.add_child(wall)

	# หลังคาเอียง (พัง)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(6.2, 0.2, 5.2)
	roof.mesh = roof_mesh
	roof.material_override = roof_mat
	roof.position = Vector3(0, 2.7, 0)
	roof.rotation_degrees.x = 12
	house.add_child(roof)

	add_child(house)