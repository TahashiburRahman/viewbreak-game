extends SceneTree

var game: Node
var checks := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func settle() -> void:
	for i in 5:
		await process_frame

func report_text() -> String:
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
			var event: InputEvent
			if game.touch_mode:
				event = InputEventScreenTouch.new()
			else:
				event = InputEventMouseButton.new()
				event.button_index = MOUSE_BUTTON_LEFT
			event.position = pos
			event.pressed = down
			Input.parse_input_event(event)
			Input.flush_buffered_events()
			await process_frame
		await settle()
		return
	check(false, "visible button " + title)

func check_report() -> void:
	var frame: Control = game.ui.menu.find_child("Debrief", true, false)
	check(frame != null, "has debrief")
	if frame == null:
		return
	check(game.ui.root.get_global_rect().encloses(frame.get_global_rect()), "safe debrief")
	for button in frame.find_children("*", "Button", true, false):
		check(frame.get_global_rect().encloses(button.get_global_rect()), "safe " + button.text)

func takedown(boss := false) -> void:
	game._spawn_bot(boss)
	var bot: Dictionary = game.bots.back()
	for hit in bot.hp:
		game._hit_bot(bot.body)

func _run() -> void:
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	game.ui.story_on = true
	game.character_index = 6
	game.map_index = 2
	var before: String = game.record.encode_to_text()
	for format in [game.MISSION, game.ENDLESS]:
		game.main_menu()
		game.set_run_format(format)
		game.set_run_difficulty(1)
		game.start()
		game.take_challenge(1)
		check(game.challenge == -1, "reject live")
		game._damage(100)
		await settle()
		check_report()
		await press("Link 2 relays")
		check(game.challenge == 0 and game.challenge_target == 2 and game.feedback.contains("Link 2 relays"), "link contract")
		check(game.run_difficulty == 1 and game.map_index == 2 and game.character_index == 6 and game.run_format == format, "rematch identity")
		for i in 2:
			game.player.position = game.relay_position()
			game._update_dispatch(0.016)
		check(game.challenge_progress() == 2 and game.score == 0, "real links without bonus")
		game.feedback_time = 0.0
		game._check_challenge()
		check(game.challenge_announced and game.feedback.contains("GOAL MET"), "live notice")
		game.pause_game()
		game.resume_game()
		check(game.challenge == 0, "pause keeps contract")
		game._damage(100)
		await settle()
		check(report_text().contains("GOAL MET") and report_text().contains("Achieved: 2"), "success despite loss")
		check_report()
		await press("3 takedowns")
		for i in 3:
			takedown()
		check(game.challenge_progress() == 3 and game.score == 375, "takedowns and standard score")
		game._damage(100)
		await settle()
		check(report_text().contains("GOAL MET") and report_text().contains("Achieved: 3"), "takedown goal")
		await press("Beat 375 points")
		check(game.challenge_target == 376 and game.score == 0, "frozen previous score")
		for i in 3:
			takedown()
		game._damage(100)
		await settle()
		check(report_text().contains("GOAL MISSED") and report_text().contains("Achieved: 375"), "ties miss")
		await press("Beat 375 points")
		game.relay_stage = 3
		takedown(true)
		if format == game.ENDLESS:
			game.pause_game()
			game.extract_run()
		await settle()
		check(report_text().contains("GOAL MET") and report_text().contains("Achieved: 1600"), "boss completion counted")
		check_report()
		await press("Restart")
		check(game.challenge == -1 and game.challenge_target == 0, "ordinary restart clears")
		game._damage(100)
		await settle()
		check(not report_text().contains("GOAL "), "no stale contract")
		await press("Link 2 relays")
		game.relay_stage = 3
		takedown(true)
		if format == game.ENDLESS:
			check(game.challenge_progress() == 3 and game.relay_stage == 0, "no progress loss after circuit reset")
			game.pause_game()
			game.extract_run()
		await settle()
		check(report_text().contains("GOAL MET"), "link verdict")
		await press("Sector select")
		check(game.ui.page == "maps", "leave debrief")
	check(game.record.encode_to_text() == before, "no extra score writes in simulation")
	print("REMATCH QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
