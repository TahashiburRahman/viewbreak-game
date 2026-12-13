extends RefCounted

const Models = preload("res://scripts/characters/models.gd")

# Keep profile indices aligned with Roster.CHARACTERS: the first-person hands use the same skin palette.
# The body and facial proportions below drive the procedural survivor model.
const PROFILES = [
	{"skin": "#bc8468", "hair": "#241b1e", "eyes": "#4d615a", "build": Vector3.ONE, "face": Vector3.ONE, "features": Vector3.ONE, "brow": 0.11, "cut": "crop"},
	{"skin": "#c29a82", "hair": "#282123", "eyes": "#433a30", "build": Vector3(0.96, 0.95, 0.97), "face": Vector3(0.94, 0.98, 0.99), "features": Vector3(0.84, 1.03, 0.91), "brow": 0.21, "cut": "bun"},
	{"skin": "#ae785a", "hair": "#3b2a23", "eyes": "#584737", "build": Vector3(1.18, 1.12, 1.10), "face": Vector3(1.07, 1.01, 1.04), "features": Vector3(1.21, 1.01, 1.06), "brow": 0.15, "cut": "close_crop"},
	{"skin": "#b07d63", "hair": "#77716a", "eyes": "#473c31", "build": Vector3(0.97, 0.99, 1.09), "face": Vector3(0.98, 1.06, 1.04), "features": Vector3(0.95, 0.84, 1.20), "brow": 0.02, "cut": "beard", "weathered": true},
	{"skin": "#be8060", "hair": "#4c302d", "eyes": "#69503c", "build": Vector3(0.91, 1.09, 0.94), "face": Vector3(0.98, 0.95, 0.99), "features": Vector3(0.89, 1.16, 0.95), "brow": 0.07, "cut": "curls"},
	{"skin": "#80523e", "hair": "#2c2422", "eyes": "#4c352a", "build": Vector3(0.88, 0.94, 0.92), "face": Vector3(0.91, 1.05, 0.98), "features": Vector3(0.92, 0.92, 1.07), "brow": 0.05, "cut": "tied_twists"},
	{"skin": "#a67455", "hair": "#302723", "eyes": "#47382d", "build": Vector3(1.08, 1.02, 1.06), "face": Vector3(0.99, 1.02, 1.02), "features": Vector3(1.02, 0.96, 1.02), "brow": 0.13, "cut": "work_cut"},
	{"skin": "#684535", "hair": "#292221", "eyes": "#42322c", "build": Vector3(1.06, 1.07, 1.03), "face": Vector3(1.03, 0.96, 1.03), "features": Vector3(1.03, 1.11, 1.12), "brow": 0.17, "cut": "coils"},
	{"skin": "#c29175", "hair": "#3b2221", "eyes": "#564436", "build": Vector3(0.87, 0.91, 0.92), "face": Vector3(0.94, 0.98, 0.97), "features": Vector3(0.86, 1.08, 0.94), "brow": 0.18, "cut": "side_cut"},
	{"skin": "#cb9b86", "hair": "#918176", "eyes": "#53645e", "build": Vector3(1.01, 0.98, 1.07), "face": Vector3(0.98, 1.04, 1.01), "features": Vector3(1.01, 0.90, 1.04), "brow": 0.04, "cut": "braid", "weathered": true},
]


static func skin_tone(index: int) -> Color:
	return Color(PROFILES[clampi(index, 0, PROFILES.size() - 1)].skin)


