extends SceneTree
## Reproduce four simultaneous arrivals, a covered corner and a seed replay.
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 5:
			printerr("SPAWN FAIL: ", label)

func _run() -> void:
	var g := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.simulate = true
	for sector in 4:
		g.map_index = sector
		for trial in 6:
			var first: Array = []
			for replay in 2:
				g.start()
				g.rng.seed = 7700 + sector * 100 + trial
				seed(1500 + sector * 100 + 2 * trial + replay)
				var arrivals: Array = []
				for i in 4:
					g._spawn_bot()
					var point: Vector3 = g.bots.back().body.position
					check(not arrivals.has(point), "occupied corner despite free alternative sector %d trial %d" % [sector, trial])
					check(point.distance_to(g.player.position) > 11, "arrival outside player buffer")
					arrivals.append(point)
				if replay == 0:
					first = arrivals
				else:
					check(arrivals == first, "same local seed must replay independently of global random calls")
				# Force all points full; an overload fixture must still terminate and spawn.
				g._spawn_bot()
				check(g.bots.size() == 5, "finite fallback when all corners occupied")
				await process_frame
		g.start()
		g.player.position = g.district.spawn_points[0]
		for i in 3:
			g._spawn_bot()
			var point: Vector3 = g.bots.back().body.position
			check(point.distance_to(g.player.position) > 11, "avoid corner occupied by player")
		g._spawn_bot(true)
		check(g.bots.back().boss and g.interceptor_hp > 0, "boss still arrives")
	print("SPAWN SPACING: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
