extends RefCounted

# This order is shared with the survivor profiles and the imported courier models.
const CHARACTERS = [
	{"name": "Rafiq Hasan", "role": "Courier", "region": "Dhaka, Bangladesh", "story": "When the power failed, he kept delivering messages between shelters. The hand-painted arrow on his jacket marks the old courier route.", "accent": Color("#36B7C3"), "jacket": Color("#244D61"), "pants": Color("#343A45")},
	{"name": "Aiko Nakamura", "role": "Samurai", "region": "Kyoto, Japan", "story": "Aiko practiced traditional sword forms for years before the collapse. She still starts her mornings with those forms before guiding people through the old lanes.", "accent": Color("#E8C47B"), "jacket": Color("#633A79"), "pants": Color("#292E4A")},
	{"name": "Mateo Reyes", "role": "Army Veteran", "region": "San Antonio, USA", "story": "Mateo uses his old logistics training to keep three shelters supplied. He sleeps wherever the deliveries end and keeps a bedroll on his pack.", "accent": Color("#E6AD79"), "jacket": Color("#9C4934"), "pants": Color("#433B37")},
	{"name": "Nabil Haddad", "role": "Archaeologist", "region": "Amman, Jordan", "story": "Nabil once kept field records for excavation teams. His notebook now tracks safe paths and water caches with the same care.", "accent": Color("#C3A36B"), "jacket": Color("#B99B65"), "pants": Color("#554334")},
	{"name": "Luna Costa", "role": "Former Stripper", "region": "Recife, Brazil", "story": "Luna danced onstage before the blackouts. She patched her old stage jacket for travel and now helps run a kitchen in the neighborhood where she used to work.", "accent": Color("#F0A0B6"), "jacket": Color("#A33868"), "pants": Color("#382B49")},
	{"name": "Dr. Amara Okafor", "role": "Doctor", "region": "Lagos, Nigeria", "story": "Amara started a clinic in a school after the hospital lost power. She carries her trauma bag on supply runs to treat injuries along the way.", "accent": Color("#D66A67"), "jacket": Color("#E1DCC8"), "pants": Color("#326D67")},
	{"name": "Arjun Mehta", "role": "Construction Worker", "region": "Mumbai, India", "story": "Arjun reinforced the shelters nearest his old work site. He brings the same scuffed hard hat and heavy tool belt to every repair.", "accent": Color("#F9CB53"), "jacket": Color("#C47B28"), "pants": Color("#403A33")},
	{"name": "Imani Mwangi", "role": "Ferry Mechanic", "region": "Mombasa, Kenya", "story": "Imani got a retired ferry running after fuel deliveries stopped. She still carries the wrench she uses to keep its tired pumps working.", "accent": Color("#B7D9E1"), "jacket": Color("#285B97"), "pants": Color("#283F58")},
	{"name": "Inés Rojas", "role": "Radio Technician", "region": "Valparaíso, Chile", "story": "Inés linked the hillside shelters with salvaged radios. She walks the ridges to find dead spots and repairs each relay on the way.", "accent": Color("#EBCB86"), "jacket": Color("#7A493B"), "pants": Color("#404454")},
	{"name": "Solveig Nilsen", "role": "Rescue Climber", "region": "Tromsø, Norway", "story": "Solveig guides stranded crews down iced-over roads and over broken bridges. She checks every rope before letting anyone clip in.", "accent": Color("#F2A59C"), "jacket": Color("#A52F39"), "pants": Color("#384C61")},
]


