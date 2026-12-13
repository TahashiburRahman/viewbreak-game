extends "res://tests/pad_qa.gd"
## Linux headless, fixed 60 Hz. Add --heavy for the optional longer stress pass.
## Deliberately exceeds normal spawn caps. Timing excludes inter-frame waits,
## spawn/setup and rendering; this is not a native FPS or memory benchmark.
var samples: Array[int] = []
var sessions := {}
var changes := 0
var cameras := [0, 0, 0]

func settle() -> void:
	for i in 3:
		await physics_frame
		await process_frame

func snapshot() -> Array:
	return [get_node_count(), root.find_children("*","CollisionObject3D",true,false).size(),
		int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		int(PhysicsServer3D.get_process_info(PhysicsServer3D.INFO_ACTIVE_OBJECTS))]

func switch_view(method: int, enter: bool) -> void:
	if method == 0:
		tap(JOY_BUTTON_LEFT_SHOULDER)
	elif game.touch_mode:
		var e := InputEventScreenTouch.new()
		e.index = 3
		e.position = game.ui.mobile_scope.get_global_rect().get_center()
		for down in [true, false]:
			e.pressed = down
			root.push_input(e, true)
	elif method == 1:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_Q
		for down in [true, false]:
			key.pressed = down
			root.push_input(key, true)
	else:
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_RIGHT
		mouse.pressed = enter
		root.push_input(mouse, true)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var heavy := "--heavy" in args
	var runs := 16 if heavy else 8
	var population := 64 if heavy else 24
	var steps := 64 if heavy else 40
	root.size = Vector2i(1600 if "--wide" in args else 1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.simulate = true
	game.sound.muted = true
	game.set_physics_process(false)
	await settle()
	var initial := snapshot()
	var released: Array[WeakRef] = []
	for run in runs:
		var sector := run % 4
		game.map_index = sector
		game.set_run_difficulty(2)
		game.rng.seed = 503 + sector
		game.start()
		await settle()
		for old in released:
			check(old.get_ref() == null, "previous arena, district or actor retained")
		check(game.bots.is_empty() and game.elapsed == 0 and game.run_switches == 0, "fresh deployment")
		for i in population:
			game._spawn_bot()
		await settle()
		released = [weakref(game.arena), weakref(game.district), weakref(game.player), weakref(game.bots[0].body)]
		for i in steps:
			await physics_frame
			var enter := i % 2 == 0
			if enter:
				game.set_combat_view((i >> 1) % 2)
			var actor: Node = game.player
			var before := [actor.position, game.health, game.elapsed, game.score, game.relay_stage]
			var t := Time.get_ticks_usec()
			switch_view((i >> 1) % 3, enter)
			var switched := Time.get_ticks_usec()
			check(actor == game.player and before == [actor.position, game.health, game.elapsed, game.score, game.relay_stage], "view changed simulation state")
			check(game.scoped == enter and game.overhead.current == not enter and game.run_switches == i+1, "lost camera toggle")
			cameras[0 if not enter else 2 if game.shoulder.current else 1] += 1
			changes += 1
			var start := Time.get_ticks_usec()
			game._physics_process(1.0/60.0)
			samples.append(Time.get_ticks_usec() - start + switched - t)
			check(game.state == "play" and game.bots.size() == population and game.player.position.is_finite(), "invalid live state")
			if failures:
				quit(1)
				return
		check(is_equal_approx(game.elapsed, steps/60.0) and game.run_shots == 0 and game.touch_index < 0, "time or input leak")
		game.pause_game()
		game.main_menu()
		await settle()
		var menu := snapshot()
		if sessions.has(sector):
			var prior: Array = sessions[sector]
			check(menu[0] <= prior[0] and menu[1] == prior[1] and menu[2] <= prior[2], "node, collision or orphan growth")
		else:
			sessions[sector] = menu
		print("menu run=",run+1," sector=",sector," nodes/colliders/orphans/active=",menu)
	check(cameras.min() > 0 and changes == runs*steps, "all camera paths")
	game.free()
	await settle()
	var final := snapshot()
	for old in released:
		check(old.get_ref() == null, "teardown retention")
	check(final[1] == 0 and final[2] <= initial[2], "teardown collision or orphan retention")
	samples.sort()
	var mid := samples.size() >> 1
	var median := (samples[mid-1] + samples[mid]) * 0.5
	print("SOAK runs=",runs," forced_bots=",population," toggles=",changes," overhead/first/shoulder=",cameras,
		" input+step_us median/p95/max=",[median,samples[ceili(samples.size()*0.95)-1],samples.back()],
		" initial=",initial," teardown=",final," checks=",checks," failures=",failures)
	quit(1 if failures else 0)
