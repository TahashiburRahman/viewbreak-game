extends SceneTree
## Regression: guardian cue geometry must scale with cue types, not actor count.
## godot --headless --fixed-fps 60 --path . --script tests/cue_resources_qa.gd
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("CUE FAIL: ", label)

func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.map_index = 3
	game.start()
	await process_frame
	var start_bytes := OS.get_static_memory_usage()
	var start := Time.get_ticks_usec()
	for i in 256:
		game._spawn_bot(i == 255)
	var spawn_us := Time.get_ticks_usec() - start
	var delta_bytes := OS.get_static_memory_usage() - start_bytes
	var meshes := {}
	var paints := {}
	for bot in game.bots:
		for cue in [bot.marker, bot.overhead_rim.get_child(0), bot.overhead_rim.get_child(1)]:
			meshes[cue.mesh.get_instance_id()] = true
			paints[cue.material_override.get_instance_id()] = true
	_check(meshes.size() == 3 and paints.size() == 3, "one mesh and material per cue style")
	var first: Dictionary = game.bots.front()
	var last: Dictionary = game.bots.back()
	first.marker.show()
	first.marker.scale = Vector3.ONE * 1.4
	first.overhead_rim.hide()
	_check(not last.marker.visible and last.marker.scale == Vector3.ONE, "warning is per actor")
	_check(last.overhead_rim.visible and last.overhead_rim.scale.x > 1.4, "boss rim transforms are independent")
	_check(first.marker.material_override.albedo_color == Color("#ffc56b"), "amber warning retained")
	_check(first.overhead_rim.get_child(1).material_override.disable_fog, "rim remains readable")
	var old_actor: WeakRef = weakref(first.body)
	game.start()
	await process_frame
	await process_frame
	_check(old_actor.get_ref() == null, "cue cache does not own retired nodes")
	game._spawn_bot()
	_check(meshes.has(game.bots.front().marker.mesh.get_instance_id()), "retry reuses geometry")
	print("CUE RESOURCES: %d checks, %d failures, meshes=%d paints=%d spawn_us=%d static_delta_bytes=%d" % [checks, failures, meshes.size(), paints.size(), spawn_us, delta_bytes])
	quit(1 if failures else 0)