static func build(index: int, outfit: Dictionary) -> Node3D:
	var profile: Dictionary = PROFILES[clampi(index, 0, PROFILES.size() - 1)]
	var model := Node3D.new()
	var body := _joint(model, "Body", Vector3.ZERO)
	var build_shape: Vector3 = profile.build
	var width := build_shape.x
	var hips := build_shape.y
	var depth := build_shape.z
	var jacket: Color = outfit.jacket
	var pants: Color = outfit.pants
	var accent: Color = outfit.accent
	var skin_color := skin_tone(index)
	var skin := _material(skin_color)
	var cloth := _material(jacket)
	var cloth_edge := _material(jacket.lightened(0.16))
	var seam := _material(jacket.darkened(0.35))
	var trouser := _material(pants)
	var trouser_wear := _material(pants.lightened(0.12))
	var leather := _material(pants.darkened(0.46))
	var sole := _material(Color("#282624"))
	var metal := _material(Color("#91877b"))

	_oval(body, Vector3(0, 0.91, 0.015), Vector3(0.36 * hips, 0.22, 0.245 * depth), trouser)
	_wrap(body, Vector3(0, 1.137, 0.018), Vector3(0.385 * width, 0.48, 0.252 * depth), 1.09, 0.82 * hips / width, cloth)
	_oval(body, Vector3(0, 1.30, 0.015), Vector3(0.44 * width, 0.145, 0.246 * depth), cloth)
	_wrap(body, Vector3(0, 1.411, -0.005), Vector3(0.12, 0.155, 0.12), 0.91, 1.1, skin)
	_wrap(body, Vector3(0, 1.381, 0), Vector3(0.172, 0.076, 0.16), 0.91, 1.05, cloth_edge)
	_wrap(body, Vector3(0, 0.974, 0.008), Vector3(0.362 * hips, 0.058, 0.252 * depth), 1.0, 1.0, leather)
	_patch(body, Vector3(-0.033, 0.977, -0.124), Vector3(0.071, 0.036, 0.016), metal)
	_patch(body, Vector3(-0.033, 0.977, -0.135), Vector3(0.045, 0.019, 0.007), leather)
	_patch(body, Vector3(0, 1.164, -0.125), Vector3(0.013, 0.326, 0.009), seam)
	_patch(body, Vector3(-0.114 * width, 1.203, -0.114), Vector3(0.127, 0.117, 0.029), cloth_edge).rotation.z = -0.07
	_patch(body, Vector3(-0.114 * width, 1.244, -0.134), Vector3(0.126, 0.022, 0.013), seam)
	_patch(body, Vector3(0.127 * width, 1.228, -0.126), Vector3(0.043, 0.023, 0.012), _material(accent.lerp(jacket, 0.50)))
	_patch(body, Vector3(0.104 * width, 1.078, -0.11), Vector3(0.051, 0.076, 0.015), _material(jacket.darkened(0.14))).rotation.z = -0.27

	var head := _joint(body, "Head", Vector3(0, 1.46, 0))
	var face := _joint(head, "Face", Vector3.ZERO)
	face.scale = profile.face
	_face(face, profile, skin_color)

	for side: float in [-1.0, 1.0]:
		var suffix := "L" if side < 0.0 else "R"
		var arm := _joint(body, "Arm" + suffix, Vector3(side * 0.232 * width, 1.30, 0))
		_oval(arm, Vector3(-side * 0.025, 0.001, 0.001), Vector3(0.154 * width, 0.097, 0.163), cloth)
		var sleeve := _wrap(arm, Vector3(side * 0.025, -0.167, 0.002), Vector3(0.146 * width, 0.424, 0.162), 1.08, 0.64, cloth)
		sleeve.rotation = Vector3(0.036, 0, side * 0.122)
		var wrist := _wrap(arm, Vector3(side * 0.050, -0.378, -0.006), Vector3(0.096 * width, 0.039, 0.105), 1.0, 0.94, cloth)
		wrist.rotation.z = side * 0.122
		_patch(arm, Vector3(side * 0.034, -0.215, 0.059), Vector3(0.056, 0.087, 0.014), _material(jacket.darkened(0.16)))
		_oval(arm, Vector3(side * 0.055, -0.432, -0.012), Vector3(0.090, 0.109, 0.085), skin)
		_oval(arm, Vector3(side * 0.036, -0.449, -0.050), Vector3(0.039, 0.060, 0.045), skin)

		var leg := _joint(body, "Leg" + suffix, Vector3(side * 0.104 * hips, 0.84, 0))
		_wrap(leg, Vector3(side * 0.005, -0.123, 0.014), Vector3(0.177 * hips, 0.318, 0.194), 1.05, 0.88, trouser)
		_oval(leg, Vector3(side * 0.014, -0.307, -0.004), Vector3(0.143 * hips, 0.151, 0.153), trouser)
		_patch(leg, Vector3(side * 0.07, -0.125, -0.011), Vector3(0.061, 0.153, 0.126), trouser_wear)
		var shin := _joint(leg, "Shin", Vector3(side * 0.014, -0.355, -0.008))
		_wrap(shin, Vector3(0, -0.138, 0.013), Vector3(0.136 * width, 0.318, 0.148), 1.0, 0.83, trouser)
		_patch(shin, Vector3(0, -0.030, -0.058), Vector3(0.077, 0.055, 0.013), trouser_wear).rotation.z = side * 0.2
		_wrap(shin, Vector3(0, -0.318, 0.013), Vector3(0.117 * width, 0.200, 0.136), 0.96, 1.0, leather)
		_oval(shin, Vector3(0, -0.394, -0.050), Vector3(0.151 * width, 0.150, 0.243), leather)
		_patch(shin, Vector3(0, -0.468, -0.052), Vector3(0.157 * width, 0.034, 0.250), sole)
		_patch(shin, Vector3(0, -0.378, -0.104), Vector3(0.089 * width, 0.012, 0.055), trouser_wear).rotation.x = -0.39

	var weapon := Models.blaster()
	weapon.position = Vector3(0.035, -0.439, -0.068)
	body.get_node("ArmR").add_child(weapon)
	return model


