extends SceneTree

var passes := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func expect(value: bool, caption: String) -> void:
	print("PASS " if value else "FAIL ", caption)
	if value:
		passes += 1
	else:
		failures += 1

func _run() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	var game := scene.instantiate()
	root.add_child(game)
	game.simulate = true
	for sector in range(4):
		game.map_index = sector
		game.start()
		game.spawn_timer = 90.0
		await physics_frame
		await physics_frame
		expect(game.relay_stage == 0 and game.interceptor_hp == 0, "sector %d resets dispatch" % sector)
		for relay in range(3):
			var point: Vector3 = game.relay_position()
			var last: Vector3 = game.player.position
			var path: PackedVector3Array = game.district.walk_path(last, point)
			var shape := CylinderShape3D.new()
			shape.radius = 0.40
			shape.height = 1.40
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = shape
			query.transform.origin = point + Vector3.UP * 0.83
			query.collision_mask = 1
			var hits: Array[Dictionary] = game.get_world_3d().direct_space_state.intersect_shape(query, 1)
			expect(hits.is_empty() and not path.is_empty(), "sector %d relay %d on clear navigable floor" % [sector, relay])
			game._set_scope(true)
			game.player.position = point
			game._update_dispatch(0.03)
			expect(game.relay_stage == relay, "sector %d relay %d ignores scoped player" % [sector, relay])
			game._set_scope(false)
			game._update_dispatch(0.03)
			expect(game.relay_stage == relay + 1, "sector %d relay %d connects overhead" % [sector, relay])
		game._update_dispatch(2.2)
		expect(game.relay_stage == 3 and not game.relay_beacon.visible and game.interceptor_hp == game.INTERCEPTORS[sector].hp, "sector %d launches its interceptor" % sector)
		var boss: CharacterBody3D = game.bots[0].body
		var hp: int = game.interceptor_hp
		game._hit_bot(boss)
		expect(game.interceptor_hp == hp - 1 and game.state == "play", "sector %d interceptor takes damage" % sector)
		for i in range(hp - 1):
			game._hit_bot(boss)
		expect(game.state == "victory" and game.ui.page == "victory" and game.score == 1600, "sector %d completes mission and scores" % sector)
		game._damage(100)
		expect(game.state == "victory", "sector %d victory cannot be overwritten" % sector)
	print("DISPATCH QA: ", passes, " pass, ", failures, " fail")
	quit(0 if failures == 0 else 1)
