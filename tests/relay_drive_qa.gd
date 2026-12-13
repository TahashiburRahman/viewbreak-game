extends SceneTree
var game: Node
var fails := 0
var p := Vector2(460,415)
func _initialize() -> void:
	call_deferred("_run")
func touch(is_down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 5
	e.position = p
	e.pressed = is_down
	root.push_input(e, true)
func aim(path_delta: Vector3) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 5
	e.position = p + Vector2(path_delta.x, path_delta.z).normalized() * 126
	root.push_input(e, true)
func _run() -> void:
	root.size = Vector2i(1600,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	for map in range(4):
		game.map_index = map
		game.start()
		game.spawn_timer = 99
		await physics_frame
		for i in range(3):
			var target: Vector3 = game.relay_position()
			var path: PackedVector3Array = game.district.walk_path(game.player.position, target)
			path.append(target)
			touch(true)
			var frame_count := 0
			for point in path:
				for tick in range(420):
					var delta: Vector3 = point - game.player.position
					if game.relay_stage > i or Vector2(delta.x, delta.z).length() < 0.47:
						break
					if frame_count >= 1800:
						break
					aim(delta)
					frame_count += 1
					await physics_frame
				if game.relay_stage > i or frame_count >= 1800:
					break
			touch(false)
			var passed: bool = game.relay_stage > i
			if not passed:
				fails += 1
			print("%s %s relay %d by game touch movement (%s physics frames, %s → %s)" % ["PASS" if passed else "FAIL", game.active_map.id, i+1, frame_count, game.player.position, target])
			if not passed:
				break
			await physics_frame
	quit(1 if fails > 0 else 0)
