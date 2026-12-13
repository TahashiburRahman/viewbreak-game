extends Node3D
class_name District

const Roster = preload("res://scripts/characters/roster.gd")
const Relay = preload("res://assets/viewbreak/models/signal_relay.glb")
const Crate = preload("res://assets/viewbreak/models/power_crate.glb")
const Barrier = preload("res://assets/viewbreak/models/transit_barrier.glb")
const EDGE := 26.0
const CLEARANCE := 0.62
const CYAN := Color("#00e5ff")
const VIOLET := Color("#8b5cf6")
const WHITE := Color("#f5f7fa")
const ASPHALT := Color("#1c2230")
const GRAPHITE := Color("#2f3848")
const SHALE := Color("#465569")
const DARK := Color("#111624")
const STEEL := Color("#617184")
const AMBER := Color("#f4b876")

var spawn_points: Array[Vector3] = [
	Vector3(-23, 0, 19), Vector3(23, 0, 19), Vector3(-22, 0, -23),
	Vector3(22, 0, -23), Vector3(0, 0, -22),
]
var pickup_points: Array[Vector3] = [
	Vector3(-13, 0, -12), Vector3(13, 0, -12), Vector3(0, 0, 19),
]
var _obstacles: Array[Rect2] = []
var _interiors: Array[Rect2] = []
var _roofs: Array[Node3D] = []
var _materials: Dictionary = {}
var _navigation := AStarGrid2D.new()


func _ready() -> void:
	_build_lighting()
	_build_streets()
	_build_facility(Vector3(-13, 0, -9), "DATA EXCHANGE", "01  /  SERVER HALL", CYAN)
	_build_facility(Vector3(13, 0, -9), "POWER RELAY", "02  /  SERVICE HALL", VIOLET)
	_build_loading_bay(-1.0, CYAN)
	_build_loading_bay(1.0, VIOLET)
	_build_dispatch_landmarks()
	_build_navigation()


func _build_dispatch_landmarks() -> void:
	# Faceted city skyline sits outside the collision perimeter; use repeatable profiles.
	for side in [-1.0, 1.0]:
		for i in range(9):
			var h := 4.8 + float((i * 13 + int(side) * 17) & 7) * 1.39
			var x: float = -29.0 + i * 7.2
			var face := Vector3(x, h * 0.5, side * (36.7 + (i % 3) * 3.0))
			_box(self, face, Vector3(4.3 + float(i % 3), h, 6.2), Color("#26344b"))
			for floor_index in range(2, int(h), 3):
				_box(self, Vector3(x, float(floor_index), face.z - side * 3.11), Vector3(2.5, 0.1, 0.03), Color("#889297"), 0.25)
	_prop(Relay, Vector3(-2.0, 0, 12.7), Vector3(0.94, 1.82, 0.77))
	_prop(Crate, Vector3(2.9, 0, 2.2), Vector3(1.17, 0.80, 0.92))
	_prop(Barrier, Vector3(6.5, 0, 7.0), Vector3(2.48, 0.96, 0.72))
	_box(self, Vector3(-2.0, 0.027, 12.7), Vector3(2.3, 0.024, 2.1), AMBER, 0.32)
	_box(self, Vector3(-2.0, 0.039, 12.7), Vector3(2.05, 0.024, 1.85), DARK)
	_label(self, "DISPATCH RELAY", Vector3(-2.0, 0.059, 13.9), WHITE, 76, 0.0032, true)
	# Amber inlays identify the main street from both camera heights.
	for z in range(-20, 20, 3):
		_box(self, Vector3(-2.95, 0.038, z), Vector3(0.065, 0.022, 1.44), AMBER, 0.56)
		_box(self, Vector3(2.95, 0.038, z), Vector3(0.065, 0.022, 1.44), AMBER, 0.56)

func _prop(scene: PackedScene, at: Vector3, bounds: Vector3) -> void:
	var model := scene.instantiate() as Node3D
	add_child(model)
	model.position = at
	Roster.apply_vertex_paint(model)
	var block := StaticBody3D.new()
	block.collision_layer = 1
	block.collision_mask = 0
	add_child(block)
	block.position = at + Vector3.UP * bounds.y * 0.5
	var box := BoxShape3D.new()
	box.size = bounds
	var collision := CollisionShape3D.new()
	collision.shape = box
	block.add_child(collision)
	_obstacles.append(Rect2(Vector2(at.x, at.z) - Vector2(bounds.x, bounds.z) * 0.5, Vector2(bounds.x, bounds.z)))

