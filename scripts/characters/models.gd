class_name Models
extends RefCounted


static func robot() -> Node3D:
	var model := Node3D.new()
	var ink := _material("#1b1828")
	var graphite := _material("#393048")
	var edge := _material("#6a567b")
	var purple := _material("#ab71ff", 2.0)
	var body := _joint(model, "Body", Vector3.ZERO)

	_plate(body, Vector3(0, 0.79, 0), Vector3(0.42, 0.23, 0.32), ink, 0.06)
	_plate(body, Vector3(0, 1.07, 0.035), Vector3(0.61, 0.43, 0.43), graphite, 0.11)
	_plate(body, Vector3(0, 1.07, -0.196), Vector3(0.34, 0.29, 0.08), ink, 0.037)
	_plate(body, Vector3(0, 1.07, -0.246), Vector3(0.13, 0.13, 0.02), edge, 0.032).rotation.z = PI / 4
	_plate(body, Vector3(0, 1.07, -0.261), Vector3(0.075, 0.075, 0.019), purple, 0.015).rotation.z = PI / 4
	for side: float in [-1.0, 1.0]:
		_plate(body, Vector3(side * 0.20, 1.13, 0.258), Vector3(0.14, 0.29, 0.13), ink, 0.026)
		_plate(body, Vector3(side * 0.20, 1.14, 0.33), Vector3(0.046, 0.17, 0.04), purple, 0.01)

	var head := _joint(body, "Head", Vector3(0, 1.29, -0.029))
	_plate(head, Vector3(0, 0.10, 0), Vector3(0.41, 0.25, 0.34), ink, 0.09)
	_plate(head, Vector3(0, 0.172, 0.06), Vector3(0.36, 0.12, 0.26), graphite, 0.045)
	for side: float in [-1.0, 1.0]:
		_plate(head, Vector3(side * 0.111, 0.101, -0.165), Vector3(0.122, 0.039, 0.036), purple, 0.009).rotation.z = -side * 0.25
		_plate(head, Vector3(side * 0.21, 0.10, 0.04), Vector3(0.087, 0.14, 0.17), edge, 0.032)
	_plate(head, Vector3(0.16, 0.25, 0.09), Vector3(0.026, 0.14, 0.025), edge, 0.008).rotation.z = -0.25
	_plate(head, Vector3(0.177, 0.316, 0.09), Vector3(0.034, 0.036, 0.029), purple, 0.008)
	_robot_limbs(body, ink, graphite, edge, purple)
	return model


static func blaster() -> Node3D:
	var weapon := Node3D.new()
	var ink := _material("#141924")
	var graphite := _material("#2e384b")
	var edge := _material("#52617b")
	var cyan := _material("#00e5ff", 2.1)
	_plate(weapon, Vector3(0, -0.041, 0.025), Vector3(0.096, 0.20, 0.11), ink, 0.022).rotation.x = -0.23
	_plate(weapon, Vector3(0, 0.101, -0.102), Vector3(0.175, 0.142, 0.39), graphite, 0.041)
	_plate(weapon, Vector3(0, 0.103, -0.256), Vector3(0.125, 0.104, 0.13), ink, 0.027)
	_plate(weapon, Vector3(0, 0.103, -0.321), Vector3(0.094, 0.075, 0.028), edge, 0.016)
	_plate(weapon, Vector3(0, 0.103, -0.338), Vector3(0.049, 0.035, 0.01), cyan, 0.006)
	_plate(weapon, Vector3(0, 0.179, -0.06), Vector3(0.073, 0.028, 0.134), ink, 0.009)
	_plate(weapon, Vector3(0, 0.198, -0.089), Vector3(0.022, 0.009, 0.043), cyan, 0.004)
	for side: float in [-1.0, 1.0]:
		_plate(weapon, Vector3(side * 0.093, 0.113, -0.134), Vector3(0.033, 0.076, 0.23), edge, 0.015)
		_plate(weapon, Vector3(side * 0.114, 0.116, -0.142), Vector3(0.01, 0.019, 0.18), cyan, 0.005)
	return weapon


