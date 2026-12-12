extends "res://tests/disk_audio_qa.gd"

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	expect(not game.sound.readiness, "opt in")
	await press("Settings")
	await press("Dash and Shield ready sounds")
	for b in game.ui.menu.find_children("*", "Button", true, false):
		expect(game.ui.root.get_global_rect().encloses(b.get_global_rect()), "inside: " + b.text)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(profile + "/ready.png")
	await press("Done")
	await boot()
	var fx: AudioStreamPlayer = game.sound
	expect(fx.readiness, "persisted")
	for key in fx.PATTERNS:
		fx.bank[key] = fx.synthesize(key)
	var original: AudioStreamWAV = fx.bank[&"dash_ready"]
	fx.long_cues = true
	fx.level = 0
	expect(fx.bank[&"dash_ready"].data.size() == 2 * original.data.size() and fx.volume_db == -20, "length and volume")
	game.start()
	await frames()
	game._physics_process(0.01)
	expect(fx.stream == null, "no initial cue")
	game.shield_timer = 0.01
	game._physics_process(0.02)
	expect(fx.stream == null, "hidden shield")
	game.dash_timer = 0.03
	game.pause_game()
	game._physics_process(1)
	game.resume_game()
	expect(fx.stream == null and game.dash_timer == 0.03, "pause and resume")
	game._physics_process(0.02)
	expect(fx.stream == null, "not early")
	game._physics_process(0.02)
	expect(fx.stream == fx.bank[&"dash_ready"] and fx.playing, "dash")
	game._set_scope(true)
	expect(fx.stream == null, "mode switch cancels")
	game.dash_timer = 0.01
	game._physics_process(0.02)
	expect(fx.stream == null, "hidden dash")
	game.shield_timer = 0.01
	game._physics_process(0.02)
	expect(fx.stream == fx.bank[&"shield_ready"] and fx.playing, "shield")
	game.pause_game()
	expect(fx.stream == null and not fx.playing, "pause interrupts")
	game.resume_game()
	game._physics_process(0.3)
	expect(fx.stream == null, "no pending alerts")
	fx.cue(&"pulse")
	game.dash_timer = 0.01
	game._physics_process(0.02)
	expect(fx.stream == fx.bank[&"pulse"] and fx.max_polyphony == 1, "warning priority")
	fx.stream = null
	game._physics_process(0.02)
	expect(fx.stream == null, "no replay")
	for status in [[true,true],[false,false]]:
		fx.muted = status[0]
		fx.readiness = status[1]
		game.dash_timer = 0.01
		game._physics_process(0.02)
		expect(fx.stream == null, "mute or disabled")
	game.main_menu()
	await frames()
	# Give the dummy driver time to retire stopped voices under fixed-fps QA.
	var until := Time.get_ticks_msec() + 200
	while Time.get_ticks_msec() < until:
		OS.delay_msec(5)
		await process_frame
	print("READY QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