func update_roofs(player_position: Vector3) -> void:
	var location := Vector2(player_position.x, player_position.z)
	for index in _interiors.size():
		_roofs[index].visible = not _interiors[index].has_point(location)


func walk_path(origin: Vector3, destination: Vector3) -> PackedVector3Array:
	var start := _nearest_walkable(origin)
	var finish := _nearest_walkable(destination)
	var waypoints := PackedVector3Array()
	if _navigation.is_point_solid(start) or _navigation.is_point_solid(finish):
		return waypoints
	var cells := _navigation.get_id_path(start, finish)
	# The first cell represents the character's current location.
	for index in range(1, cells.size()):
		waypoints.append(Vector3(cells[index].x, 0, cells[index].y))
	if not cells.is_empty():
		waypoints.append(Vector3(destination.x, 0, destination.z))
	return waypoints


func _nearest_walkable(point: Vector3) -> Vector2i:
	var center := Vector2i(clampi(roundi(point.x), -25, 25), clampi(roundi(point.z), -25, 25))
	if not _navigation.is_point_solid(center):
		return center
	var closest := center
	var distance := INF
	for z_offset in range(-2, 3):
		for x_offset in range(-2, 3):
			var cell := center + Vector2i(x_offset, z_offset)
			if not _navigation.is_in_boundsv(cell) or _navigation.is_point_solid(cell):
				continue
			var squared := Vector2(cell).distance_squared_to(Vector2(point.x, point.z))
			if squared < distance:
				distance = squared
				closest = cell
	return closest


func _build_navigation() -> void:
	_navigation.region = Rect2i(-25, -25, 51, 51)
	_navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_navigation.update()
	for obstacle in _obstacles:
		var expanded := obstacle.grow(CLEARANCE)
		var start := Vector2i(expanded.position.ceil()).clamp(Vector2i(-25, -25), Vector2i(25, 25))
		var finish := Vector2i(expanded.end.floor()).clamp(Vector2i(-25, -25), Vector2i(25, 25))
		for z in range(start.y, finish.y + 1):
			for x in range(start.x, finish.x + 1):
				_navigation.set_point_solid(Vector2i(x, z))


func _build_lighting() -> void:
	var atmosphere := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#17243a")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#bdcdff")
	environment.ambient_light_energy = 0.82
	environment.fog_enabled = true
	environment.fog_light_color = Color("#39465d")
	environment.fog_density = 0.008
	atmosphere.environment = environment
	add_child(atmosphere)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-58, -27, 0)
	moon.light_color = Color("#fff0d9")
	moon.light_energy = 0.82
	moon.shadow_enabled = true
	moon.add_to_group("district_shadows")
	moon.directional_shadow_max_distance = 58.0
	add_child(moon)


func _build_streets() -> void:
	_solid(self, Vector3(0, -0.45, 0), Vector3(53, 0.9, 53), ASPHALT, false)
	_box(self, Vector3(0, 0.005, 1), Vector3(7.2, 0.01, 50), DARK)
	_box(self, Vector3(0, 0.006, 4), Vector3(50, 0.012, 6.6), DARK)
	_box(self, Vector3(0, 0.014, 14), Vector3(12, 0.028, 12), GRAPHITE)
	for side in [-1.0, 1.0]:
		_box(self, Vector3(3.6 * side, 0.014, -12), Vector3(0.055, 0.027, 21), STEEL)
		_box(self, Vector3(6 * side, 0.031, 14), Vector3(0.055, 0.028, 12), CYAN, 0.6)
		_box(self, Vector3(0, 0.031, 14 + 6 * side), Vector3(12, 0.028, 0.055), CYAN, 0.6)
		_box(self, Vector3(13 * side, 0.02, 0.5), Vector3(15, 0.04, 1.8), SHALE)
		for x_index in range(4, 24, 3):
			_box(self, Vector3(float(x_index) * side, 0.02, 4), Vector3(1.1, 0.024, 0.06), STEEL)
		for x_index in range(1, 7):
			_box(self, Vector3((float(x_index) - 3.5) * 0.63, 0.028, 7.4 + side * 0.28),
				Vector3(0.36, 0.015, 0.34), STEEL)
		_boundary_panel(Vector3(side * EDGE, 1.25, 0), Vector3(0.5, 2.5, 52))
		_boundary_panel(Vector3(0, 1.25, side * EDGE), Vector3(52, 2.5, 0.5))
		_box(self, Vector3(side * 25.72, 2.31, 0), Vector3(0.06, 0.065, 51.2), VIOLET, 0.75)
		_box(self, Vector3(0, 2.31, side * 25.72), Vector3(51.2, 0.065, 0.06), VIOLET, 0.75)
	for z_index in range(-23, 0, 3):
		_box(self, Vector3(0, 0.013, float(z_index)), Vector3(0.08, 0.02, 1.05), STEEL)
	for line in range(-2, 3):
		_box(self, Vector3(0, 0.032, 14 + line * 2), Vector3(11.8, 0.015, 0.024), SHALE)
		_box(self, Vector3(line * 2, 0.032, 14), Vector3(0.024, 0.015, 11.8), SHALE)
	_label(self, "THE DIGITAL DISTRICT", Vector3(0, 0.053, 10.35), WHITE, 77, 0.0056, true)
	_label(self, "TRANSIT PLAZA", Vector3(0, 0.053, 15.1), SHALE, 64, 0.01, true)
	_label(self, "PERIMETER CLOSED", Vector3(0, 1.72, -25.72), AMBER, 56, 0.009)
	_label(self, "PERIMETER CLOSED", Vector3(0, 1.72, 25.72), AMBER, 56, 0.009, false, PI)
	for site in [Vector3(-5.35, 0, 8.6), Vector3(5.35, 0, 8.6),
		Vector3(-5.35, 0, 19.45), Vector3(5.35, 0, 19.45)]:
		_streetlight(site)
	_station(self, Vector3(0, 0, 19), CYAN)