static func animate(model: Node3D, style: String, time: float, weight: float, delta: float = 0.0) -> void:
	var body := model.get_node("Body") as Node3D
	var head := body.get_node("Head") as Node3D
	var left_arm := body.get_node("ArmL") as Node3D
	var right_arm := body.get_node("ArmR") as Node3D
	var left_leg := body.get_node("LegL") as Node3D
	var right_leg := body.get_node("LegR") as Node3D
	var amount := clampf(weight, 0.0, 1.0)
	var stride := 0.0
	var bob := sin(time * 3.2) * 0.008
	var lean := 0.0
	var tilt := 0.0
	var head_turn := sin(time * 1.6) * 0.075
	var aim := 0.0
	var drop := 0.0
	var brace := 0.0
	var recoil := 0.0
	var phase := float(model.get_meta("gait_phase", 0.0))
	var pose: Vector3 = model.get_meta("idle_pose", Vector3.ZERO)
	match style:
		"walk", "run":
			var running := style == "run"
			if delta > 0.0:
				phase = fposmod(phase + delta * (13.0 if running else 9.0), TAU)
			else:
				phase = time * (13.0 if running else 9.0)
			model.set_meta("gait_phase", phase)
			stride = sin(phase) * (0.58 if running else 0.38) * amount
			bob = abs(sin(phase)) * 0.059 * amount - 0.01
			lean = (-0.17 if running else -0.076) * amount
			head_turn = stride * -0.15
		"turn":
			tilt = sin(time * 9.0) * 0.065
			head_turn = tilt * 2.8
		"aim":
			aim = 1.42
			head_turn = 0.0
		"fire":
			recoil = amount
			aim = 1.42 + 0.22 * recoil
			lean = 0.06 * recoil
			head_turn = 0.0
		"shield":
			brace = amount
			aim = 1.42 - 0.30 * brace
			lean = -0.13 * brace
			drop = 0.055 * brace
			head_turn = 0.0
		"dash":
			lean = -0.48
			stride = 0.34
			aim = 0.42
			drop = 0.10
		"defeat":
			var fall := smoothstep(0.0, 1.0, amount)
			tilt = 1.45 * fall
			lean = -0.20 * fall
			drop = 0.25 * fall
			aim = 0.34 * fall
	# A small resting asymmetry; combat and locomotion retain the common rig.
	var idle_weight := 1.0 if style == "idle" else 0.0
	lean += pose.x * idle_weight
	tilt += pose.y * idle_weight
	head_turn += pose.z * idle_weight
	# Frame-rate-independent blending; delta=0 is an explicit pose sample for fixtures.
	var blend := 1.0 - exp(-18.0 * delta) if delta > 0.0 else 1.0
	body.position.y = lerpf(body.position.y, bob - drop, blend)
	body.rotation = body.rotation.lerp(Vector3(lean, stride * 0.15, tilt), blend)
	head.rotation = head.rotation.lerp(Vector3(-lean * 0.45, head_turn, -tilt * 0.22), blend)
	left_arm.rotation = left_arm.rotation.lerp(Vector3(-stride * 0.72 + aim * 0.42 + brace * 0.48 + pose.z * idle_weight, -0.13 * brace, -0.08 + 0.42 * brace - pose.y * idle_weight), blend)
	right_arm.rotation = right_arm.rotation.lerp(Vector3(stride * 0.56 + aim - 0.12 - pose.z * idle_weight, 0, 0.08), blend)
	# The survivor grip hangs on the rotating forearm. Keep the attached visual
	# kit level when raising it, without moving the separate eye-origin ray.
	var grip := right_arm.get_node_or_null("Grip") as Node3D
	if grip != null:
		var counter_pitch := -right_arm.rotation.x + 0.065 * recoil - 0.08 * brace if style in ["aim", "fire", "shield"] else 0.0
		grip.rotation.x = lerpf(grip.rotation.x, counter_pitch, blend)
	left_leg.rotation.x = lerpf(left_leg.rotation.x, stride, blend)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, -stride, blend)
	var left_shin := left_leg.get_node("Shin") as Node3D
	var right_shin := right_leg.get_node("Shin") as Node3D
	left_shin.rotation.x = lerpf(left_shin.rotation.x, maxf(-stride, 0.0) * 0.92, blend)
	right_shin.rotation.x = lerpf(right_shin.rotation.x, maxf(stride, 0.0) * 0.92, blend)


