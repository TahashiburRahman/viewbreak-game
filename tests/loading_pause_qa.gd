extends SceneTree
## Drop focus on the real menu → loading → play boundary. Linux synthetic lifecycle.
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		printerr("FAIL ", label)
		failures += 1

func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	await process_frame
	for note in [Node.NOTIFICATION_APPLICATION_PAUSED, Node.NOTIFICATION_APPLICATION_FOCUS_OUT]:
		game.main_menu("maps")
		game.deploy()
		_expect(game.state == "loading", "loading transition actually began")
		game._notification(note)
		game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		for frame in 120:
			if game.state != "loading":
				break
			await process_frame
		_expect(game.state == "pause" and game.ui.page == "pause", "interrupted deploy opens on pause")
		for tick in 8:
			await physics_frame
		_expect(game.elapsed == 0.0 and game.health == 100, "no unattended live simulation")
		game.resume_game()
		await physics_frame
		await physics_frame
		_expect(game.state == "play" and game.elapsed > 0, "explicit resume advances clock")
		game._set_scope(true)
		game._set_scope(false)
		_expect(game.feedback.contains("amber relay"), "overhead hint after first release")
		game._notification(note)
		_expect(game.state == "pause", "ordinary play interruption still pauses")
		game.main_menu("maps")
		game.deploy()
		for frame in 120:
			if game.state != "loading":
				break
			await process_frame
		_expect(game.state == "play" and game.ui.page == "play", "next deployment not sticky")
	print("LOADING PAUSE checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