static func _face(head: Node3D, profile: Dictionary, color: Color) -> void:
	var skin := _material(color)
	var shadow := _material(color.darkened(0.19))
	var highlight := _material(color.lightened(0.09))
	var lip := _material(color.lerp(Color("#733d3b"), 0.38))
	var hair_color := Color(profile.hair)
	var hair := _material(hair_color)
	var brow := _material(hair_color.darkened(0.20))
	var whites := _material(Color("#e2d7c7"))
	var iris := _material(Color(profile.eyes))
	var pupil := _material(Color("#1c1a1a"))
	var cut: String = profile.cut
	var features: Vector3 = profile.features
	var brow_angle: float = profile.brow
	var weathered: bool = profile.get("weathered", false)

	_oval(head, Vector3(0, 0.132, 0.004), Vector3(0.216, 0.267, 0.214), skin)
	_oval(head, Vector3(0, 0.108, -0.035), Vector3(0.183 * features.y, 0.181, 0.181), skin)
	_oval(head, Vector3(0, 0.052, -0.070), Vector3(0.133 * features.x, 0.104, 0.124), skin)
	for side: float in [-1.0, 1.0]:
		_oval(head, Vector3(side * 0.107, 0.113, -0.005), Vector3(0.036, 0.078, 0.052), shadow)
		_oval(head, Vector3(side * 0.114, 0.123, -0.017), Vector3(0.024, 0.060, 0.046), skin)
		_oval(head, Vector3(side * 0.059 * features.y, 0.111, -0.101), Vector3(0.075 * features.y, 0.052, 0.051), highlight)
		var socket := _oval(head, Vector3(side * 0.050, 0.150, -0.115), Vector3(0.054, 0.030, 0.032), shadow)
		socket.rotation.z = side * 0.11
		_oval(head, Vector3(side * 0.049, 0.152, -0.132), Vector3(0.044, 0.019, 0.012), whites)
		_oval(head, Vector3(side * 0.050, 0.152, -0.138), Vector3(0.019, 0.019, 0.008), iris)
		_oval(head, Vector3(side * 0.050, 0.152, -0.142), Vector3(0.009, 0.011, 0.005), pupil)
		var eye_brow := _oval(head, Vector3(side * 0.049, 0.176, -0.127), Vector3(0.059, 0.013, 0.019), brow)
		eye_brow.rotation.z = side * brow_angle
		if weathered:
			_oval(head, Vector3(side * 0.059, 0.129, -0.133), Vector3(0.046, 0.007, 0.011), shadow).rotation.z = side * -0.15
			_oval(head, Vector3(side * 0.059, 0.087, -0.124), Vector3(0.007, 0.043, 0.012), shadow).rotation.z = side * 0.43
	_oval(head, Vector3(0, 0.127, -0.124), Vector3(0.040, 0.070, 0.048 * features.z), skin)
	_oval(head, Vector3(0, 0.104, -0.147), Vector3(0.047 * features.z, 0.027, 0.034 * features.z), highlight)
	_oval(head, Vector3(0, 0.073, -0.133), Vector3(0.073, 0.010, 0.018), lip)
	_oval(head, Vector3(0, 0.065, -0.130), Vector3(0.053, 0.009, 0.017), highlight)
	_hair(head, cut, hair, hair_color, skin)


