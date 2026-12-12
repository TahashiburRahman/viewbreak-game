extends "res://tests/disk_audio_qa.gd"

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	expect(game.sound.relay_chime, "unchanged defaults")
	var config := ConfigFile.new()
	config.set_value("touch", "action_size", 2)
	expect(config.save("user://settings.cfg") == OK, "legacy settings")
	await boot()
	expect(game.sound.relay_chime and game.ui.action_size == 2, "legacy default with large buttons")
	game.ui.root.offset_left = 100
	game.ui.root.offset_right = -100
	game.ui.root.offset_top = 12
	game.ui.root.offset_bottom = -12
	await frames()
	await press("Settings")
	await press("Relay chime")
	expect(not game.sound.relay_chime and not game.sound.muted, "independent switch")
	var rects: Array[Rect2] = []
	for b in game.ui.menu.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree():
			continue
		var rect: Rect2 = b.get_global_rect()
		expect(game.ui.root.get_global_rect().encloses(rect), "safe: " + b.text)
		if b.text == "Relay chime":
			expect(game.ui._pad_controls().has(b) and rect.size.y >= (48 if game.touch_mode else 38), "controller and touch access")
		for other in rects:
			if rect.intersects(other):
				expect(false, "collision: " + b.text)
		rects.append(rect)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(profile + "/chime.png")
	await press("Done")
	await boot()
	expect(not game.sound.relay_chime, "persisted off")
	var fx: AudioStreamPlayer = game.sound
	for key in fx.PATTERNS:
		fx.bank[key] = fx.synthesize(key)
	game.start()
	await frames()
	fx.cue(&"pulse")
	for i in 3:
		game.player.position = game.relay_position()
		game._update_dispatch(0.01)
		expect(game.relay_stage == i + 1 and fx.stream == fx.bank[&"pulse"], "silent link keeps Pulse")
	game._finish_run()
	expect(fx.stream == fx.bank[&"clear"], "completion unchanged")
	game.main_menu()
	await frames()
	await press("Settings")
	await press("Relay chime")
	await press("Done")
	await boot()
	fx = game.sound
	expect(fx.relay_chime, "persisted on")
	fx.bank[&"relay"] = fx.synthesize(&"relay")
	for extended in [false, true]:
		fx.long_cues = extended
		game.start()
		await frames()
		fx.muted = false
		game.player.position = game.relay_position()
		game._update_dispatch(0.01)
		var clip: AudioStreamWAV = fx.bank[&"relay"]
		expect(fx.stream == clip and fx.playing, "actual chime")
		expect(clip.mix_rate == 22050 and clip.data.size() == (14400 if extended else 7200), "original exact duration")
		fx.muted = true
		game.player.position = game.relay_position()
		game._update_dispatch(0.01)
		expect(game.relay_stage == 2 and fx.stream == null, "master mute")
	game.main_menu()
	var until := Time.get_ticks_msec() + 200
	while Time.get_ticks_msec() < until:
		OS.delay_msec(5)
		await process_frame
	print("RELAY CHIME: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
