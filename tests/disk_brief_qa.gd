extends "res://tests/disk_audio_qa.gd"

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	expect(not game.sound.brief_ready and not game.sound.readiness, "unchanged defaults")
	await press("Settings")
	await press("Brief")
	expect(game.sound.brief_ready and not game.sound.readiness and not game.sound.playing, "length alone cannot enable playback")
	await press("Dash and Shield ready sounds")
	await press("Mute sound cues")
	for b in game.ui.menu.find_children("*", "Button", true, false):
		expect(game.ui.root.get_global_rect().encloses(b.get_global_rect()), "inside: " + b.text)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(profile + "/brief.png")
	await press("Done")
	await boot()
	var fx: AudioStreamPlayer = game.sound
	expect(fx.readiness and fx.brief_ready and fx.muted, "saved with master mute")
	expect(fx.bank.is_empty() == (DisplayServer.get_name() == "headless"), "runtime bank policy")
	for key in fx.PATTERNS:
		if not fx.bank.has(key):
			fx.bank[key] = fx.synthesize(key)
	for extended in [false,true]:
		fx.long_cues = extended
		fx.brief_ready = false
		var old: Dictionary = fx.bank.duplicate()
		fx.brief_ready = true
		for key in old:
			if key in [&"dash_ready", &"shield_ready"]:
				expect(fx.bank[key].data.size() * 2 == old[key].data.size(), "half duration")
				var data: PackedByteArray = fx.bank[key].data
				expect(data.decode_s16(0) == 0 and data.decode_s16(data.size() - 2) == 0, "zero endpoints")
			else:
				expect(old[key] == fx.bank[key], "unrelated stream untouched")
		for level in [0,2]:
			fx.level = level
			for scoped in [false,true]:
				fx.muted = true
				fx.ready_signal(scoped)
				expect(fx.stream == null and not fx.playing, "mute")
				fx.muted = false
				fx.ready_signal(scoped)
				expect(fx.stream == fx.bank[&"shield_ready" if scoped else &"dash_ready"] and fx.playing, "brief stream")
				expect(fx.volume_db == (-20 if level == 0 else -4), "master volume")
				fx.cancel_readiness()
		fx.brief_ready = false
		for key in old:
			expect(fx.bank[key].data == old[key].data, "exact restoration")
		fx.cue(&"pulse")
		fx.brief_ready = true
		expect(fx.stream == fx.bank[&"pulse"] and fx.playing, "priority cue uninterrupted")
		fx.muted = true
	await press("Settings")
	await press("Brief")
	await press("Done")
	await boot()
	expect(not game.sound.brief_ready and game.sound.readiness, "off saved independently")
	var until := Time.get_ticks_msec() + 200
	while Time.get_ticks_msec() < until:
		OS.delay_msec(5)
		await process_frame
	print("BRIEF QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
