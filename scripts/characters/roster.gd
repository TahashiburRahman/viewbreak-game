extends RefCounted

const Models = preload("res://scripts/characters/models.gd")
const SURVIVOR_MODELS := [
	preload("res://assets/viewbreak/models/courier.glb"),
	preload("res://assets/viewbreak/models/aiko.glb"),
	preload("res://assets/viewbreak/models/mateo.glb"),
	preload("res://assets/viewbreak/models/nabil.glb"),
	preload("res://assets/viewbreak/models/luna.glb"),
	preload("res://assets/viewbreak/models/amara.glb"),
	preload("res://assets/viewbreak/models/arjun.glb"),
	preload("res://assets/viewbreak/models/imani.glb"),
	preload("res://assets/viewbreak/models/ines.glb"),
	preload("res://assets/viewbreak/models/solveig.glb"),
]
const FACTION_MODELS := {
	"robot": preload("res://assets/viewbreak/models/robot.glb"),
	"alien": preload("res://assets/viewbreak/models/alien.glb"),
	"zombie": preload("res://assets/viewbreak/models/zombie.glb"),
	"monster": preload("res://assets/viewbreak/models/monster.glb"),
}

static var _paint: StandardMaterial3D
static var _rift_paint: ShaderMaterial
static var _survivor_paint: StandardMaterial3D

static func apply_vertex_paint(scene: Node3D, rift := false) -> void:
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.vertex_color_use_as_albedo = true
		_paint.roughness = 0.82
	# A narrow lavender rim separates the guardian from the purple floor.
	# Use the existing vertex paint and normals in one shared opaque pass.
	if rift and _rift_paint == null:
		var shader := Shader.new()
		shader.code = """
shader_type spatial;
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.82;
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = vec3(0.57, 0.23, 0.84) * smoothstep(0.33, 0.79, edge);
}
"""
		_rift_paint = ShaderMaterial.new()
		_rift_paint.shader = shader
	for node in scene.find_children("*", "MeshInstance3D", true, false):
		node.material_override = _rift_paint if rift else _paint


const Survivor = preload("res://scripts/characters/survivor_base.gd")
const Gear = preload("res://scripts/characters/survivor_gear.gd")
const CHARACTERS = Gear.CHARACTERS
# Whole-model proportions preserve attachment alignment and the shared joint hierarchy.
const SHAPES = [Vector3(0.83, 1.10, 0.87), Vector3(0.91, 1.04, 0.91), Vector3(1.19, 1.09, 1.15), Vector3(1.02, 0.89, 1.09), Vector3(0.91, 0.97, 0.94), Vector3(0.98, 1.02, 0.95), Vector3(1.18, 0.86, 1.10), Vector3(1.09, 1.00, 1.18), Vector3(0.79, 0.93, 0.83), Vector3(1.04, 1.13, 1.07)]
const IDLE_POSES = [Vector3(-0.06, 0.035, 0.12), Vector3(0.01, -0.035, -0.09), Vector3(-0.035, 0.02, 0.06), Vector3(-0.12, 0.06, -0.12), Vector3(0.025, -0.08, 0.16), Vector3(-0.015, 0.045, -0.05), Vector3(-0.07, -0.045, 0.09), Vector3(-0.045, 0.07, -0.15), Vector3(-0.085, -0.06, 0.18), Vector3(-0.02, 0.025, -0.07)]


# One featured pair per UTC day. Cycle the map offset after each roster
# pass so even non-coprime roster/map sizes visit every combination.
static func daily_pair(day: int, map_count: int) -> Vector2i:
	var turn := posmod(day, CHARACTERS.size() * map_count)
	var courier := turn % CHARACTERS.size()
	@warning_ignore("integer_division")
	var lap := turn / CHARACTERS.size()
	return Vector2i(courier, (courier + lap) % map_count)


static func _figure(scene: PackedScene, body_name: String, rift := false) -> Node3D:
	var imported := scene.instantiate()
	var model := imported.get_node(body_name) as Node3D
	imported.remove_child(model)
	imported.free()
	var leg := model.get_node("Body/LegR")
	if leg.has_node("Shin2"):
		leg.get_node("Shin2").name = "Shin"
	elif leg.has_node("ShinR"):
		leg.get_node("ShinR").name = "Shin"
	apply_vertex_paint(model, rift)
	return model

static func character(index: int) -> Node3D:
	var variant := clampi(index, 0, CHARACTERS.size() - 1)
	var model := _figure(SURVIVOR_MODELS[variant], "Courier")
	# A soft fabric edge separates the painted silhouette from dark scenery.
	# Keep the original vertex palette and a single opaque material pass.
	if _survivor_paint == null:
		_survivor_paint = _paint.duplicate() as StandardMaterial3D
		_survivor_paint.rim_enabled = true
		_survivor_paint.rim = 0.34
		_survivor_paint.rim_tint = 0.58
	for piece in model.find_children("*", "MeshInstance3D", true, false):
		piece.material_override = _survivor_paint
	var grip := model.get_node_or_null("Body/ArmR/Grip") as Node3D
	if grip != null:
		var kit := Models.blaster()
		grip.add_child(kit)
		kit.scale = Vector3.ONE * 0.64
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
	return _figure(FACTION_MODELS.get(kind, FACTION_MODELS.robot), "Faction", kind == "monster")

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
