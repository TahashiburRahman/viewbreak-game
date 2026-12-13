extends "res://tests/scope_key_qa.gd"

func edge(key: Key, down := true, echo := false, shortcut := false, physical := true) -> void:
	var event := InputEventKey.new()
	if physical:
		event.physical_keycode = key
	else:
		event.keycode = key
	event.pressed = down
	event.echo = echo
	event.ctrl_pressed = shortcut
	root.push_input(event, true)

func tap_key(key: Key) -> void:
	edge(key)
	edge(key, false)

func _run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	tap_key(KEY_F)
	tap_key(KEY_SPACE)
	check(game.state == "menu" and game.action_keys.is_empty(), "menu")
	for view in 2:
		game.start()
		await physics_frame
		game.set_combat_view(view)
		game.transition = 0
		game.health = 40
		game.player.position = game.pickups[0].point
		for key in [KEY_F, KEY_SPACE]:
			edge(key, true, false, true)
			edge(key, false)
		check(game.health == 40 and game.dash_left == 0, "shortcuts ignored")
		if game.touch_mode:
			tap_key(KEY_F)
			tap_key(KEY_SPACE)
			check(game.health == 40 and game.dash_left == 0, "touch overhead unchanged")
			game.toggle_mobile_scope()
			tap_key(KEY_F)
			tap_key(KEY_SPACE)
			check(game.run_shots == 0 and game.shield_left == 0, "touch scoped unchanged")
			continue
		edge(KEY_F)
		check(game.health == 76 and game.run_shots == 0, "local pickup")
		edge(KEY_D)
		edge(KEY_SPACE)
		check(game.dash_left > 0 and game.dash_direction.x > 0.99, "WASD dash")
		edge(KEY_D, false)
		game.dash_left = 0
		edge(KEY_SPACE, false)
		edge(KEY_SPACE)
		check(game.dash_left == 0, "dash recovery")
		tap_key(KEY_Q)
		for key in [KEY_F, KEY_SPACE]:
			edge(key)
			edge(key, true, true)
			edge(key, false)
		check(game.scoped and game.run_shots == 0 and game.shield_left == 0, "no held crossover")
		edge(KEY_F, true, false, false, false)
		edge(KEY_SPACE)
		check(game.run_shots == 1 and game.shield_left > 0, "fresh scoped edges")
		game.shield_left = 0
		for key in [KEY_F, KEY_SPACE]:
			edge(key, false)
			edge(key)
		check(game.run_shots == 1 and game.shield_left == 0, "ability and fire cooldown")
		game.fire_timer = 0
		game.shield_timer = 0
		pad()
		pad()
		for key in [KEY_F, KEY_SPACE]:
			edge(key, true, true)
			edge(key)
		check(game.pad_id == 3 and game.run_shots == 1 and game.shield_left == 0, "pad retains ownership")
		edge(KEY_F, false)
		edge(KEY_F)
		check(game.pad_id == -1 and game.run_shots == 2, "fresh edge takes ownership")
		game.pause_game()
		for key in [KEY_F, KEY_SPACE]:
			edge(key, true, true)
			edge(key, false)
		check(game.state == "pause" and game.action_keys.is_empty(), "paused releases")
		game.resume_game()
		edge(KEY_SPACE)
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(game.action_keys.is_empty() and game.state == "pause", "focus loss")
		game.resume_game()
		game.transition = 0
		game.dash_timer = 0
		game.dash_left = 0
		edge(KEY_SPACE, true, true)
		check(game.dash_left == 0, "no focus echo")
		tap_key(KEY_SPACE)
		check(game.dash_left > 0, "fresh press after resume")
	print("ACTION KEYS: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
