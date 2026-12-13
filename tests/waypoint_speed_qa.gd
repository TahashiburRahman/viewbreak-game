extends SceneTree

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.simulate = true
	game.touch_mode = true
	game.start()
	game.move_sensitivity = 2.5
	game.touch_axis = Vector2.RIGHT
	await physics_frame
	await physics_frame
	for i in 25:
		game._move_player(1.0/60)
		await physics_frame
	check(game.player.velocity.length() > 6.95 and game.player.velocity.length() <= 7.01, "Full touch drag respects desktop run cap; actual %.2f" % game.player.velocity.length())
	game.touch_axis = Vector2(0.20,0)
	for i in 22:
		game._move_player(1.0/60)
		await physics_frame
	check(absf(game.player.velocity.length() - 3.5) < 0.02, "Small drags retain sensitivity; actual %.2f" % game.player.velocity.length())
	for sector in 4:
		game.map_index = sector
		game.start()
		game._spawn_bot()
		var bot: Dictionary = game.bots[0]
		var far := 0.0
		for point in game.district.spawn_points:
			if point.distance_to(game.player.position) > far:
				far = point.distance_to(game.player.position)
				bot.body.position = point
		game.elapsed = 225
		game.player.position = Vector3(bot.body.position.x, 0, 18)
		await physics_frame
		await physics_frame
		# The farthest spawn's north-south corridor starts with a straight 3-cell path.
		bot.route = game.district.walk_path(bot.body.position,game.player.position)
		bot.route_time = 0.48
		var prev := Vector3.ZERO
		var flips := 0
		var origin: Vector3 = bot.body.position
		for i in 28:
			game._update_bots(1.0/60)
			var dir: Vector3 = bot.body.velocity
			if dir.dot(prev) < -5.0:
				flips += 1
			prev = dir
			await physics_frame
		var advance: float = bot.body.position.z - origin.z
		check(flips == 0 and advance > 1.8, "Sector %d monotone path; reversals %d, advance %.2f" % [sector, flips, advance])
	print("WAYPOINT SPEED: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
