extends "res://tests/rematch_qa.gd"
## Script boundaries using the live play clock. The original score and timer
## are never adjusted by the contract; a late win is still a dispatch victory.
func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	game.ui.story_on = true
	game.ui.root.offset_left = 96
	game.ui.root.offset_right = -96
	game.ui.root.offset_top = 42
	game.ui.root.offset_bottom = -42
	var original: String = game.record.encode_to_text()
	for mode in [game.MISSION, game.ENDLESS]:
		game.main_menu()
		game.set_run_format(mode)
		game.start()
		game.score = 99999999
		game._damage(100)
		await settle()
		check_report()
		var caption := "Win within 120s" if mode == game.MISSION else "Extract within 120s"
		await press(caption)
		check(game.challenge == game.TIMED_REMATCH and game.challenge_progress() == 0 and game.score == 0, "opt in")
		game._physics_process(1.0 / 60.0)
		var meter: Label = game.ui.rematch_text
		check(meter.visible and meter.text.contains("120.0s LEFT"), "start readout")
		var stamp: float = game.elapsed
		game.pause_game()
		game._physics_process(240.0)
		check(game.elapsed == stamp and game.challenge_progress() == 0, "paused clock")
		game.resume_game()
		game._damage(100)
		await settle()
		check(report_text().contains("GOAL MISSED") and game.challenge_progress() == 0, "fast defeat never wins")
		for offset in [-0.01, 0.0, 0.01]:
			await press(caption)
			game.elapsed = 120.0 + offset
			game.chain_left = 2.0
			game.chain = 1
			game.ui.refresh()
			await settle()
			check(meter.text.contains("TIME UP") == (offset > 0), "expiry boundary")
			check(game.ui.root.get_global_rect().encloses(meter.get_global_rect()) and not meter.get_global_rect().intersects(game.ui.chain_frame.get_global_rect()), "meter fits")
			check(game.state == "play" and game.challenge_progress() == 0 and not game.challenge_announced, "not terminal yet")
			game.chain = 0
			game.relay_stage = 3
			takedown(true)
			if mode == game.ENDLESS:
				check(game.waves_cleared == 1 and game.challenge_progress() == 0, "clear is not extraction")
				game.pause_game()
				game._physics_process(240.0)
				check(game.challenge_progress() == 0, "await explicit extraction")
				game.extract_run()
			await settle()
			check_report()
			check(game.state == "victory" and game.score == 1600 and game.run_kills == 1, "normal victory and points")
			check(game.challenge_progress() == int(offset <= 0), "inclusive terminal verdict")
			check(report_text().contains("GOAL MET" if offset <= 0 else "GOAL MISSED"), "debrief verdict")
			check(report_text().contains("Time: %.2fs" % (120.0 + offset)), "precise final time")
			if offset == 0 and "--capture-timer" in OS.get_cmdline_user_args():
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://timer%d.png" % mode)
		await press("Restart")
		game.ui.refresh()
		check(game.challenge == -1 and not meter.visible, "restart clears goal")
	game.main_menu()
	game.sprint = true
	game.start()
	game._end_sprint(false)
	game.take_challenge(game.TIMED_REMATCH)
	check(game.challenge == -1 and game.state == "defeat", "not available in practice")
	check(original == game.record.encode_to_text(), "no extra score writes")
	print("TIMED REMATCH: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