static func dress(model: Node3D, index: int, outfit: Dictionary) -> void:
	var body := model.get_node("Body") as Node3D
	var head := body.get_node("Head") as Node3D
	var accent: Color = outfit.accent
	var jacket: Color = outfit.jacket
	var cloth := jacket.lightened(0.16)
	var seam := jacket.darkened(0.29)
	var canvas := Color("#84745b")
	var leather := Color("#5a4839")
	var buckle := Color("#a49b82")
	match index:
		0:
			_scarf(body, accent)
			_bag(body, Vector3(0, 1.14, 0.223), Vector3(0.27, 0.32, 0.18), seam, accent)
			var patch := _box(body, Vector3(-0.109, 1.225, -0.169), Vector3(0.075, 0.084, 0.012), accent)
			_box(patch, Vector3(0, -0.009, -0.008), Vector3(0.013, 0.038, 0.008), Color("#d9d7c2"))
			_box(patch, Vector3(-0.01, 0.013, -0.008), Vector3(0.012, 0.026, 0.008), Color("#d9d7c2")).rotation.z = -0.68
			_box(patch, Vector3(0.01, 0.013, -0.008), Vector3(0.012, 0.026, 0.008), Color("#d9d7c2")).rotation.z = 0.68
		1:
			_box(body, Vector3(0, 0.988, 0), Vector3(0.345, 0.081, 0.284), accent)
			_box(body, Vector3(0, 1.224, -0.172), Vector3(0.046, 0.276, 0.030), accent).rotation.z = 0.56
			_box(body, Vector3(0.057, 1.249, -0.174), Vector3(0.034, 0.178, 0.028), cloth).rotation.z = -0.58
			for side in [-1.0, 1.0]:
				var arm := body.get_node("ArmL" if side < 0 else "ArmR") as Node3D
				var leg := body.get_node("LegL" if side < 0 else "LegR") as Node3D
				_box(arm, Vector3(0, -0.145, 0), Vector3(0.167, 0.224, 0.184), cloth)
				_box(arm, Vector3(0, -0.256, 0), Vector3(0.18, 0.041, 0.19), accent)
				for index_pleat in range(3):
					var taper: float = float(index_pleat) * 0.043 * side
					_box(leg, Vector3(taper, -0.17, -0.042), Vector3(0.045, 0.334, 0.211),
						outfit.pants.lightened(0.055 * index_pleat)).rotation.z = side * (0.05 + index_pleat * 0.035)
			var sheath := _box(body, Vector3(-0.23, 0.964, 0.045), Vector3(0.051, 0.055, 0.52), seam)
			sheath.rotation.x = 0.19
			_box(sheath, Vector3(0, 0.015, -0.302), Vector3(0.044, 0.04, 0.11), leather)
			_box(sheath, Vector3(0, 0.016, -0.251), Vector3(0.079, 0.033, 0.037), accent)
		2:
			_bag(body, Vector3(0, 1.13, 0.26), Vector3(0.37, 0.435, 0.24), seam, canvas)
			_cylinder(body, Vector3(0, 1.374, 0.263), 0.078, 0.386, accent).rotation.z = PI / 2
			for side in [-1.0, 1.0]:
				_box(body, Vector3(side * 0.124, 1.177, -0.154), Vector3(0.104, 0.287, 0.057), seam)
				_bag(body, Vector3(side * 0.1, 1.035, -0.206), Vector3(0.122, 0.099, 0.055), cloth, accent)
				var leg := body.get_node("LegL" if side < 0 else "LegR") as Node3D
				_box(leg, Vector3(side * 0.064, -0.124, 0.012), Vector3(0.10, 0.144, 0.14), canvas)
		3:
			_brim(head, cloth, accent, 0.346)
			_cylinder(head, Vector3(0, 0.274, 0.01), 0.143, 0.025, leather).scale.z = 0.9
			_diagonal_strap(body, leather, -0.55)
			_bag(body, Vector3(-0.181, 0.941, -0.055), Vector3(0.158, 0.226, 0.184), canvas, leather)
			_box(body, Vector3(0.106, 1.144, -0.174), Vector3(0.095, 0.088, 0.035), seam)
			_box(body, Vector3(0.105, 1.192, -0.172), Vector3(0.073, 0.068, 0.019), accent)
		4:
			_box(body, Vector3(0, 1.096, 0), Vector3(0.331, 0.061, 0.298), seam)
			for side in [-1.0, 1.0]:
				var jacket_panel := _box(body, Vector3(side * 0.104, 1.245, -0.147), Vector3(0.112, 0.215, 0.05), cloth)
				jacket_panel.rotation.z = -side * 0.16
				_box(body, Vector3(side * 0.113, 1.233, -0.179), Vector3(0.103, 0.026, 0.015), accent).rotation.z = side * 0.22
				_cylinder(head, Vector3(side * 0.118, 0.081, 0.013), 0.026, 0.018, accent).rotation.x = PI / 2
			var skirt := _cylinder(body, Vector3(0, 0.86, 0), 0.223, 0.194, Color("#684057"))
			skirt.scale = Vector3(1.0, 1.0, 0.73)
			_box(body, Vector3(-0.14, 0.87, -0.117), Vector3(0.061, 0.073, 0.022), accent).rotation.z = -0.31
			_bag(body, Vector3(-0.189, 0.96, 0.09), Vector3(0.11, 0.138, 0.12), canvas, cloth)
		5:
			var coat := Color("#c3c4b0")
			_coat_lower(body, coat)
			for side in [-1.0, 1.0]:
				_box(body, Vector3(side * 0.126, 1.149, -0.138), Vector3(0.09, 0.39, 0.054), coat)
				_box(body, Vector3(side * 0.159, 1.118, 0.013), Vector3(0.074, 0.42, 0.262), coat)
			_diagonal_strap(body, seam, 0.43)
			_bag(body, Vector3(0.198, 1.017, 0.044), Vector3(0.162, 0.213, 0.186), accent, coat)
			var patch := _box(body, Vector3(-0.127, 1.224, -0.175), Vector3(0.077, 0.073, 0.014), coat)
			_box(patch, Vector3(0, 0, -0.01), Vector3(0.050, 0.016, 0.007), accent)
			_box(patch, Vector3(0, 0, -0.01), Vector3(0.015, 0.05, 0.007), accent)
		6:
			for side in [-1.0, 1.0]:
				_box(body, Vector3(side * 0.119, 1.189, -0.156), Vector3(0.124, 0.292, 0.063), accent)
				_box(body, Vector3(side * 0.115, 1.139, -0.194), Vector3(0.123, 0.035, 0.016), Color("#d8d8b3"))
			_box(body, Vector3(0, 0.983, 0), Vector3(0.345, 0.069, 0.269), leather)
			_box(body, Vector3(0, 0.986, -0.143), Vector3(0.068, 0.048, 0.019), buckle)
			_bag(body, Vector3(-0.18, 0.933, 0.01), Vector3(0.147, 0.13, 0.153), leather, canvas)
			_brim(head, accent, accent, 0.31)
			_cylinder(head, Vector3(0, 0.328, 0.016), 0.11, 0.067, accent).scale.z = 1.12
			_box(head, Vector3(0, 0.328, 0.014), Vector3(0.061, 0.065, 0.225), accent.lightened(0.14))
		7:
			_box(body, Vector3(0, 1.173, -0.161), Vector3(0.021, 0.286, 0.018), accent)
			_box(body, Vector3(-0.103, 1.205, -0.165), Vector3(0.094, 0.114, 0.02), cloth)
			_box(body, Vector3(-0.102, 1.235, -0.18), Vector3(0.079, 0.013, 0.013), accent)
			_diagonal_strap(body, leather, -0.53)
			var wrench := _box(body, Vector3(-0.172, 0.989, 0.105), Vector3(0.038, 0.31, 0.038), buckle)
			wrench.rotation.z = -0.28
			_box(wrench, Vector3(0, 0.123, 0), Vector3(0.09, 0.052, 0.043), buckle)
			for side in [-1.0, 1.0]:
				_box(wrench, Vector3(side * 0.032, 0.167, 0), Vector3(0.024, 0.057, 0.043), buckle)
				var arm := body.get_node("ArmL" if side < 0 else "ArmR") as Node3D
				_box(arm, Vector3(0, -0.335, 0), Vector3(0.105, 0.132, 0.13), leather)
		8:
			_coat_lower(body, cloth)
			_diagonal_strap(body, leather, -0.63)
			_box(body, Vector3(0.016, 0.944, 0.128), Vector3(0.298, 0.31, 0.058), jacket)
			var radio := _box(body, Vector3(-0.119, 1.125, -0.198), Vector3(0.113, 0.157, 0.074), seam)
			_box(radio, Vector3(0, 0.035, -0.042), Vector3(0.064, 0.037, 0.012), accent)
			for bar in range(3):
				_box(radio, Vector3(0, -0.015 - bar * 0.014, -0.042), Vector3(0.054, 0.005, 0.009), buckle)
			_cylinder(radio, Vector3(-0.034, 0.165, 0.005), 0.008, 0.186, seam).rotation.z = -0.18
			_bag(body, Vector3(0.169, 0.921, 0.037), Vector3(0.146, 0.185, 0.18), leather, accent)
		9:
			_cylinder(head, Vector3(0, 0.291, 0.002), 0.122, 0.109, accent).scale.z = 0.91
			_cylinder(head, Vector3(0, 0.248, 0.002), 0.126, 0.036, accent.lightened(0.12)).scale.z = 0.92
			_scarf(body, accent)
			_box(body, Vector3(0, 1.154, 0), Vector3(0.351, 0.315, 0.326), cloth)
			for side in [-1.0, 1.0]:
				_box(body, Vector3(side * 0.117, 1.169, -0.179), Vector3(0.037, 0.254, 0.025), accent)
				var arm := body.get_node("ArmL" if side < 0 else "ArmR") as Node3D
				for index_rib in range(3):
					_box(arm, Vector3(0, -index_rib * 0.068 - 0.082, 0), Vector3(0.157, 0.057, 0.165), cloth)
			_bag(body, Vector3(0, 1.17, 0.253), Vector3(0.36, 0.418, 0.218), seam, accent)
			_rope(body, Vector3(0, 1.17, 0.373), 0.14, Color("#d6b177"))