func _boundary_panel(position: Vector3, size: Vector3) -> void:
	_solid(self, position, size, GRAPHITE, false)
	var along_x := size.x > size.z
	for index in range(-23, 24, 4):
		var detail := Vector3(index, -0.25, 0) if along_x else Vector3(0, -0.25, index)
		var dimension := Vector3(0.23, 1.7, 0.66) if along_x else Vector3(0.66, 1.7, 0.23)
		_box(self, position + detail, dimension, SHALE)


func _streetlight(position: Vector3) -> void:
	_solid(self, position + Vector3.UP * 0.2, Vector3(0.65, 0.4, 0.65), DARK)
	_box(self, position + Vector3.UP * 1.72, Vector3(0.21, 3.42, 0.24), SHALE)
	_box(self, position + Vector3.UP * 3.45, Vector3(0.90, 0.19, 0.55), GRAPHITE)
	_box(self, position + Vector3.UP * 3.34, Vector3(0.72, 0.055, 0.43), CYAN, 1.1)
	_light(self, position + Vector3.UP * 3.1, CYAN, 0.6, 7.0)


func _build_facility(center: Vector3, title: String, caption: String, accent: Color) -> void:
	var hall := Node3D.new()
	add_child(hall)
	hall.position = center
	_interiors.append(Rect2(center.x - 7.4, center.z - 7.0, 14.8, 14.65))
	_box(hall, Vector3(0, 0.013, 0), Vector3(15, 0.026, 15), GRAPHITE)
	_box(hall, Vector3(0, 0.028, 0), Vector3(3.2, 0.022, 14.8), DARK)
	for side in [-1.0, 1.0]:
		_solid(hall, Vector3(side * 7.5, 1.85, 0), Vector3(0.4, 3.7, 15.2), GRAPHITE)
		_solid(hall, Vector3(side * 4.72, 1.85, 7.5), Vector3(5.95, 3.7, 0.4), SHALE)
		_box(hall, Vector3(side * 1.75, 1.32, 7.51), Vector3(0.19, 2.64, 0.56), accent, 0.72)
		_box(hall, Vector3(side * 1.62, 0.043, 0), Vector3(0.045, 0.018, 14.8), accent, 0.42)
		_box(hall, Vector3(side * 7.28, 1.0, 0), Vector3(0.055, 0.075, 14.5), accent, 0.78)
		for section in range(-6, 7, 3):
			_box(hall, Vector3(side * 7.48, 1.75, section), Vector3(0.64, 3.5, 0.2), SHALE)
		for ornament in range(3):
			_box(hall, Vector3(side * (3.6 + ornament * 1.25), 1.65, 7.72),
				Vector3(0.82, 0.07, 0.04), accent, 0.55)
	_solid(hall, Vector3(0, 1.85, -7.5), Vector3(15.4, 3.7, 0.4), SHALE)
	_solid(hall, Vector3(0, 3.18, 7.5), Vector3(3.58, 1.05, 0.41), GRAPHITE, false)
	_box(hall, Vector3(0, 2.67, 7.52), Vector3(3.53, 0.105, 0.53), accent, 0.9)
	_label(hall, title, Vector3(0, 3.26, 7.75), WHITE, 68, 0.0047)
	_label(hall, caption, Vector3(0, 0.048, 6.55), WHITE, 66, 0.0046, true)
	_label(hall, caption, Vector3(0, 2.83, -7.27), WHITE, 66, 0.009)
	_box(hall, Vector3(0, 2.5, -7.26), Vector3(9.8, 0.06, 0.055), accent, 0.85)
	_box(hall, Vector3(0, 0.043, -0.8), Vector3(13.8, 0.018, 0.05), STEEL)
	_station(hall, Vector3(0, 0, -3), accent)
	for side in [-1.0, 1.0]:
		if accent == CYAN:
			for row in [-5.3, -3.4, 1.3, 3.2, 5.1]:
				_server(hall, Vector3(side * 4.65, 0, row), side, accent)
		else:
			for row in [-4.8, 1.5, 4.3]:
				_generator(hall, Vector3(side * 4.8, 0, row), side, accent)
		_solid(hall, Vector3(side * 6.5, 0.7, -6.6), Vector3(1.2, 1.4, 1.0), DARK)
		_box(hall, Vector3(side * 6.5, 0.75, -6.08), Vector3(0.68, 0.31, 0.04), accent, 0.8)
	var roof := Node3D.new()
	hall.add_child(roof)
	_roofs.append(roof)
	_box(roof, Vector3(0, 3.81, 0), Vector3(15.8, 0.27, 15.8), DARK)
	_box(roof, Vector3(0, 3.98, 0), Vector3(14.85, 0.09, 14.85), GRAPHITE)
	for side in [-1.0, 1.0]:
		_box(roof, Vector3(side * 7.63, 4.03, 0), Vector3(0.07, 0.08, 15.35), accent, 0.67)
		_box(roof, Vector3(0, 4.03, side * 7.63), Vector3(15.35, 0.08, 0.07), accent, 0.67)
		for fin in range(-5, 6):
			_box(roof, Vector3(side * 5.7, 4.19, fin * 0.54), Vector3(1.85, 0.38, 0.21), SHALE)
		_box(roof, Vector3(side * 5.7, 4.12, 0), Vector3(2.12, 0.22, 6.2), DARK)
	_label(roof, title, Vector3(0, 4.05, -0.65), WHITE, 80, 0.0072, true)
	_label(roof, caption, Vector3(0, 4.05, 0.48), accent, 58, 0.0062, true)
	_light(hall, Vector3(0, 2.65, 6.6), accent, 0.92, 7.5)
	_light(hall, Vector3(0, 2.68, -4.5), accent, 0.76, 8.0)


