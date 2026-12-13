extends "res://tests/pulse_qa.gd"

func _run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()
	var fx: AudioStreamPlayer = game.sound
	if DisplayServer.get_name() == "headless":
		check(fx.bank.is_empty(), "simulation bank empty")
		for key in fx.PATTERNS:
			fx.bank[key] = fx.synthesize(key)
	var short_clip: AudioStreamWAV = fx.bank[&"pulse"]
	fx.long_cues = true
	fx.level = 0
	check(fx.bank[&"pulse"].data.size() == short_clip.data.size() * 2 and fx.volume_db == -20, "length and level")
	check(fx.max_polyphony == 1, "single voice")
	for sector in 4:
		game.main_menu()
		game.set_run_format(game.ENDLESS)
		game.map_index = sector
		game.start()
		await frames()
		game.wave_index = 3
		game._spawn_bot(true)
		var boss: Dictionary = game.bots.back()
		game.player.position = Vector3(0,0,8)
		var near: Vector3 = game.player.position + Vector3.FORWARD * 1.17
		boss.body.position = near
		await physics_frame
		await physics_frame
		fx.stream = null
		game._update_bots(0.38)
		check(not boss.marker.visible and fx.stream == null, "quiet before edge")
		game._update_bots(0.04)
		check(boss.marker.visible and fx.stream == fx.bank[&"pulse"] and fx.playing, "first edge")
		game.pause_game()
		game._physics_process(0.5)
		check(fx.stream == null and not fx.playing, "pause stops warning")
		game.resume_game()
		game._update_bots(0.1)
		check(boss.marker.visible and fx.stream == null, "no replay on resume")
		fx.cue(&"relay")
		game.volley_timer = 0.11
		game._update_bots(0.9)
		check(boss.marker.visible and fx.stream == fx.bank[&"relay"], "delayed release does not replay")
		game.volley_timer = 0
		game._update_bots(0.12)
		fx.stream = null
		game._update_bots(1.52)
		check(boss.marker.visible and fx.stream == fx.bank[&"pulse"], "long beat edge")
		boss.body.position += Vector3.RIGHT * 24
		game._update_bots(1.5)
		fx.muted = true
		boss.body.position = near
		game._update_bots(0.01)
		check(boss.marker.visible and fx.stream == null, "muted edge")
		fx.muted = false
		game._update_bots(0.01)
		check(fx.stream == null, "unmute does not replay")
		boss.body.position += Vector3.RIGHT * 24
		game._update_bots(1.5)
		boss.body.position = near
		game._update_bots(0.01)
		check(fx.stream == fx.bank[&"pulse"] and game.score == 0, "fresh edge without points")
		game.main_menu()
		game._physics_process(0.5)
		check(fx.stream == null and not fx.playing, "menu stops warning")
	await frames()
	# Let the dummy audio thread retire stopped voices even under fixed-fps QA.
	var until := Time.get_ticks_msec() + 200
	while Time.get_ticks_msec() < until:
		OS.delay_msec(5)
		await process_frame
	print("PULSE AUDIO QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
