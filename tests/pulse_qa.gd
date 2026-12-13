extends SceneTree
var checks := 0
var failed := 0
var game: Node

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func frames() -> void:
	for i in 3:
		await process_frame

# Stage each sector at the third circuit and drive its real update functions.
func _run() -> void:
	root.size = Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()
	for sector in 4:
		game.main_menu()
		game.set_run_format(game.ENDLESS)
		game.map_index = sector
		game.start()
		await frames()
		for wave in [1, 2, 3, 4, 5, 6, 9, 10]:
			game.wave_index = wave
			check(game.pulse_circuit() == (wave in [3,6,9]), "cycle %d" % wave)
		game.wave_index = 3
		game.waves_cleared = 2
		game.elapsed = 42.0
		game.score = 2300
		game.relay_stage = 2
		game.player.position = game.relay_position()
		game._update_dispatch(0.01)
		game.ui.refresh()
		check(game.ui.goal_text.text == "PULSE INBOUND", "announcement")
		game._update_dispatch(2.1)
		var boss: Dictionary = game.bots.back()
		check(boss.pulse and boss.short_beat and boss.attack == 1.35, "short opening")
		check(boss.hp == game.INTERCEPTORS[sector].hp + 4, "ordinary HP")
		game.player.position = Vector3(0,0,8)
		boss.body.position = game.player.position + Vector3.FORWARD * (3.0 if sector < 2 else 1.17)
		await physics_frame
		await physics_frame
		game._update_bots(0.38)
		game.ui.refresh()
		check(not boss.marker.visible and "SHORT" in game.ui.goal_text.text, "pre tell")
		game._update_bots(0.04)
		game.ui.refresh()
		check(boss.marker.visible and "MOVE NOW" in game.ui.goal_text.text, "visible tell")
		check(boss.marker.material_override.albedo_color == Color("#df9cff"), "violet")
		if sector == 0 and "--capture-pulse" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://pulse.png")
		var saved := [game.arena, game.player, game.elapsed, game.score, game.health, boss.attack, boss.short_beat]
		game.pause_game()
		game._physics_process(0.5)
		game.resume_game()
		check(saved == [game.arena, game.player, game.elapsed, game.score, game.health, boss.attack, boss.short_beat], "pause")
		game._update_bots(0.92)
		check(game.health == 100 and game.bolts.is_empty(), "no early release")
		game._update_bots(0.02)
		check(not boss.short_beat and boss.attack == 2.45 and not boss.marker.visible, "long recovery")
		check(game.bolts.size() == (1 if sector < 2 else 0), "single dispatch")
		for i in 30:
			game._update_bolts(0.02)
		check(game.health == 100 - game._enemy_attack_damage(), "one normal hit sector %d" % sector)
		game.volley_timer = 0
		game._update_bots(2.44)
		check(not boss.short_beat and boss.marker.visible, "long wait")
		game.volley_timer = 0.11
		game._update_bots(0.02)
		check(not boss.short_beat and boss.attack == 0.11, "shared volley gate")
		game.volley_timer = 0.0
		game._update_bots(0.12)
		check(boss.short_beat and boss.attack == 1.35, "repeat")
		boss.body.position += Vector3.RIGHT * 24
		game._update_bots(1.5)
		check(not boss.marker.visible, "clear tell outside reach")
		boss.body.position = game.player.position + Vector3.FORWARD * 1.17
		game._update_bots(0.01)
		check(boss.marker.visible and boss.attack >= 0.93, "fresh tell")
		for i in boss.hp:
			game._hit_bot(boss.body)
		check(game.wave_index == 4 and game.waves_cleared == 3 and game.elapsed == 42 and game.score > 2300, "ordinary progression")
		game._spawn_bot(true)
		check(not game.bots.back().get("pulse", false), "ordinary next boss")
		game.start()
		check(game.wave_index == 1 and not game.pulse_circuit(), "restart")
		game.main_menu()
		game.set_run_format(game.MISSION)
		game.wave_index = 3
		check(not game.pulse_circuit(), "mission")
		game.set_run_format(game.ENDLESS)
		game.sprint = true
		check(not game.pulse_circuit(), "sprint")
	game.main_menu()
	await frames()
	print("PULSE QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
