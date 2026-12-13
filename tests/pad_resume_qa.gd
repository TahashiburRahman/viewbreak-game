extends SceneTree
## Synthetic Godot events only. Repeat with -- --touch-ui --wide.
var game: Node
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func stick(axis: int, value: float, device := 1) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = axis
	event.axis_value = value
	root.push_input(event, true)

func tap(key: int, device := 1) -> void:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = key
	for down in [true, false]:
		event.pressed = down
		root.push_input(event, true)

func step(n: int) -> void:
	for i in n:
		game._physics_process(1.0 / 60.0)

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.sound.muted = true
	for sprint in [false, true]:
		for button in [JOY_BUTTON_START, JOY_BUTTON_A, JOY_BUTTON_B]:
			for device in [1, 2]:
				game.sprint = sprint
				game.start()
				await physics_frame
				stick(JOY_AXIS_LEFT_X, 1.0)
				tap(JOY_BUTTON_START)
				check(game.state == "pause" and game.ui.pad_focus.text == "Resume", "pause default")
				tap(button, device)
				check(game.state == "play" and game.sprint == sprint, "resume and retain mode")
				check(game.pad_move.is_zero_approx() and game.dash_left == 0, "no stale movement or dash")
				step(1)
				check(game.pad_id == device and game.ui.status_text.text.contains("Left stick"), "resuming pad owns HUD")
				Input.joy_connection_changed.emit(3 - device, false)
				check(game.state == "play", "inactive disconnect ignored")
				var clock: float = game.elapsed
				Input.joy_connection_changed.emit(device, false)
				step(10)
				check(game.state == "pause" and game.elapsed == clock, "owner unplug freezes clock")
				game.resume_game()
				check(game.pad_id < 0, "non-pad resume is neutral")
	print("PAD RESUME: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
