extends SceneTree
## XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script tests/disk_accessibility_qa.gd
## Repeat with -- --touch-ui and -- --touch-ui --wide. Uses a fresh Linux profile only.
var game: Node
var checks := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func expect(ok: bool, hint: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", hint)

func frames() -> void:
	for tick in 5:
		await process_frame

func press(title: String) -> void:
	for button in game.ui.menu.find_children("*", "Button", true, false):
		if button.text != title or not button.is_visible_in_tree():
			continue
		var position: Vector2 = button.get_global_rect().get_center()
		for down in [true, false]:
			if game.touch_mode:
				var tap := InputEventScreenTouch.new()
				tap.position = position
				tap.pressed = down
				Input.parse_input_event(tap)
			else:
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_LEFT
				click.position = position
				click.pressed = down
				Input.parse_input_event(click)
			Input.flush_buffered_events()
			await process_frame
		await frames()
		return
	expect(false, "missing button " + title)

func boot() -> void:
	if is_instance_valid(game):
		game.free()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		printerr("Use an empty, isolated XDG_DATA_HOME under /tmp.")
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	expect(game.ui.reticle_style == 0 and not game.ui.reduce_motion, "fresh defaults")
	await press("Settings")
	expect(game.ui.page == "settings", "settings reachable from menu")
	for control in game.ui.menu.find_children("*", "Button", true, false):
		expect(game.ui.root.get_global_rect().encloses(control.get_global_rect()), "safe: " + control.text)
	for index in [1, 0, 2]:
		await press(["Etched", "Bold", "Ring"][index])
		expect(game.ui.reticle_style == index, "change to preset %d" % index)
	await press("Reduce motion")
	expect(game.ui.reduce_motion and not game.ui.reduce_flash, "motion and flash are independent")
	if DisplayServer.get_name() != "headless" and "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(profile + "/settings.png")
	await press("Done")
	expect(game.ui.page == "menu", "Done returns to main menu")
	await boot()
	expect(game.ui.reduce_motion and game.ui.reticle_style == 2, "both settings survived restart")
	for page in ["characters", "maps"]:
		game.ui.show_page(page)
		await frames()
		var picker: Node = game.ui.menu.get_child(0)
		expect(picker.pending_preview == -1 and picker.clock == 0.0, "still, fully built " + page)
	game.start()
	game.elapsed = 1.0
	game._update_pickups(0.01)
	game._update_dispatch(0.01)
	expect(game.pickups[0].node.rotation.y == 0.0 and is_equal_approx(game.pickups[0].node.position.y, 0.71), "still pickup")
	expect(game.relay_beacon.scale.is_equal_approx(Vector3.ONE), "still relay")
	game._set_scope(true)
	game._fire()
	game._ability()
	game._pose_viewmodel()
	game.ui.refresh()
	expect(game.ui.reticle.visible and game.ui.reticle.preset == 2, "in-game Ring preset")
	expect(game.weapon.position.is_equal_approx(game.WEAPON_REST) and game.weapon.rotation.is_zero_approx(), "first-person gear stays still")
	expect(game.run_shots == 1 and game.shield_left > 0 and game.ui.reticle.shield_on, "gameplay and shield feedback preserved")
	game.pause_game()
	await frames()
	await press("Settings")
	await press("Bold")
	await press("Reduce motion")
	await press("Done")
	expect(game.ui.page == "pause" and game.state == "pause", "Done returns to pause")
	await press("Resume")
	game._set_scope(true)
	game._pose_viewmodel()
	game.ui.refresh()
	expect(game.ui.reticle.preset == 1 and not game.ui.reduce_motion, "pause applies preferences")
	expect(not game.weapon.position.is_equal_approx(game.WEAPON_REST), "motion restored")
	await boot()
	expect(game.ui.reticle_style == 1 and not game.ui.reduce_motion, "pause preferences saved")
	print("ACCESSIBILITY QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