static func _hair(head: Node3D, cut: String, base: Material, color: Color, skin: Material) -> void:
	var sheen := _material(color.lightened(0.14))
	if cut != "close_crop":
		_oval(head, Vector3(0, 0.189, 0.041), Vector3(0.226, 0.176, 0.183), base)
		_oval(head, Vector3(0, 0.225, 0.016), Vector3(0.218, 0.106, 0.203), base)
	match cut:
		"crop":
			_oval(head, Vector3(0.006, 0.231, -0.045), Vector3(0.212, 0.081, 0.16), base)
			_oval(head, Vector3(0.038, 0.239, -0.077), Vector3(0.143, 0.037, 0.073), sheen).rotation.z = -0.15
		"bun":
			_oval(head, Vector3(0, 0.216, 0.118), Vector3(0.108, 0.103, 0.131), base)
			_wrap(head, Vector3(0, 0.213, 0.152), Vector3(0.095, 0.021, 0.087), 1.0, 1.0, sheen).rotation.x = PI / 2
			_oval(head, Vector3(-0.052, 0.221, -0.050), Vector3(0.121, 0.045, 0.153), sheen).rotation.z = 0.24
		"close_crop":
			_oval(head, Vector3(0, 0.217, 0.008), Vector3(0.215, 0.114, 0.206), base)
			_oval(head, Vector3(0, 0.240, -0.027), Vector3(0.191, 0.072, 0.146), sheen)
			for side: float in [-1.0, 1.0]:
				_oval(head, Vector3(side * 0.091, 0.177, 0.040), Vector3(0.044, 0.098, 0.143), base)
		"braid":
			_oval(head, Vector3(-0.040, 0.21, -0.064), Vector3(0.165, 0.08, 0.138), sheen).rotation.z = 0.33
			for knot: int in range(5):
				var step := float(knot)
				_oval(head, Vector3(0.067 + step * 0.013, 0.167 - step * 0.056, 0.105 - step * 0.025), Vector3(0.089 - step * 0.009, 0.086, 0.083), base if knot % 2 == 0 else sheen)
		"work_cut":
			_oval(head, Vector3(0.028, 0.224, -0.042), Vector3(0.171, 0.073, 0.179), base).rotation.z = -0.19
			_oval(head, Vector3(0, 0.087, -0.143), Vector3(0.086, 0.016, 0.021), base)
		"beard":
			_oval(head, Vector3(0, 0.058, -0.068), Vector3(0.172, 0.100, 0.153), base)
			_oval(head, Vector3(0, 0.023, -0.086), Vector3(0.121, 0.095, 0.113), sheen)
			_oval(head, Vector3(0, 0.081, -0.141), Vector3(0.123, 0.023, 0.032), base)
			_oval(head, Vector3(0, 0.067, -0.149), Vector3(0.058, 0.008, 0.013), skin)
			_oval(head, Vector3(0.048, 0.243, -0.038), Vector3(0.139, 0.054, 0.165), sheen).rotation.z = -0.15
		"side_cut":
			_oval(head, Vector3(-0.074, 0.189, -0.058), Vector3(0.138, 0.112, 0.166), base).rotation.z = 0.40
			_oval(head, Vector3(-0.072, 0.211, -0.097), Vector3(0.151, 0.062, 0.100), sheen).rotation.z = 0.36
			_oval(head, Vector3(0.086, 0.201, 0.036), Vector3(0.045, 0.082, 0.136), base)
		"curls":
			for ring: int in range(10):
				var angle := float(ring) * TAU / 10.0
				_oval(head, Vector3(cos(angle) * 0.092, 0.234 + sin(angle * 3.0) * 0.010, sin(angle) * 0.081), Vector3(0.089, 0.089, 0.087), sheen if ring % 3 == 0 else base)
			_oval(head, Vector3(0, 0.252, 0.021), Vector3(0.174, 0.109, 0.188), base)
			_oval(head, Vector3(-0.106, 0.123, 0.040), Vector3(0.081, 0.149, 0.128), base)
		"tied_twists":
			for strand: int in range(5):
				var across := float(strand - 2)
				_oval(head, Vector3(across * 0.039, 0.248 - absf(across) * 0.014, 0.019), Vector3(0.040, 0.071, 0.185), sheen if strand % 2 == 0 else base)
			_oval(head, Vector3(0, 0.117, 0.127), Vector3(0.102, 0.121, 0.100), base)
		"coils":
			for strand: int in range(12):
				var angle := float(strand) * TAU / 12.0
				var center := Vector3(cos(angle) * 0.099, 0.223 + sin(angle) * 0.022, sin(angle) * 0.093)
				_oval(head, center, Vector3(0.063, 0.066, 0.065), sheen if strand % 3 == 0 else base)
			_oval(head, Vector3(0, 0.251, 0.049), Vector3(0.183, 0.087, 0.169), base)


static func _joint(parent: Node3D, label: String, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = label
	node.position = at
	parent.add_child(node)
	return node


static func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.91
	return material


static func _oval(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1
	mesh.radial_segments = 11
	mesh.rings = 6
	var result := Models._mesh(parent, at, mesh, material)
	result.scale = dimensions
	return result


static func _wrap(parent: Node3D, at: Vector3, dimensions: Vector3, top: float, bottom: float, material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top * 0.5
	mesh.bottom_radius = bottom * 0.5
	mesh.height = 1
	mesh.radial_segments = 9
	mesh.rings = 0
	var result := Models._mesh(parent, at, mesh, material)
	result.scale = dimensions
	return result


static func _patch(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	return Models._plate(parent, at, dimensions, material, 0.012)
