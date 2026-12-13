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
	game.ui.show_page("controls")
	for i in 5:
		await process_frame
	var guide := false
	for child in game.ui.menu.find_children("*", "Control", true, false):
		if child is Button or child is Label:
			check(game.ui.root.get_global_rect().encloses(child.get_global_rect()), "guide bounds: " + child.text)
			if child is Label and child.text.contains("GAMEPAD"):
				guide = true
	check(guide, "guide present")
	game.start()
	await physics_frame
	game.spawn_timer = 200
	stick(JOY_AXIS_LEFT_X, 0.12)
	check(game.pad_id == -1, "drift does not take ownership")
	stick(JOY_AXIS_LEFT_X, 1.0)
	stick(JOY_AXIS_LEFT_X, -1.0, 2)
	check(game.pad_id == 1 and game.pad_move.x == 1.0, "one owner")
	var before: Vector3 = game.player.position
	step(6)
	check(game.player.position.x > before.x, "move overhead")
	check(game.ui.status_text.text.contains("Left stick"), "gamepad HUD")
	stick(JOY_AXIS_LEFT_X, 0.0)
	step(25)
	check(game.player.velocity.length() < 0.1, "release stops moving")
	stick(JOY_AXIS_LEFT_Y, -1.0)
	tap(JOY_BUTTON_A)
	check(game.dash_left > 0 and game.dash_direction.z < -0.98, "stick dash")
	stick(JOY_AXIS_LEFT_Y, 0.0)
	tap(JOY_BUTTON_LEFT_SHOULDER)
	check(game.scoped and game.pad_id == 1, "switch")
	check(game.ui.pause_button.text == ("Pause" if game.touch_mode else "LB: return"), "gamepad scope hint")
	var old_yaw: float = game.yaw
	game.look_response = 1
	game.invert_y = true
	game.pitch = 0.0
	game.look_sensitivity = 1.0
	stick(JOY_AXIS_RIGHT_Y, 1.0)
	step(12)
	check(is_equal_approx(game.pitch, 0.33) and is_equal_approx(game.yaw, old_yaw), "steady inverted stick")
	stick(JOY_AXIS_RIGHT_Y, 0.0)
	stick(JOY_AXIS_RIGHT_X, 1.0)
	step(12)
	check(is_equal_approx(game.yaw, old_yaw - 0.55), "look horizontal")
	tap(JOY_BUTTON_RIGHT_SHOULDER)
	tap(JOY_BUTTON_RIGHT_SHOULDER)
	check(game.run_shots == 1, "fire and cooldown")
	tap(JOY_BUTTON_A)
	check(game.shield_left > 0, "shield")
	tap(JOY_BUTTON_START)
	check(game.state == "pause" and not game.scoped and game.pad_id == -1 and game.pad_look == Vector2.ZERO, "pause clears")
	tap(JOY_BUTTON_START)
	check(game.state == "play" and not game.scoped, "resume")
	game.health = 50
	game.player.position = game.pickups[0].point
	tap(JOY_BUTTON_RIGHT_SHOULDER)
	check(game.health == 86, "station interaction")
	stick(JOY_AXIS_LEFT_X, 1.0)
	Input.joy_connection_changed.emit(2, false)
	check(game.state == "play", "other pad disconnected")
	Input.joy_connection_changed.emit(1, false)
	check(game.state == "pause" and game.pad_move == Vector2.ZERO, "owner disconnect neutralizes and pauses")
	tap(JOY_BUTTON_START)
	stick(JOY_AXIS_LEFT_X, -1.0)
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(game.state == "pause" and game.pad_id < 0, "focus loss clears")
	game.resume_game()
	stick(JOY_AXIS_LEFT_X, 1.0)
	game.start()
	check(game.pad_id < 0 and game.pad_move.is_zero_approx(), "restart neutral")
	stick(JOY_AXIS_LEFT_X, -1.0)
	if game.touch_mode:
		var touch := InputEventScreenTouch.new()
		touch.position = Vector2(450,300)
		touch.pressed = true
		root.push_input(touch, true)
		check(game.pad_id < 0 and game.touch_index == 0, "touch reclaim")
	else:
		var mouse := InputEventMouseMotion.new()
		mouse.screen_relative = Vector2(8,0)
		root.push_input(mouse, true)
		check(game.pad_id < 0 and not game.motion_lock, "mouse reclaim")
	print("PAD QA: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
