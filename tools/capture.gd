extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _save(label: String) -> void:
	await create_timer(0.40).timeout
	for frame in range(8):
		await RenderingServer.frame_post_draw
	var output := OS.get_environment("VIEWBREAK_CAPTURE_DIR")
	var result := root.get_texture().get_image().save_png(output.path_join(label + ".png"))
	print("CAPTURE ", label, " ", result)

func _capture() -> void:
	root.size = Vector2i(1600, 720)
	var scene := load("res://main.tscn") as PackedScene
	var game := scene.instantiate()
	root.add_child(game)
	if "--astra-views" in OS.get_cmdline_user_args():
		await _save("ui-title")
		game.ui.show_page("characters")
		await _save("ui-character-picker")
		game.ui.show_page("maps")
		await _save("ui-sector-picker")
		game.ui.show_page("settings")
		await _save("ui-combat-camera-settings")
		game.state = "loading"
		game.ui.show_page("loading")
		await _save("ui-sector-loading")
		for sector in range(4):
			game.map_index = sector
			game.set_combat_view(0)
			game.start()
			game.spawn_timer = 90.0
			await physics_frame
			await physics_frame
			game._spawn_bot()
			var opponent: Dictionary = game.bots[0]
			opponent.attack = 60.0
			var eye: Vector3 = game.player.position + Vector3.UP * 1.54
			for offset: Vector3 in [Vector3(-0.8, 0, -6.2), Vector3(0.8, 0, -6), Vector3(1.4, 0, -4.7), Vector3(-2.4, 0, -5.5), Vector3(0, 0, 6)]:
				var site: Vector3 = game.player.position + offset
				if game._ray(eye, site + Vector3.UP * 1.0, 1).is_empty():
					opponent.body.position = site
					break
			var name: String = game.active_map.id
			await _save(name + "-overhead")
			game.toggle_mobile_scope()
			await _save(name + "-first-person")
			game.set_combat_view(1)
			await _save(name + "-third-person")
		quit()
		return
	if "--views-only" in OS.get_cmdline_user_args():
		game.ui.show_page("settings")
		await _save("00-combat-camera-settings")
		game.map_index = 0
		game.set_combat_view(0)
		game.start()
		game.spawn_timer = 90.0
		game._spawn_bot()
		game.bots[0].body.position = Vector3(-0.6, 0, 1.1)
		game.bots[0].attack = 60.0
		await _save("01-overhead")
		game.toggle_mobile_scope()
		await _save("02-first-person")
		game.set_combat_view(1)
		await _save("03-third-person")
		quit()
		return
	if "--scope-only" in OS.get_cmdline_user_args():
		game.map_index = 0
		game.start()
		game.spawn_timer = 90.0
		game._spawn_bot()
		game.bots[0].body.position = Vector3(-0.6, 0, 1.1)
		game.bots[0].attack = 0.5
		await _save("04-overhead-digital")
		game.toggle_mobile_scope()
		await create_timer(0.12).timeout
		print("PAUSE audit caption=", game.ui.pause_button.text, " visible=", game.ui.pause_button.is_visible_in_tree(), " disabled=", game.ui.pause_button.disabled)
		await _save("08-scope-digital")
		quit()
		return
	await _save("01-title")
	game.ui.show_page("characters")
	await _save("02-courier")
	var picker: Control = game.ui.menu.get_child(0)
	for index in range(1, 10):
		picker._choose(index)
		await _save("cast-%02d" % (index + 1))
	game.ui.show_page("maps")
	await _save("03-arena-selection")
	game.state = "loading"
	game.ui.show_page("loading")
	await _save("00-sector-loading")
	for sector in range(4):
		game.map_index = sector
		game.start()
		game.spawn_timer = 90.0
		# Capture from reproducible fixtures in the real game, not artwork mockups.
		game.player.position = Vector3(0, 0, 8)
		game.overhead.position = game.player.position + Vector3.UP * 32
		if sector == 0:
			game._spawn_bot()
			game.bots[0].body.position = Vector3(-0.6, 0, 1.1)
			game.bots[0].attack = 0.5
		await _save("0%d-overhead-%s" % [4 + sector, game.active_map.id])
		if sector == 0:
			game.toggle_mobile_scope()
			await create_timer(0.12).timeout
			await _save("08-scope-digital")
	quit()
