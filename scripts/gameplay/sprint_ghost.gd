extends RefCounted
## One previous route, one live trace. Y stores active time, not world height.
const LIMIT := 302
var route := Vector2i(-1, -1)
var prior := PackedVector3Array()
var live := PackedVector3Array()
var marker: Node3D
var cursor := 0

func available(key: Vector2i) -> bool:
	return key == route and prior.size() >= 2

func reset() -> void:
	if is_instance_valid(marker):
		marker.hide()
		marker.queue_free()
	marker = null
	live.clear()
	cursor = 0

func begin(arena: Node3D, origin: Vector3, key: Vector2i, replay: bool) -> void:
	live.append(Vector3(origin.x, 0, origin.z))
	if not replay or not available(key):
		return
	marker = Node3D.new()
	marker.name = "SprintGhost"
	arena.add_child(marker)
	for i in 3:
		var piece := MeshInstance3D.new()
		var box := BoxMesh.new()
		var side: float = [0.74, 0.60, 0.25][i]
		box.size = Vector3(side, 0.015, side)
		piece.mesh = box
		piece.rotation.y = PI / 4.0
		piece.position.y = 0.16 + i * 0.02
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ink := StandardMaterial3D.new()
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ink.albedo_color = [Color("#291633"), Color("#ff4f9b"), Color.WHITE][i]
		piece.material_override = ink
		marker.add_child(piece)
	marker.position = origin

func tick(time: float, point: Vector3, scoped: bool) -> void:
	if live.size() < LIMIT - 1 and time - live[-1].y >= 0.09999:
		live.append(Vector3(point.x, time, point.z))
	if not marker:
		return
	marker.visible = not scoped and time <= prior[-1].y
	if not marker.visible:
		return
	while cursor + 2 < prior.size() and prior[cursor + 1].y < time:
		cursor += 1
	var a := prior[cursor]
	var b := prior[cursor + 1]
	var p := a.lerp(b, inverse_lerp(a.y, b.y, time))
	marker.position = Vector3(p.x, 0, p.z)

func finish(key: Vector2i, time: float, point: Vector3) -> void:
	if not live.is_empty() and time > live[-1].y and live.size() < LIMIT:
		live.append(Vector3(point.x, time, point.z))
	route = key
	prior = live.duplicate()
	reset()
