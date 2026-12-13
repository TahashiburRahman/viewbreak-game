extends SceneTree
## XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script tests/disk_audio_qa.gd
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
	var fx: AudioStreamPlayer = game.sound
	expect(not fx.muted and fx.volume_db <= -8, "modest unmuted default")
	if DisplayServer.get_name() == "headless":
		expect(fx.bank.is_empty(), "unattended sessions skip synthesis")
		fx.cue(&"relay")
		expect(fx.stream == null and not fx.playing, "unattended playback gated")
	else:
		expect(fx.bank.size() == 7, "prewarmed seven cues")
	var fingerprints := {}
	for key in fx.PATTERNS:
		var clip: AudioStreamWAV = fx.synthesize(key)
		var data := clip.data
		var peak := 0
		for offset in range(0, data.size(), 2):
			peak = maxi(peak, absi(data.decode_s16(offset)))
		expect(clip.mix_rate == 22050 and not clip.stereo and clip.format == AudioStreamWAV.FORMAT_16_BITS, "PCM format")
		expect(peak > 10000 and peak < 24000 and data.decode_s16(0) == 0 and data.decode_s16(data.size() - 2) == 0, "bounded signal and zero endpoints")
		expect(clip.get_length() > 0.15 and clip.get_length() < 0.5, "bounded duration")
		fingerprints[hash(data)] = true
		fx.bank[key] = clip
	expect(fingerprints.size() == 7, "seven distinct waveforms")
	game.start()
	game.player.position = game.relay_position()
	game._update_dispatch(0.016)
	expect(fx.stream == fx.bank[&"relay"], "link")
	game.shield_left = 1
	game._damage()
	expect(fx.stream == fx.bank[&"relay"], "blocked hit silent")
	game.shield_left = 0
	game._damage()
	expect(fx.stream == fx.bank[&"damage"], "actual damage")
	game.player.position = game.pickups[0].point
	game._interact(true)
	expect(fx.stream == fx.bank[&"heal"], "actual healing")
	game._finish_run()
	expect(fx.stream == fx.bank[&"clear"], "clear")
	game.main_menu()
	await frames()
	await press("Settings")
	await press("Mute sound cues")
	expect(fx.muted and not fx.playing and fx.stream == null, "mute stops current cue")
	fx.cue(&"clear")
	expect(fx.stream == null, "mute gates new cues")
	await press("Done")
	await boot()
	expect(game.sound.muted, "mute persists")
	await press("Settings")
	await press("Mute sound cues")
	await press("Done")
	await boot()
	expect(not game.sound.muted, "unmute persists")
	print("AUDIO QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