func _server(parent: Node3D, position: Vector3, side: float, accent: Color) -> void:
	_solid(parent, position + Vector3.UP * 1.03, Vector3(1.13, 2.06, 1.5), DARK)
	_box(parent, position + Vector3.UP * 2.08, Vector3(1.23, 0.14, 1.58), SHALE)
	for index in range(5):
		var rack := position + Vector3(-side * 0.575, 0.35 + index * 0.31, 0)
		_box(parent, rack, Vector3(0.045, 0.23, 1.18), GRAPHITE)
		_box(parent, rack + Vector3(-side * 0.028, 0.04, 0.38), Vector3(0.027, 0.042, 0.21), accent, 0.78)
		_box(parent, rack + Vector3(-side * 0.03, -0.025, -0.2), Vector3(0.03, 0.035, 0.55), STEEL)


func _generator(parent: Node3D, position: Vector3, side: float, accent: Color) -> void:
	_solid(parent, position + Vector3.UP * 0.7, Vector3(2.0, 1.4, 2.02), DARK)
	_box(parent, position + Vector3.UP * 1.42, Vector3(1.85, 0.2, 1.92), SHALE)
	for rib in range(-2, 3):
		_box(parent, position + Vector3(-side * 1.035, 0.74, rib * 0.31), Vector3(0.11, 0.94, 0.09), STEEL)
	_box(parent, position + Vector3(-side * 1.02, 1.24, 0), Vector3(0.09, 0.10, 1.43), accent, 0.85)
	_box(parent, position + Vector3(0.3 * side, 1.74, 0), Vector3(0.62, 0.49, 0.69), GRAPHITE)
	_box(parent, position + Vector3(0.3 * side, 2.01, 0), Vector3(0.45, 0.075, 0.49), accent, 0.9)


