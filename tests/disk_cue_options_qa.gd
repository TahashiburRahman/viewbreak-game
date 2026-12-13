extends SceneTree
## XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script tests/disk_cue_options_qa.gd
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
		printerr("Use a fresh XDG_DATA_HOME under /tmp.")
		quit(2)
		return
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
	await boot()
	var config := ConfigFile.new()
	config.set_value("audio", "muted", true)
	expect(config.save("user://settings.cfg") == OK, "legacy save")
	await boot()
	var fx: AudioStreamPlayer = game.sound
	expect(fx.muted and fx.volume_db == -10 and not fx.long_cues, "legacy defaults")
	for key in fx.PATTERNS:
		fx.bank[key] = fx.synthesize(key)
	var original: AudioStreamWAV = fx.bank[&"relay"]
	await press("Settings")
	await press("Volume: Normal")
	expect(fx.volume_db == -4 and fx.muted and not fx.playing, "strong respects mute")
	await press("Volume: Strong")
	expect(fx.volume_db == -20 and not fx.playing, "quiet respects mute")
	await press("Cues: Short")
	expect(fx.long_cues and not fx.playing, "duration respects mute")
	expect(fx.bank[&"relay"].data.size() == 2 * original.data.size(), "PCM doubled")
	await press("Mute sound cues")
	expect(not fx.muted and fx.stream == fx.bank[&"relay"], "preview uses new clip")
	for b in game.ui.menu.find_children("*", "Button", true, false):
		expect(game.ui.root.get_global_rect().encloses(b.get_global_rect()), "safe: " + b.text)
	if DisplayServer.get_name() != "headless" and "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(profile + "/audio.png")
	await press("Done")
	await boot()
	expect(not game.sound.muted and game.sound.long_cues and game.sound.volume_db == -20, "saved options")
	await press("Settings")
	await press("Cues: Long")
	await press("Volume: Soft")
	expect(game.sound.volume_db == -10 and game.sound.synthesize(&"relay").data == original.data, "exact original restored")
	config.set_value("audio", "level", "bad")
	config.set_value("audio", "long_cues", "false")
	expect(config.save("user://settings.cfg") == OK, "invalid fixture")
	await boot()
	expect(game.sound.muted and game.sound.volume_db == -10 and not game.sound.long_cues, "bad options isolated")
	print("CUE OPTIONS: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