static func _coat_lower(body: Node3D, color: Color) -> void:
	for side in [-1.0, 1.0]:
		var flap := _box(body, Vector3(side * 0.155, 0.873, 0.035), Vector3(0.084, 0.268, 0.267), color)
		flap.rotation.z = side * 0.08


static func _diagonal_strap(body: Node3D, color: Color, angle: float) -> void:
	_box(body, Vector3(0, 1.141, -0.171), Vector3(0.042, 0.385, 0.022), color).rotation.z = angle


static func _scarf(body: Node3D, accent: Color) -> void:
	_cylinder(body, Vector3(0, 1.449, 0.012), 0.115, 0.059, accent)
	_box(body, Vector3(-0.05, 1.397, -0.132), Vector3(0.069, 0.121, 0.025), accent).rotation.z = 0.15


static func _bag(body: Node3D, at: Vector3, size: Vector3, fabric: Color, strap: Color) -> void:
	_box(body, at, size, fabric)
	_box(body, at + Vector3(0, size.y * 0.33, size.z * 0.48), Vector3(size.x * 0.91, size.y * 0.28, 0.025), fabric.lightened(0.15))
	for side in [-1.0, 1.0]:
		_box(body, at + Vector3(side * size.x * 0.29, 0, size.z * 0.52), Vector3(0.031, size.y * 0.9, 0.014), strap)


static func _brim(head: Node3D, fabric: Color, band: Color, width: float) -> void:
	var cap := _cylinder(head, Vector3(0, 0.277, 0.01), width * 0.41, 0.094, fabric)
	cap.scale.z = 0.91
	var brim := _cylinder(head, Vector3(0, 0.237, -0.016), width * 0.52, 0.024, band)
	brim.scale.z = 1.08


static func _rope(body: Node3D, at: Vector3, radius: float, color: Color) -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = radius - 0.025
	ring.outer_radius = radius
	ring.rings = 12
	ring.ring_segments = 8
	for index in range(2):
		var coil := _mesh(body, at + Vector3(0.012 * index, 0.009 * index, 0.016 * index), ring, color)
		coil.rotation.x = PI / 2


static func _box(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size
	return _mesh(parent, at, shape, color)


static func _cylinder(parent: Node3D, at: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = radius * 0.92
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = 10
	return _mesh(parent, at, shape, color)


static func _mesh(parent: Node3D, at: Vector3, shape: Mesh, color: Color) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.94
	piece.mesh = shape
	piece.material_override = material
	parent.add_child(piece)
	piece.position = at
	return piece
