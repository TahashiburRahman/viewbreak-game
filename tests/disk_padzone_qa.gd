extends "res://tests/pad_qa.gd"
## Synthetic only; disposable Linux profile.

func boot() -> void:
	if is_instance_valid(game):
		game.free()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	for i in 3:
		await process_frame

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	check(game.pad_zone == 1 and is_equal_approx(game._stick(Vector2(0.61,0)).length(), 0.5), "v15 default")
	for index in [2,0,1]:
		game.ui._open_settings("menu")
		for i in 4:
			await process_frame
		var picker: OptionButton
		for b in game.ui.menu.find_children("*", "Button", true, false):
			check(game.ui.root.get_global_rect().encloses(b.get_global_rect()), "safe "+b.text)
			if b is OptionButton and b.text.contains("%"):
				picker = b
		check(picker != null and game.ui._pad_controls().has(picker), "pad accessible")
		picker.select(index)
		picker.item_selected.emit(index)
		game.ui._save_settings()
		await boot()
		check(game.pad_zone == index, "reload")
		game.start()
		var zone: float = [0.14,0.22,0.32][index]
		var tiny := zone * 0.8
		stick(JOY_AXIS_LEFT_X, tiny)
		stick(JOY_AXIS_RIGHT_Y, tiny)
		stick(JOY_AXIS_LEFT_Y, tiny, 2)
		check(game.pad_id == -1 and game.pad_move == Vector2.ZERO and game.pad_look == Vector2.ZERO, "no drift or mixed ownership")
		game._pad_connection(1,false)
		stick(JOY_AXIS_LEFT_Y, tiny)
		check(game.pad_id == -1, "disconnect discards pending pair")
		stick(JOY_AXIS_LEFT_X, tiny)
		check(game.pad_id == 1 and game._move_axis().length() > 0 and game.pad_look == Vector2.ZERO, "diagonal acquires")
		stick(JOY_AXIS_RIGHT_X, (zone + 1) / 2)
		check(is_equal_approx(game._stick(game.pad_look).length(),0.5), "radial half")
		stick(JOY_AXIS_RIGHT_Y, 1.0)
		check(is_equal_approx(game._stick(game.pad_look).length(),1.0), "diagonal clamped")
		game._pad_connection(2,false)
		check(game.pad_id == 1 and game.state == "play", "non-owner")
		game._pad_connection(1,false)
		check(game.state == "pause" and game.pad_id == -1 and game.pad_move == Vector2.ZERO and game.pad_look == Vector2.ZERO, "owner disconnect")
		game.resume_game()
		stick(JOY_AXIS_RIGHT_X, tiny)
		stick(JOY_AXIS_RIGHT_Y, -tiny)
		check(game.pad_id == 1 and game.pad_move == Vector2.ZERO and game._stick(game.pad_look).length() > 0, "right diagonal")
		game.main_menu()
	print("PAD ZONE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
