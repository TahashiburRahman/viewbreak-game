extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _save(label: String) -> void:
	for frame in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var output := OS.get_environment("VIEWBREAK_CAPTURE_DIR")
	var result := root.get_texture().get_image().save_png(output.path_join(label + ".png"))
	print("CAPTURE ", label, " ", result)

func _capture() -> void:
	root.size = Vector2i(1600, 720)
	var scene := load("res://main.tscn") as PackedScene
	var game := scene.instantiate()
	root.add_child(game)
	await _save("01-title")
	game.ui.show_page("characters")
	await _save("02-courier")
	game.ui.show_page("maps")
	await _save("03-arena-selection")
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
