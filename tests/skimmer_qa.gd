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

func _run() -> void:
	root.size = Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()
	for sector in 4:
		for mode in 3:
			game.main_menu()
			game.map_index = sector
			game.set_run_format(sector % 2)
			game.set_run_difficulty(mode)
			game.start()
			await frames()
			check(game.surge_arrivals == 0, "fresh count")
			for i in 4:
				# Accelerate only the spawn clock. Use the normal cap and spawn path.
				game.spawn_timer = 0.0
				game._physics_process(0.016)
				check(game.bots.size() == i + 1, "spawn")
				var bot: Dictionary = game.bots.back()
				var special := mode == 2 and i == 3
				check(bot.get("skimmer",false) == special, "cycle")
				check(bot.hp == (1 if special else game.active_map.hp), "HP")
				check(bot.body.has_node("Skimmer") == special, "visual")
			var normal: Dictionary = game.bots[0]
			var fourth: Dictionary = game.bots[3]
			# Open space above level geometry for a matched movement comparison.
			game.player.position = Vector3(0,10,0)
			normal.body.position = Vector3(-3,10,-11)
			fourth.body.position = Vector3(3,10,-11)
			await physics_frame
			await physics_frame
			game.motion_lock = true
			game._physics_process(0.016)
			var speed: float = game.active_map.speed + game.elapsed * 0.009
			check(is_equal_approx(normal.body.velocity.length(), speed), "normal speed")
			check(is_equal_approx(fourth.body.velocity.length(), speed + (0.55 if mode == 2 else 0.0)), "fourth speed")
			if mode != 2:
				continue
			game.elapsed = 300
			game._update_bots(0.016)
			check(is_equal_approx(fourth.body.velocity.length(),4.5) and is_equal_approx(normal.body.velocity.length(),4.1), "capped")
			game.player.position = Vector3(0,0,8)
			fourth.body.position = game.player.position + Vector3.FORWARD * (3.0 if sector < 2 else 1.17)
			fourth.in_range = false
			fourth.attack = 0.0
			game._update_bots(0.016)
			check(fourth.marker.visible and is_equal_approx(fourth.attack,0.834), "full warning")
			check(fourth.marker.scale.x >= 1.80 and fourth.body.get_node("Skimmer").visible, "dual rings")
			if sector == 0 and "--capture-skim" in OS.get_cmdline_user_args():
				game.overhead.position = game.player.position + Vector3.UP * 32.0
				game.ui.refresh()
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://skimmer.png")
			game._hit_bot(fourth.body)
			check(game.score == 100 and game.run_kills == 1, "unchanged reward")
			game._spawn_bot(true)
			check(not game.bots.back().get("skimmer",false) and game.surge_arrivals == 4, "boss excluded")
			for i in 4:
				game._spawn_bot()
				check(game.bots.back().get("skimmer",false) == (i == 3), "repeat")
		game.main_menu()
		game.sprint = true
		game.start()
		game.spawn_timer = 0.0
		game._physics_process(0.016)
		check(game.bots.is_empty() and game.surge_arrivals == 0, "sprint")
	game.main_menu()
	await frames()
	print("SKIMMER QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
