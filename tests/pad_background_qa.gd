extends "res://tests/pad_qa.gd"
## Simulate an OS that continues delivering controller events to background apps.
func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.sound.muted = true
	for sprint in [false, true]:
		for button in [JOY_BUTTON_START, JOY_BUTTON_B, JOY_BUTTON_A]:
			for mode in 4:
				game.sprint = sprint
				game.start()
				await physics_frame
				stick(JOY_AXIS_LEFT_X, 0.7)
				step(3)
				var before := [game.elapsed, game.player.position, game.score, game.health]
				if mode != 1:
					game.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
				if mode != 0:
					game.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
				if mode == 2:
					game.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
				if mode == 3:
					game.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
				check(game.state == "pause" and game.pad_id == -1, "auto pause")
				if button == JOY_BUTTON_A:
					tap(JOY_BUTTON_DPAD_DOWN)
				tap(button)
				step(12)
				check(game.state == "pause" and game.ui.page == "pause", "no background resume")
				check(before == [game.elapsed, game.player.position, game.score, game.health], "unattended run frozen")
				if mode in [0, 3]:
					game.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
				else:
					game.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
				if game.state == "play":
					game.pause_game()
				tap(JOY_BUTTON_START)
				step(1)
				check(game.state == "play" and game.elapsed > before[0] and game.pad_id == 1, "fresh foreground resume")
	print("BACKGROUND PAD: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
