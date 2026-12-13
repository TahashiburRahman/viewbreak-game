extends SceneTree
## Enter through real controller presses, inject lifecycle notifications, step
## the watch clock explicitly. Headless; no native device claim.
var game: Node
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 4:
			printerr("MEMORY FOCUS FAIL: ", label)

func tap(key: int) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 1
	event.button_index = key
	for down in [true, false]:
		event.pressed = down
		root.push_input(event, true)

func choose(title: String) -> void:
	for step in 30:
		var item: Control = game.ui.pad_focus
		if item is Button and item.text == title:
			tap(JOY_BUTTON_A)
			return
		tap(JOY_BUTTON_DPAD_DOWN)
	check(false, "missing " + title)

func snapshot(m: Node) -> Array:
	return [m.phase, m.cursor, m.remaining, m.prompt.text, m.sequence.duplicate()]

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	choose("Field controls")
	for mode in 4:
		choose("Signal memory")
		var m: Node = game.ui.menu.find_child("SignalMemory", true, false)
		m.set_process(false)
		choose("Show sequence")
		m._process(0.95)
		m._process(0.30)
		check(m.phase == m.Phase.WATCH and m.cursor == 1, "second signal visible")
		var before := snapshot(m)
		if mode != 1:
			game.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		if mode != 0:
			game.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		for tick in 240:
			m._process(1.0 / 60.0)
		check(before == snapshot(m), "no unseen signals while inactive")
		if mode == 2:
			game.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		elif mode == 3:
			game.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		m._process(1.0)
		check(before == snapshot(m), "partial recovery still suspended")
		if mode in [0, 3]:
			game.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		else:
			game.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		m._process(4.0)
		check(before == snapshot(m), "discard stale first-frame delta")
		m._process(0.65)
		check(m.phase == m.Phase.WATCH and m.cursor == 2, "resume exact remaining interval")
		m._process(0.95)
		check(m.phase == m.Phase.RECALL and m.cursor == 0, "normal recall after last signal")
		tap(JOY_BUTTON_B)
		check(game.ui.page == "controls", "Back still works")
		await process_frame
	print("MEMORY FOCUS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
