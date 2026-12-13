extends "res://tests/disk_audio_qa.gd"

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	expect(not game.ui.lower_fx, "classic default")
	game.ui.root.offset_left = 100
	game.ui.root.offset_right = -100
	game.ui.root.offset_top = 12
	game.ui.root.offset_bottom = -12
	await frames()
	await press("Settings")
	await press("Lower FX")
	var rects: Array[Rect2] = []
	for b in game.ui.menu.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree():
			continue
		var rect: Rect2 = b.get_global_rect()
		expect(game.ui.root.get_global_rect().encloses(rect), "safe: " + b.text)
		if b.text == "Lower FX":
			expect(game.ui._pad_controls().has(b), "pad reachable")
		for other in rects:
			if rect.intersects(other):
				expect(false, "collision: " + b.text)
		rects.append(rect)
	await press("Done")
	await boot()
	expect(game.ui.lower_fx and not game.ui.reduce_flash, "independent persistence")
	game.start()
	await frames()
	var reference := RandomNumberGenerator.new()
	var at := Vector3(1,1,1)
	for low in [false,true]:
		game.ui.lower_fx = low
		game.rng.seed = 141413
		reference.seed = 141413
		var camera: Transform3D = game.overhead.transform
		var before := [game.health, game.score, game.hit_feedback, game.run_hits, game.sound.stream, game.player.position]
		for count in [4,5,7,8,15,23,23,23]:
			var start: int = game.sparks.size()
			var amount: int = mini(24 - start, ceili(count / 3.0)) if low else count
			var children: int = game.arena.get_child_count()
			game._burst(at, Color.WHITE, count)
			expect(game.sparks.size() == start + amount and game.arena.get_child_count() == children + amount, "only visible nodes")
			for i in count:
				var vel := Vector3(reference.randf_range(-3,3), reference.randf_range(0,3), reference.randf_range(-3,3))
				var life := reference.randf_range(0.16,0.46)
				if i < amount:
					var spark: Dictionary = game.sparks[start+i]
					expect(spark.velocity == vel and spark.life == life and spark.node.position == at and spark.node is MeshInstance3D, "classic prefix")
			expect(game.rng.state == reference.state, "simulation RNG identical")
		expect(game.sparks.size() == (24 if low else 108), "cap or full")
		game._update_sparks(0.5)
		expect(game.sparks.is_empty(), "fully expired")
		expect(before == [game.health, game.score, game.hit_feedback, game.run_hits, game.sound.stream, game.player.position] and game.overhead.transform == camera, "cosmetic only")
		await frames()
	game._spawn_bot()
	var bot: Dictionary = game.bots.back()
	bot.hp = 2
	game._hit_bot(bot.body)
	expect(bot.hp == 1 and game.run_hits == 1 and game.hit_feedback > 0 and game.score == 0, "real hit")
	game._hit_bot(bot.body)
	expect(game.run_hits == 2 and game.score == 100 and game.sparks.size() == 8, "score with reduced burst")
	game.shield_left = 1.0
	game._damage(12)
	expect(game.health == 100, "shield still blocks")
	game.main_menu()
	await frames()
	print("LOWER FX: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
