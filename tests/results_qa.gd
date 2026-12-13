extends SceneTree
## Exercise the real debrief, both input routes and the sector-select shortcut.
var game: Node
var checks := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func expect(ok: bool, hint: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		print("FAIL ", hint)

func frames(count: int = 3) -> void:
	for tick in count:
		await process_frame

func caption() -> String:
	var labels := PackedStringArray()
	for label in game.ui.menu.find_children("*", "Label", true, false):
		labels.append(label.text)
	return "\n".join(labels)

func press(title: String) -> void:
	for button in game.ui.menu.find_children("*", "Button", true, false):
		if button.text != title or not button.is_visible_in_tree():
			continue
		var pos: Vector2 = button.get_global_rect().get_center()
		for down in [true, false]:
			if game.touch_mode:
				var tap := InputEventScreenTouch.new()
				tap.position = pos
				tap.pressed = down
				Input.parse_input_event(tap)
			else:
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_LEFT
				click.position = pos
				click.pressed = down
				Input.parse_input_event(click)
			Input.flush_buffered_events()
			await process_frame
		await frames(5)
		return
	expect(false, "missing visible button " + title)

func _run() -> void:
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	game.ui.story_on = true
	game.character_index = 6
	game.map_index = 3
	game.start()
	game._damage(100)
	await frames()
	expect(game.state == "defeat" and caption().contains("No shots"), "silent dispatch has no invented accuracy")
	expect(caption().contains("STANDARD") and caption().contains("Signal lost"), "defeat names normal difficulty")
	await press("Restart")
	expect(game.state == "play" and game.ui.page == "play", "debrief restart")
	game._set_scope(true)
	game._fire()
	game._fire()
	expect(game.run_shots == 1 and game.run_switches == 1, "cooldown does not count extra shot")
	game.grace_left = 0.0
	game._damage(100)
	await frames()
	expect(caption().contains("HITS  0/1") and caption().contains("0%") and game.run_switches == 1, "forced defeat return excluded")
	await press("Sector select")
	expect(game.state == "menu" and game.ui.page == "maps", "open sector selection")
	expect(game.map_index == 3 and game.character_index == 6 and not game.scoped and game.touch_index == -1, "keep selection, release previous run")
	await press("Deploy")
	expect(game.state == "play" and game.run_shots == 0 and game.run_switches == 0 and game.bolts.is_empty(), "deploy resets stats and clears bolts")
	for mode in [0, 1, 2]:
		game.main_menu()
		game.set_run_difficulty(mode)
		game.start()
		game.elapsed = 75.3
		game.relay_stage = 3
		game._spawn_bot(true)
		var boss: Dictionary = game.bots[0]
		game._set_scope(true)
		# One miss, then simulate confirmed hits on the active interceptor.
		game._fire()
		var hits: int = boss.hp
		for i in hits:
			game.fire_timer = 0.0
			game._fire()
			game._hit_bot(boss.body)
		await frames()
		var summary := caption()
		expect(game.state == "victory" and game.run_kills == 1 and game.run_hits == hits and game.run_shots == hits + 1, "victory counts")
		expect(summary.contains("%d%%" % roundi(100.0 * hits / (hits + 1))) and summary.contains("01:15") and summary.contains("RELAYS  3/3"), "end-of-run breakdown")
		expect(summary.contains(game._difficulty_label().to_upper()) and summary.contains(game.story_beat().victory), "profile and story")
		var frame: Control = game.ui.menu.find_child("Debrief", true, false)
		expect(game.ui.root.get_global_rect().encloses(frame.get_global_rect()), "report within safe area")
		for button in frame.find_children("*", "Button", true, false):
			expect(frame.get_global_rect().encloses(button.get_global_rect()), "button in debrief: " + button.text)
		if mode == 0:
			await press("Sector select")
			expect(game.state == "menu" and game.ui.page == "maps", "victory sector-select shortcut")
		else:
			await press("Main menu")
			expect(game.state == "menu" and game.ui.page == "menu", "return home")
	print("RESULTS QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
