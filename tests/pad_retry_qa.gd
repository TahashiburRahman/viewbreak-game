extends "res://tests/pad_qa.gd"
## Actual D-pad and A menu actions. Script terminal outcomes, then unplug
## before any button or stick input in the new run.
func choose(title: String) -> void:
	for i in 24:
		var button: Control = game.ui.pad_focus
		if button is Button and button.text == title:
			tap(JOY_BUTTON_A, 2)
			return
		tap(JOY_BUTTON_DPAD_DOWN, 2)
	check(false, "unreachable " + title)

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.simulate = true
	game.sound.muted = true
	for won in [false, true]:
		for title in ["Retry with ghost", "Retry sprint", "Restart", "Link 2 relays"]:
			game.main_menu()
			game.sprint = title.begins_with("Retry")
			game.start()
			await physics_frame
			stick(JOY_AXIS_LEFT_X, 1, 1)
			step(12)
			if game.sprint:
				if won:
					for i in 3:
						game.elapsed = 4.0 * (i + 1)
						game.player.position = game.relay_position()
						game._update_dispatch(0.016)
				else:
					game._physics_process(30)
			elif won:
				game._finish_run()
			else:
				game._damage(100)
			check(game.state == ("victory" if won else "defeat"), "results")
			choose(title)
			check(game.state == "play" and game.pad_move.is_zero_approx() and game.dash_left == 0, "fresh neutral run")
			check(game.pad_id == 2 and game.ui.status_text.text.contains("Left stick"), "confirming controller owns HUD")
			check(is_instance_valid(game.sprint_ghost.marker) == (title == "Retry with ghost"), "ghost choice")
			Input.joy_connection_changed.emit(1, false)
			check(game.state == "play", "previous owner irrelevant")
			Input.joy_connection_changed.emit(2, false)
			step(6)
			check(game.state == "pause" and game.elapsed == 0, "immediate unplug freezes new clock")
	print("PAD RETRY: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
