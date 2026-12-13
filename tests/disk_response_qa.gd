extends SceneTree
## XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script tests/disk_response_qa.gd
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
	expect(game.look_response == 0 and not game.invert_y, "defaults unchanged")
	await press("Settings")
	for button in game.ui.menu.find_children("*", "Button", true, false):
		expect(game.ui.root.get_global_rect().encloses(button.get_global_rect()), "safe: " + button.text)
	for index in [1, 0, 2]:
		await press(["Direct", "Steady", "Sweep"][index])
		expect(game.look_response == index, "response selected")
	await press("Invert Y")
	expect(game.invert_y, "invert enabled")
	if DisplayServer.get_name() != "headless" and "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(profile + "/settings.png")
	await press("Done")
	await boot()
	expect(game.look_response == 2 and game.invert_y, "menu preferences survive reboot")
	game.start()
	game._set_scope(true)
	var unit := 0.004 if game.touch_mode else 0.0024
	for index in 3:
		game.look_response = index
		for invert in [true, false]:
			game.invert_y = invert
			for scale in [0.2, 1.0, 2.5]:
				game.look_sensitivity = scale
				for parts in [1, 2, 8, 32]:
					track(Vector2(96, 64), parts)
					var horizontal := 1.5 if index == 2 else 1.0
					var vertical := 0.6 if index == 1 else 1.0
					expect(is_equal_approx(game.yaw, -96.0 * unit * scale * horizontal), "yaw response / event batching")
					expect(is_equal_approx(game.pitch, (64.0 if invert else -64.0) * unit * scale * vertical), "pitch response / event batching")
				track(Vector2(0, 10000), 1)
				expect(is_equal_approx(game.pitch, 1.22 if invert else -1.22), "pitch bounded")
	game.pause_game()
	await frames()
	await press("Settings")
	await press("Steady")
	await press("Invert Y")
	await press("Done")
	expect(game.state == "pause" and game.look_response == 1 and game.invert_y, "pause controls apply")
	await boot()
	expect(game.look_response == 1 and game.invert_y, "pause preferences persisted")
	var broken := ConfigFile.new()
	broken.set_value("camera", "response", {})
	broken.set_value("camera", "invert_y", "false")
	expect(broken.save("user://settings.cfg") == OK, "mixed fixture written")
	await boot()
	expect(game.look_response == 0 and not game.invert_y, "bad profile ignored")
	print("RESPONSE QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)

func track(total: Vector2, parts: int) -> void:
	game.yaw = 0.0
	game.pitch = 0.0
	if game.touch_mode:
		var start := InputEventScreenTouch.new()
		start.position = Vector2(480, 300)
		start.pressed = true
		game._input(start)
		for i in parts:
			var drag := InputEventScreenDrag.new()
			drag.position = start.position + total * (float(i + 1) / parts)
			game._input(drag)
		start.canceled = true
		start.pressed = false
		game._input(start)
	else:
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = total / parts
		for i in parts:
			game._input(mouse)
