extends SceneTree
## Compare a committed pad dash with the same move interrupted by focus loss.
## Use fixed timestep. No physical gamepad or native Android lifecycle required.
var game: Node
var checks := 0
var failures := 0
const TICK := 1.0 / 60.0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 5:
			printerr("DASH PAUSE FAIL: ", label)

func launch() -> void:
	game.start()
	await physics_frame
	var motion := InputEventJoypadMotion.new()
	motion.device = 1
	motion.axis = JOY_AXIS_LEFT_X
	motion.axis_value = 1
	root.push_input(motion, true)
	var button := InputEventJoypadButton.new()
	button.device = 1
	button.button_index = JOY_BUTTON_A
	for down in [true, false]:
		button.pressed = down
		root.push_input(button, true)
	motion.axis_value = 0
	root.push_input(motion, true)
	for frame in 4:
		game._physics_process(TICK)
	check(game.dash_left > 0.1 and game.player.velocity.x > 10.0, "dash actually underway")

func _run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	for sector in 4:
		game.map_index = sector
		await launch()
		for frame in 12:
			game._physics_process(TICK)
		var end: Vector3 = game.player.position
		var cooldown: float = game.dash_timer
		for note in [Node.NOTIFICATION_APPLICATION_FOCUS_OUT, Node.NOTIFICATION_APPLICATION_PAUSED, Node.NOTIFICATION_WM_GO_BACK_REQUEST]:
			await launch()
			var before: Array = [game.player.position, game.elapsed, game.dash_left, game.dash_timer]
			game.notification(note)
			for frame in 30:
				game._physics_process(TICK)
			check(game.state == "pause" and game.pad_id < 0 and game.touch_index < 0, "pause clears held inputs")
			check(before == [game.player.position, game.elapsed, game.dash_left, game.dash_timer], "freeze committed action")
			game.resume_game()
			game._damage(10)
			check(game.health == 100, "remaining protection not erased")
			for frame in 12:
				game._physics_process(TICK)
			check(game.player.position.distance_to(end) < 0.001, "resumed trajectory matches uninterrupted dash")
			check(game.dash_left <= 0 and is_equal_approx(game.dash_timer, cooldown), "no extension or extra charge")
			game._damage(10)
			check(game.health == 90, "protection ends normally")
		await launch()
		game.pause_game()
		game.start()
		check(game.dash_left <= 0 and game.dash_timer == 0 and game.player.velocity.is_zero_approx(), "restart discards old action")
		game._set_scope(true)
		game.pause_game()
		game.resume_game()
		check(not game.scoped and game.overhead.current and game.pad_id < 0, "scope still releases on pause")
	print("DASH PAUSE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
