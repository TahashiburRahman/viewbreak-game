extends "res://tests/disk_audio_qa.gd"

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	var original := Engine.max_fps
	var expected := 30 if original == 0 and "--validate-render-cap" in OS.get_cmdline_user_args() else original
	var timing := [Engine.physics_ticks_per_second, Engine.time_scale, Engine.max_physics_steps_per_frame]
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	expect(not game.ui.battery_saver and Engine.max_fps == original, "default untouched")
	for limit in [0, 20, 30, 60, 144]:
		expect(game.ui._presentation_limit(limit, true) == (30 if limit == 0 else limit), "cap preserves stricter limit")
		expect(game.ui._presentation_limit(limit, false) == limit, "off restores original")
	game.ui.root.offset_left = 100
	game.ui.root.offset_right = -100
	game.ui.root.offset_top = 12
	game.ui.root.offset_bottom = -12
	await frames()
	await press("Settings")
	var found := false
	for button in game.ui.menu.find_children("*", "Button", true, false):
		if button.is_visible_in_tree():
			expect(game.ui.root.get_global_rect().encloses(button.get_global_rect()), "safe " + button.text)
			if button.text == "Battery saver: 30 FPS":
				found = true
				expect(game.ui._pad_controls().has(button), "pad reachable")
	expect(found == game.touch_mode, "touch only")
	if found:
		await press("Battery saver: 30 FPS")
		expect(game.ui.battery_saver and Engine.max_fps == expected, "applied or CLI protected")
	await press("Done")
	await boot()
	expect(game.ui.battery_saver == game.touch_mode and Engine.max_fps == expected, "boot and cap isolation")
	for enabled in [true, false]:
		game.ui.battery_saver = enabled
		game.ui._apply_presentation_limit()
		game.sprint = true
		game.start()
		game.elapsed = 29.5
		for i in 29:
			game._physics_process(1.0 / 60.0)
		expect(game.state == "play" and game.elapsed < 30 and game.score == 0, "not early")
		game._physics_process(1.0 / 60.0)
		expect(game.state == "defeat" and game.elapsed == 30.0 and game.score == 0, "exact Sprint cutoff")
		expect([Engine.physics_ticks_per_second, Engine.time_scale, Engine.max_physics_steps_per_frame] == timing, "physics unchanged")
		game.main_menu()
		await frames()
	await boot()
	if game.touch_mode:
		await press("Settings")
		await press("Battery saver: 30 FPS")
		await press("Done")
		await boot()
	expect(not game.ui.battery_saver and Engine.max_fps == original, "persisted off")
	print("DISPLAY CAP: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
