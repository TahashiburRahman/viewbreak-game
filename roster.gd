extends RefCounted

const Models = preload("res://models.gd")
const Courier = preload("res://assets/viewbreak/models/courier.glb")

static var _paint: StandardMaterial3D

static func apply_vertex_paint(scene: Node3D) -> void:
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.vertex_color_use_as_albedo = true
		_paint.roughness = 0.82
	for node in scene.find_children("*", "MeshInstance3D", true, false):
		node.material_override = _paint


const Survivor = preload("res://survivor_base.gd")
const Gear = preload("res://survivor_gear.gd")
const CHARACTERS = Gear.CHARACTERS
# Whole-model proportions preserve attachment alignment and the shared joint hierarchy.
const SHAPES = [Vector3(0.83, 1.10, 0.87), Vector3(0.91, 1.04, 0.91), Vector3(1.19, 1.09, 1.15), Vector3(1.02, 0.89, 1.09), Vector3(0.91, 0.97, 0.94), Vector3(0.98, 1.02, 0.95), Vector3(1.18, 0.86, 1.10), Vector3(1.09, 1.00, 1.18), Vector3(0.79, 0.93, 0.83), Vector3(1.04, 1.13, 1.07)]
const IDLE_POSES = [Vector3(-0.06, 0.035, 0.12), Vector3(0.01, -0.035, -0.09), Vector3(-0.035, 0.02, 0.06), Vector3(-0.12, 0.06, -0.12), Vector3(0.025, -0.08, 0.16), Vector3(-0.015, 0.045, -0.05), Vector3(-0.07, -0.045, 0.09), Vector3(-0.045, 0.07, -0.15), Vector3(-0.085, -0.06, 0.18), Vector3(-0.02, 0.025, -0.07)]


static func character(index: int) -> Node3D:
	var variant := clampi(index, 0, CHARACTERS.size() - 1)
	var outfit: Dictionary = CHARACTERS[variant]
	if variant == 0:
		var imported: Node3D = Courier.instantiate()
		var courier := imported.get_node("Courier") as Node3D
		imported.remove_child(courier)
		imported.free()
		courier.get_node("Body/LegR/Shin2").name = "Shin"
		apply_vertex_paint(courier)
		var grip := courier.get_node("Body/ArmR/Grip") as Node3D
		var tool := Models.blaster()
		grip.add_child(tool)
		tool.scale = Vector3.ONE * 0.64
		courier.set_meta("idle_pose", IDLE_POSES[variant])
		return courier
	var model := Survivor.build(variant, outfit)
	Gear.dress(model, variant, outfit)
	model.scale = SHAPES[variant]
	model.set_meta("idle_pose", IDLE_POSES[variant])
	return model


static func viewmodel(index: int) -> Node3D:
	var variant := clampi(index, 0, CHARACTERS.size() - 1)
	var outfit: Dictionary = CHARACTERS[variant]
	var model := Models.blaster()
	var skin := _color(Survivor.skin_tone(variant))
	var sleeve := _color(outfit.jacket)
	var cuff := _color(outfit.jacket.darkened(0.27))
	# Sleeves lead out of frame. The hands stay attached during recoil.
	_forearm(model, Vector3(0.06, -0.13, 0.10), Vector3(0.27, -0.29, 0.41), sleeve)
	_forearm(model, Vector3(-0.08, -0.037, -0.24), Vector3(-0.29, -0.34, 0.33), sleeve)
	_orb(model, Vector3(0.084, -0.127, 0.105), Vector3(0.11, 0.10, 0.12), cuff)
	_orb(model, Vector3(0.051, -0.081, 0.058), Vector3(0.10, 0.12, 0.105), skin)
	_orb(model, Vector3(-0.080, -0.004, -0.22), Vector3(0.098, 0.103, 0.15), skin)
	_orb(model, Vector3(-0.047, 0.022, -0.270), Vector3(0.109, 0.048, 0.072), skin)
	for finger in range(3):
		_orb(model, Vector3(0.026, -0.063 - finger * 0.023, -0.005), Vector3(0.093, 0.026, 0.043), skin)
	return model


static func _forearm(parent: Node3D, wrist: Vector3, elbow: Vector3, material: Material) -> void:
	var shape := CapsuleMesh.new()
	shape.radius = 0.056
	shape.height = wrist.distance_to(elbow) + 0.08
	shape.radial_segments = 10
	shape.rings = 4
	var mesh := Models._mesh(parent, wrist.lerp(elbow, 0.5), shape, material)
	mesh.quaternion = Quaternion(Vector3.UP, (elbow - wrist).normalized())


