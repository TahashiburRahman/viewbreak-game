extends SceneTree
## Synthetic keyboard, pointer, pad, and touch handoffs. Repeat with -- --touch-ui.
var game: Node
var checks := 0
var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		printerr("FAIL ", label)

func key(code: Key, down: bool, echo := false, physical := true, ctrl := false) -> void:
	var event := InputEventKey.new()
	if physical:
		event.physical_keycode = code
	else:
		event.keycode = code
	event.ctrl_pressed = ctrl
	event.pressed = down
	event.echo = echo
	root.push_input(event, true)

func step(count: int) -> void:
	for i in count:
		game._physics_process(1.0 / 60.0)

func _run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	key(KEY_W, true)
	check(game.walk_keys.is_empty() and game.state == "menu", "no menu movement")
	key(KEY_W, false)
	for mode in [false, true]:
		game.main_menu("maps")
		game.deploy(mode)
		for i in 180:
			if game.state == "play":
				break
			await process_frame
		check(game.state == "play" and game.sprint == mode, "correct dispatch")
		game.spawn_timer = 120
		await physics_frame
		key(KEY_A, true, false, true, true)
		check(game.walk_keys.is_empty(), "shortcut ignored")
		key(KEY_A, false)
		var origin: Vector3 = game.player.position
		key(KEY_W, true)
		step(5)
		check(game.player.position.z < origin.z, "held W moves north")
		for i in 200:
			key(KEY_W, true, true)
		check(game.walk_keys.size() == 1 and not game.scoped and game.run_shots == 0, "repeat is idempotent")
		key(KEY_S, true)
		check(game._move_axis() == Vector2.ZERO, "opposites neutral")
		key(KEY_S, false)
		key(KEY_D, true, false, false)
		check(game._move_axis().is_equal_approx(Vector2(1,-1).normalized()), "diagonal normalized, code fallback")
		step(5)
		check(game.player.velocity.length() <= 7.0001 and game.player.velocity.x > 0, "speed bounded")
		game._ability()
		check(game.dash_direction.is_equal_approx(Vector3(1,0,-1).normalized()), "dash follows keys")
		key(KEY_W, false)
		check(game._move_axis() == Vector2.RIGHT, "remaining key wins")
		key(KEY_D, false, false, false)
		check(game.walk_keys.is_empty() and game.motion_lock, "parked cursor gated")
		step(40)
		check(game.player.velocity.length() < 0.1, "settles after dash")
		if not game.touch_mode:
			game.lock_origin = game.get_viewport().get_mouse_position() + Vector2(50, 30)
			step(1)
			check(not game.motion_lock, "fresh cursor travel returns pointer input")
		key(KEY_S, true)
		game._set_scope(true)
		key(KEY_W, true)
		check(game.walk_keys.is_empty() and game.scoped, "scope neutral")
		game._set_scope(false)
		key(KEY_S, true, true)
		check(game.walk_keys.is_empty(), "echo cannot reacquire")
		key(KEY_S, false)
		key(KEY_W, false)
		key(KEY_A, true)
		var pad := InputEventJoypadMotion.new()
		pad.device = 4
		pad.axis = JOY_AXIS_LEFT_X
		pad.axis_value = 0.02
		root.push_input(pad, true)
		check(game._move_axis() == Vector2.LEFT, "pad drift ignored")
		pad.axis_value = 1
		root.push_input(pad, true)
		check(game.walk_keys.is_empty() and game.pad_id == 4, "pad reclaims")
		key(KEY_A, false)
		key(KEY_D, true)
		check(game.pad_id < 0 and game._move_axis() == Vector2.RIGHT, "keyboard reclaims")
		if game.touch_mode:
			var tap := InputEventScreenTouch.new()
			tap.index = 4
			tap.position = Vector2(480,300)
			tap.pressed = true
			root.push_input(tap, true)
			check(game.walk_keys.is_empty() and game.touch_index == 4, "finger reclaims")
			key(KEY_D, false)
			key(KEY_W, true)
			check(game.touch_index < 0 and game._move_axis() == Vector2.UP, "keyboard clears finger")
			tap.pressed = false
			root.push_input(tap, true)
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(game.state == "pause" and game.walk_keys.is_empty(), "focus loss")
		game.resume_game()
		key(KEY_D, true, true)
		check(game.walk_keys.is_empty(), "resume ignores stale repeat")
		key(KEY_W, false)
		key(KEY_D, false)
		key(KEY_A, true)
		game.start()
		check(game.walk_keys.is_empty(), "restart clears")
		key(KEY_A, false)
		key(KEY_S, true)
		if mode:
			game.elapsed = 29.99
			step(2)
		else:
			game._damage(100)
		check(game.state == "defeat" and game.walk_keys.is_empty(), "outcome clears")
		key(KEY_S, false)
	print("WALK KEYS QA: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