static func _robot_limbs(body: Node3D, ink: Material, graphite: Material, edge: Material, accent: Material) -> void:
	var arm_x := 0.36
	var arm_y := 1.19
	var shoulder_width := 0.23
	var hip := 0.75
	var thigh := 0.33
	for side: float in [-1.0, 1.0]:
		var suffix := "L" if side < 0.0 else "R"
		var arm := _joint(body, "Arm" + suffix, Vector3(side * arm_x, arm_y, 0))
		_plate(arm, Vector3(0, -0.055, 0), Vector3(shoulder_width, 0.23, 0.24), graphite, 0.053)
		_plate(arm, Vector3(side * shoulder_width * 0.48, -0.055, 0), Vector3(0.034, 0.11, 0.15), edge, 0.013)
		_plate(arm, Vector3(side * shoulder_width * 0.59, -0.047, 0), Vector3(0.009, 0.046, 0.094), accent, 0.004)
		_plate(arm, Vector3(0, -0.20, 0.018), Vector3(0.13, 0.18, 0.14), ink, 0.035)
		_plate(arm, Vector3(0, -0.342, 0), Vector3(0.17, 0.21, 0.19), graphite, 0.045)
		_plate(arm, Vector3(0, -0.47, -0.008), Vector3(0.13, 0.13, 0.15), ink, 0.025)
		_plate(arm, Vector3(0, -0.347, -0.102), Vector3(0.09, 0.041, 0.018), accent, 0.007)

		var leg := _joint(body, "Leg" + suffix, Vector3(side * 0.141, hip, 0))
		_plate(leg, Vector3(0, -thigh * 0.49, 0), Vector3(0.18, thigh, 0.22), graphite, 0.045)
		_plate(leg, Vector3(0, -thigh * 0.42, -0.118), Vector3(0.10, thigh * 0.62, 0.033), edge, 0.012)
		var shin := _joint(leg, "Shin", Vector3(0, -thigh, 0))
		var shin_length := hip - thigh
		_plate(shin, Vector3(0, -0.023, -0.093), Vector3(0.137, 0.13, 0.09), edge, 0.025)
		_plate(shin, Vector3(0, -shin_length * 0.52, 0.009), Vector3(0.15, shin_length * 0.69, 0.18), ink, 0.035)
		_plate(shin, Vector3(0, -shin_length * 0.46, -0.087), Vector3(0.038, 0.145, 0.019), accent, 0.007)
		_plate(shin, Vector3(0, -shin_length + 0.066, -0.047), Vector3(0.18, 0.132, 0.285), graphite, 0.034)
		_plate(shin, Vector3(0, -shin_length + 0.023, -0.155), Vector3(0.13, 0.028, 0.057), edge, 0.01)


static func _joint(parent: Node3D, joint_name: String, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.name = joint_name
	joint.position = at
	parent.add_child(joint)
	return joint


static func _material(color: String, glow: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	material.roughness = 0.66
	if glow > 0.0:
		material.emission_enabled = true
		material.emission = material.albedo_color
		material.emission_energy_multiplier = glow
	return material


static func _plate(parent: Node3D, at: Vector3, size: Vector3, material: Material, bevel: float) -> MeshInstance3D:
	var half := size * 0.5
	var cut := minf(bevel, minf(half.x * 0.9, half.z * 0.9))
	var outline := PackedVector2Array([
		Vector2(-half.x + cut, -half.z), Vector2(half.x - cut, -half.z),
		Vector2(half.x, -half.z + cut), Vector2(half.x, half.z - cut),
		Vector2(half.x - cut, half.z), Vector2(-half.x + cut, half.z),
		Vector2(-half.x, half.z - cut), Vector2(-half.x, -half.z + cut),
	])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for index: int in range(outline.size()):
		var a := outline[index]
		var b := outline[(index + 1) % outline.size()]
		var bottom_a := Vector3(a.x, -half.y, a.y)
		var bottom_b := Vector3(b.x, -half.y, b.y)
		var top_a := Vector3(a.x, half.y, a.y)
		var top_b := Vector3(b.x, half.y, b.y)
		_triangle(surface, bottom_a, bottom_b, top_b)
		_triangle(surface, bottom_a, top_b, top_a)
		_triangle(surface, Vector3(0, half.y, 0), top_a, top_b)
		_triangle(surface, Vector3(0, -half.y, 0), bottom_b, bottom_a)
	surface.generate_normals()
	return _mesh(parent, at, surface.commit(), material)


static func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)


static func _mesh(parent: Node3D, at: Vector3, mesh: Mesh, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.position = at
	instance.mesh = mesh
	instance.material_override = material
	parent.add_child(instance)
	return instance