static func enemy(kind: String) -> Node3D:
	var model := Models.robot()
	if kind not in ["alien", "zombie", "monster"]:
		return model
	var body := model.get_node("Body") as Node3D
	var head := body.get_node("Head") as Node3D
	var left := body.get_node("ArmL") as Node3D
	var right := body.get_node("ArmR") as Node3D
	_hide_meshes(head)
	match kind:
		"alien":
			var graphite := _color(Color("#322b59"))
			var skin := _color(Color("#83ba68"))
			var light := _color(Color("#c2ff80"), 1.7)
			_recolor(model, Color("#393363"), Color("#c2ff80"))
			_orb(head, Vector3(0, 0.19, -0.03), Vector3(0.46, 0.43, 0.37), skin)
			_orb(head, Vector3(0, 0.06, -0.09), Vector3(0.29, 0.22, 0.29), skin)
			for side: float in [-1.0, 1.0]:
				var eye := _orb(head, Vector3(side * 0.125, 0.179, -0.202), Vector3(0.16, 0.115, 0.078), graphite)
				eye.rotation.z = side * 0.37
				_orb(eye, Vector3(side * 0.015, 0, -0.036), Vector3(0.071, 0.043, 0.022), light)
				var spine := _column(body, Vector3(side * 0.22, 1.35, 0.19), 0.086, 0.38, 0.01, graphite)
				spine.rotation.x = 0.45
				spine.rotation.z = -side * 0.28
		"zombie":
			var flesh := _color(Color("#67795c"))
			var scars := _color(Color("#897044"))
			var eye := _color(Color("#ffd17c"), 1.5)
			_recolor(model, Color("#514731"), Color("#d6a85c"))
			head.position.x = 0.07
			_orb(head, Vector3(0, 0.14, -0.021), Vector3(0.32, 0.31, 0.31), flesh)
			_slab(head, Vector3(-0.06, 0.052, -0.071), Vector3(0.26, 0.14, 0.23), scars).rotation.z = -0.17
			_slab(head, Vector3(-0.083, 0.14, -0.179), Vector3(0.087, 0.067, 0.028), eye)
			_slab(head, Vector3(0.081, 0.153, -0.166), Vector3(0.10, 0.055, 0.053), scars).rotation.z = 0.35
			_slab(body, Vector3(0.07, 1.17, -0.237), Vector3(0.46, 0.14, 0.07), scars).rotation.z = -0.31
			_hide_meshes(right)
			_orb(right, Vector3(0.015, -0.20, 0.015), Vector3(0.21, 0.40, 0.22), flesh)
			_orb(right, Vector3(0.025, -0.42, -0.03), Vector3(0.16, 0.13, 0.19), scars)
		"monster":
			var hide := _color(Color("#513860"))
			var bone := _color(Color("#ad909d"))
			var flame := _color(Color("#ff7291"), 2.0)
			_recolor(model, Color("#4c2845"), Color("#ff7291"))
			_orb(head, Vector3(0, 0.133, -0.052), Vector3(0.48, 0.28, 0.42), hide)
			_slab(head, Vector3(0, 0.077, -0.24), Vector3(0.33, 0.08, 0.096), bone)
			_slab(head, Vector3(0, 0.149, -0.265), Vector3(0.24, 0.027, 0.021), flame)
			for side: float in [-1.0, 1.0]:
				var horn := _column(head, Vector3(side * 0.216, 0.266, 0.058), 0.091, 0.31, 0.008, bone)
				horn.rotation = Vector3(0.39, 0, -side * 0.47)
				_column(body, Vector3(side * 0.18, 1.22, 0.29), 0.108, 0.49, 0.007, hide).rotation.x = 0.89
			for arm: Node3D in [left, right]:
				_orb(arm, Vector3(0, -0.26, 0), Vector3(0.29, 0.50, 0.25), hide)
				for claw: int in range(3):
					_column(arm, Vector3((claw - 1) * 0.061, -0.51, -0.067), 0.006, 0.16, 0.026, bone)
	return model


static func _recolor(model: Node3D, base: Color, accent: Color) -> void:
	var recolored: Dictionary[StandardMaterial3D, StandardMaterial3D] = {}
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var piece := node as MeshInstance3D
		var existing := piece.material_override as StandardMaterial3D
		if not existing:
			continue
		if recolored.has(existing):
			piece.material_override = recolored[existing]
			continue
		var material := existing.duplicate() as StandardMaterial3D
		if material.emission_enabled:
			material.albedo_color = accent
			material.emission = accent
		else:
			var shade := clampf(existing.albedo_color.get_luminance() * 4.0, 0.25, 1.0)
			material.albedo_color = base.darkened(1.0 - shade * 0.94)
		recolored[existing] = material
		piece.material_override = material


static func _hide_meshes(parent: Node3D) -> void:
	for child: Node in parent.get_children():
		if child is MeshInstance3D:
			child.hide()


static func _color(color: Color, emission: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.69
	if emission > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission
	return material


static func _slab(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	return Models._plate(parent, at, dimensions, material, 0.04)


static func _orb(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radius = 0.5
	shape.height = 1.0
	shape.radial_segments = 10
	shape.rings = 5
	var mesh := Models._mesh(parent, at, shape, material)
	mesh.scale = dimensions
	return mesh


static func _column(parent: Node3D, at: Vector3, bottom: float, height: float, top: float, material: Material) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.bottom_radius = bottom
	shape.top_radius = top
	shape.height = height
	shape.radial_segments = 8
	shape.rings = 0
	return Models._mesh(parent, at, shape, material)
