func _setup_ground() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42

	# พื้นหลัก
	var ground_body := StaticBody3D.new()
	var mesh_inst := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100, 100)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.23, 0.29, 0.19)
	mat.roughness = 0.92
	plane.material = mat
	mesh_inst.mesh = plane
	ground_body.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(100, 0.2, 100)
	col.shape = box
	col.position = Vector3(0, -0.1, 0)
	ground_body.add_child(col)
	add_child(ground_body)

	# ทุ่งนา (เบา)
	_create_rice_field(Vector3(16, 0.02, 10), 16, 12, rng)
	_create_rice_field(Vector3(-20, 0.02, -6), 14, 10, rng)

	# ป่ากล้วย (เบา)
	_create_banana_forest(Vector3(-12, 0, 16), 12, rng)
	_create_banana_forest(Vector3(20, 0, -18), 10, rng)

	# หมู่บ้านร้าง
	_create_abandoned_village(Vector3(4, 0, -15), rng)

	# ต้นไม้ทั่วไป (จำนวนน้อย)
	for i in range(18):
		var angle := rng.randf() * TAU
		var dist := rng.randf_range(16.0, 40.0)
		var tx := cos(angle) * dist
		var tz := sin(angle) * dist
		_create_simple_tree(Vector3(tx, 0, tz), rng)

func _create_rice_field(center: Vector3, width: float, depth: float, rng: RandomNumberGenerator) -> void:
	var field := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(width, depth)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.17, 0.36, 0.14)
	mat.roughness = 0.95
	plane.material = mat
	field.mesh = plane
	field.position = center
	add_child(field)

	# ต้นข้าวน้อยลงมาก
	var count := 28
	for i in range(count):
		var x := center.x + rng.randf_range(-width * 0.4, width * 0.4)
		var z := center.z + rng.randf_range(-depth * 0.4, depth * 0.4)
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
	var count := 9
	for i in range(count):
		var angle := rng.randf() * TAU
		var dist := rng.randf_range(1.5, radius)
		var pos := center + Vector3(cos(angle) * dist, 0, sin(angle) * dist)
		_create_banana_tree(pos, rng)

func _create_banana_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new()
	root.position = pos

	var trunk := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.12
	cyl.bottom_radius = 0.17
	cyl.height = rng.randf_range(3.6, 4.8)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.34, 0.27, 0.12)
	cyl.material = tmat
	trunk.mesh = cyl
	trunk.position.y = cyl.height * 0.5
	root.add_child(trunk)

	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.19, 0.43, 0.15)

	for j in range(4):
		var leaf := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.14, 0.04, rng.randf_range(1.5, 2.2))
		leaf.mesh = box
		leaf.material_override = leaf_mat
		leaf.position = Vector3(0, cyl.height - 0.25, 0)
		leaf.rotation_degrees = Vector3(
			rng.randf_range(-20, 20),
			j * 90.0 + rng.randf_range(-10, 10),
			rng.randf_range(-35, 35)
		)
		root.add_child(leaf)

	add_child(root)

func _create_simple_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var trunk := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.16
	cyl.bottom_radius = 0.25
	cyl.height = rng.randf_range(3.8, 5.5)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.29, 0.19, 0.13)
	cyl.material = tmat
	trunk.mesh = cyl
	trunk.position = pos + Vector3(0, cyl.height * 0.5, 0)
	add_child(trunk)

	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = rng.randf_range(1.2, 1.7)
	sphere.height = sphere.radius * 2.0
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.17, 0.33, 0.13)
	sphere.material = cmat
	crown.mesh = sphere
	crown.position = pos + Vector3(0, cyl.height + 0.5, 0)
	add_child(crown)

func _create_abandoned_village(center: Vector3, rng: RandomNumberGenerator) -> void:
	_create_ruined_house(center + Vector3(-5, 0, 0), 0)
	_create_ruined_house(center + Vector3(6, 0, -3), 20)
	_create_ruined_house(center + Vector3(0, 0, 7), -12)

	for i in range(6):
		var post := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.07
		cyl.bottom_radius = 0.09
		cyl.height = 1.3
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.27, 0.17, 0.10)
		cyl.material = mat
		post.mesh = cyl
		post.position = center + Vector3(-10 + i * 2.0, 0.65, 10)
		add_child(post)

func _create_ruined_house(pos: Vector3, rot_y: float) -> void:
	var house := Node3D.new()
	house.position = pos
	house.rotation_degrees.y = rot_y

	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.43, 0.36, 0.27)

	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.24, 0.17, 0.11)

	var floor := MeshInstance3D.new()
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(5.0, 0.22, 4.2)
	floor.mesh = floor_mesh
	floor.material_override = wall_mat
	floor.position.y = 0.11
	house.add_child(floor)

	var walls = [
		{"size": Vector3(5.0, 2.2, 0.22), "pos": Vector3(0, 1.2, -2.0)},
		{"size": Vector3(5.0, 2.2, 0.22), "pos": Vector3(0, 1.2, 2.0)},
		{"size": Vector3(0.22, 2.2, 4.0), "pos": Vector3(-2.4, 1.2, 0)},
		{"size": Vector3(0.22, 1.8, 4.0), "pos": Vector3(2.4, 1.0, 0)}
	]
	for w in walls:
		var wall := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = w["size"]
		wall.mesh = bm
		wall.material_override = wall_mat
		wall.position = w["pos"]
		house.add_child(wall)

	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(5.6, 0.18, 4.8)
	roof.mesh = roof_mesh
	roof.material_override = roof_mat
	roof.position = Vector3(0, 2.5, 0)
	roof.rotation_degrees.x = 10
	house.add_child(roof)

	add_child(house)