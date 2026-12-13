extends SceneTree
## Synthetic Godot input. Repeat with -- --touch-ui to check desktop-only binding.
var game: Node
var checks := 0
var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		printerr("FAIL ", label)

func q(down: bool, echo := false, ctrl := false, physical := true) -> void:
	var event := InputEventKey.new()
	if physical:
		event.physical_keycode = KEY_Q
	else:
		event.keycode = KEY_Q
	event.pressed = down
	event.echo = echo
	event.ctrl_pressed = ctrl
	root.push_input(event, true)

func mouse(down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.pressed = down
	root.push_input(event, true)

func pad() -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = JOY_BUTTON_LEFT_SHOULDER
		event.device = 3
		event.pressed = down
		root.push_input(event, true)

func _run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	q(true)
	q(false)
	check(game.state == "menu" and not game.scope_key_down, "ignored in menu")
	for view in 2:
		game.start()
		await physics_frame
		game.set_combat_view(view)
		game.spawn_timer = 60.0
		q(true, false, true)
		q(false)
		check(not game.scoped, "shortcut ignored")
		if game.touch_mode:
			q(true)
			q(false)
			check(not game.scoped and game.run_switches == 0, "desktop only")
			game.toggle_mobile_scope()
			q(true)
			q(false)
			check(game.scoped and game.ui.pause_button.text == "Pause", "touch scope undisturbed")
			continue
		var player: Node = game.player
		var before: Vector3 = game.player.position
		q(true)
		check(game.scoped and game.ui.pause_button.text == "Q: return", "keyboard indicator")
		q(true)
		for i in 100:
			q(true, true)
		q(false)
		check(game.scoped and game.run_switches == 1, "no duplicate or echo toggle")
		mouse(false)
		check(game.scoped, "stale button release ignored")
		q(true, false, false, false)
		q(false, false, false, false)
		check(game.overhead.current and not game.scoped and game.motion_lock, "second press returns")
		mouse(true)
		q(true)
		q(false)
		check(game.scoped and game.scope_mouse_held and game.ui.pause_button.text == "Release RMB", "mouse hold wins")
		mouse(false)
		check(not game.scoped and not game.scope_mouse_held, "mouse release returns")
		q(true)
		q(false)
		game.yaw = 1.7
		game.pitch = -0.4
		var switches: int = game.run_switches
		mouse(true)
		check(game.scoped and game.run_switches == switches and game.yaw == 1.7 and game.pitch == -0.4, "RMB takes over without recenter")
		mouse(false)
		check(not game.scoped and game.run_switches == switches + 1, "takeover release")
		pad()
		mouse(false)
		check(game.scoped and game.ui.pause_button.text == "LB: return", "orphan release preserves pad")
		q(true)
		q(false)
		check(not game.scoped and game.pad_id == -1, "keyboard takes pad view")
		q(true)
		q(false)
		pad()
		check(not game.scoped and game.pad_id == 3, "pad takes keyboard view")
		q(true)
		game.pause_game()
		q(false)
		game.resume_game()
		q(true, true)
		check(not game.scoped and not game.scope_key_down, "release during pause and echo")
		mouse(true)
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(game.state == "pause" and not game.scope_mouse_held and not game.scoped, "mouse focus loss")
		game.resume_game()
		q(true)
		mouse(false)
		check(game.scoped, "delayed RMB after focus loss")
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(game.state == "pause" and not game.scope_key_down and not game.scoped, "key focus loss")
		game.resume_game()
		for i in 200:
			q(true)
			q(false)
			check(game.scoped == (i % 2 == 0), "alternating toggles")
		check(game.player == player and before == game.player.position and game.health == 100 and game.elapsed == 0 and game.run_shots == 0, "same world, no simulation ticks or accidental actions")
	print("SCOPE KEY QA: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
