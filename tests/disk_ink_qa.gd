extends SceneTree
## XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script tests/disk_ink_qa.gd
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
	expect(game.ui.reticle_ink == 0, "classic default")
	await press("Settings")
	var swatches: Array[Control] = []
	for item in game.ui.menu.find_children("*", "Control", true, false):
		if item.has_method("pigment"):
			swatches.append(item)
	expect(swatches.size() == 2, "two live previews")
	for shape in 3:
		await press(["Etched", "Bold", "Ring"][shape])
		for palette in 3:
			var frame: Image
			if DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
				frame = root.get_texture().get_image()
				if "--capture" in OS.get_cmdline_user_args():
					frame.save_png(profile + "/ink-%d-%d.png" % [shape, palette])
			for mark in swatches:
				expect(mark.preset == shape and mark.ink == palette, "shape and palette coexist")
				var color: Color = mark.pigment(Color.WHITE)
				if palette == 0:
					expect(color == Color.WHITE, "classic passthrough")
					continue
				expect(color.get_luminance() > 0.4, "bright pigment")
				if frame:
					var pigment := 0
					var black := 0
					var at := Vector2i(mark.get_global_rect().get_center())
					for y in range(at.y - 32, at.y + 32):
						for x in range(at.x - 32, at.x + 32):
							var pixel := frame.get_pixel(x, y)
							if pixel.get_luminance() < 0.015:
								black += 1
							if absf(color.r - pixel.r) + absf(color.g - pixel.g) + absf(color.b - pixel.b) < 0.15:
								pigment += 1
					expect(pigment >= 8 and black >= 8, "actual pigment and dark outline: %d / %d / %s" % [shape, palette, mark.has_lock])
			await press("Ink: " + ["Classic", "Aqua", "Lime"][palette])
	for i in 48:
		_pad(JOY_BUTTON_DPAD_DOWN)
		if game.ui.pad_focus is Button and game.ui.pad_focus.text == "Ink: Classic":
			break
	_pad(JOY_BUTTON_A)
	expect(game.ui.reticle_ink == 1, "pad activates palette")
	await press("Done")
	await boot()
	expect(game.ui.reticle_style == 2 and game.ui.reticle_ink == 1, "save restored")
	game.start()
	game._set_scope(true)
	game.ui.refresh()
	expect(game.ui.reticle.visible and game.ui.reticle.ink == 1 and game.ui.reticle.preset == 2, "live HUD")
	var fixture := ConfigFile.new()
	fixture.set_value("display", "reticle", 1)
	fixture.set_value("display", "reticle_ink", "bad")
	expect(fixture.save("user://settings.cfg") == OK, "invalid fixture")
	await boot()
	expect(game.ui.reticle_style == 1 and game.ui.reticle_ink == 0, "malformed ink isolated")
	print("INK QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)

func _pad(key: int) -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.device = 2
		event.button_index = key
		event.pressed = down
		root.push_input(event, true)