func _build_loading_bay(side: float, accent: Color) -> void:
	var bay := Node3D.new()
	add_child(bay)
	bay.position = Vector3(side * 16.5, 0, 16)
	_box(bay, Vector3(0, 0.024, 0), Vector3(11.8, 0.042, 10.5), GRAPHITE)
	for stripe in range(-4, 5):
		_box(bay, Vector3(stripe * 1.09, 0.05, -4.6), Vector3(0.6, 0.013, 0.19), AMBER)
	for load_index in range(2):
		var slot := Vector3((load_index - 0.5) * 4.85, 0, 1.25)
		var cladding := SHALE if load_index == 0 else GRAPHITE
		_solid(bay, slot + Vector3.UP * 1.23, Vector3(3.0, 2.46, 4.5), cladding)
		for rib in range(-4, 5):
			for face in [-1.0, 1.0]:
				_box(bay, slot + Vector3(face * 1.51, 1.23, rib * 0.45),
					Vector3(0.105, 2.04, 0.095), STEEL)
		_box(bay, slot + Vector3(0, 2.48, 0), Vector3(3.12, 0.12, 4.59), DARK)
		_box(bay, slot + Vector3(0, 2.56, 0), Vector3(2.5, 0.065, 0.22), accent, 0.62)
		_box(bay, slot + Vector3(0, 1.23, -2.26), Vector3(2.65, 2.12, 0.13), DARK)
		for rail in [-1.0, 1.0]:
			_box(bay, slot + Vector3(rail * 0.89, 1.21, -2.34), Vector3(0.065, 1.86, 0.075), STEEL)
		_label(bay, "SEALED", slot + Vector3(0, 1.57, -2.34), AMBER, 58, 0.005, false, PI)
	_label(bay, "FREIGHT  /  HOLDING", Vector3(0, 0.058, -3.72), WHITE, 68, 0.006, true)


func _station(parent: Node3D, position: Vector3, accent: Color) -> void:
	_box(parent, position + Vector3.UP * 0.04, Vector3(1.65, 0.065, 1.65), DARK)
	_box(parent, position + Vector3.UP * 0.078, Vector3(1.45, 0.02, 1.45), accent, 0.58)
	_box(parent, position + Vector3.UP * 0.092, Vector3(1.25, 0.018, 1.25), GRAPHITE)
	_box(parent, position + Vector3.UP * 0.108, Vector3(0.8, 0.019, 0.19), WHITE, 0.43)
	_box(parent, position + Vector3.UP * 0.108, Vector3(0.19, 0.019, 0.8), WHITE, 0.43)


func _light(parent: Node3D, position: Vector3, color: Color, energy: float, radius: float) -> void:
	var light := OmniLight3D.new()
	parent.add_child(light)
	light.position = position
	light.light_color = color
	light.light_energy = energy
	light.omni_range = radius


func _label(parent: Node3D, wording: String, position: Vector3, color: Color,
		size: int, pixel: float, flat := false, yaw := 0.0) -> void:
	var label := Label3D.new()
	parent.add_child(label)
	label.position = position
	label.rotation = Vector3(-PI / 2 if flat else 0.0, yaw, 0)
	label.text = wording
	label.font_size = size
	label.pixel_size = pixel
	label.modulate = color
	label.outline_size = 0
	label.double_sided = false


func _solid(parent: Node3D, position: Vector3, size: Vector3, color: Color, navigation := true) -> void:
	_box(parent, position, size, color).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var body := StaticBody3D.new()
	parent.add_child(body)
	body.position = position
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = size
	shape.shape = bounds
	body.add_child(shape)
	if navigation:
		var origin := (parent.global_transform * position) - size * 0.5
		_obstacles.append(Rect2(origin.x, origin.z, size.x, size.z))


func _box(parent: Node3D, position: Vector3, size: Vector3, color: Color, emission := 0.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = _material(color, emission)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	instance.position = position
	return instance


func _material(color: Color, emission: float) -> StandardMaterial3D:
	var key := [color, emission]
	if not _materials.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.82
		if emission > 0:
			material.emission_enabled = true
			material.emission = color
			material.emission_energy_multiplier = emission
		_materials[key] = material
	return _materials[key]
