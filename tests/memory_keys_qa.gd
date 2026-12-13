extends SceneTree
## Input through real buttons; advance pattern clock with scripted deltas.
const PATH := "user://recent-runs.json"
var checks := 0
var failed := 0
var game: Node

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func frames() -> void:
	for i in 3:
		await process_frame

func press(title: String) -> void:
	for button in game.ui.menu.find_children("*", "Button", true, false):
		if button.text != title or not button.is_visible_in_tree():
			continue
		var pos: Vector2 = button.get_global_rect().get_center()
		for down in [true, false]:
			var event: InputEvent
			if game.touch_mode:
				event = InputEventScreenTouch.new()
			else:
				event = InputEventMouseButton.new()
				event.button_index = MOUSE_BUTTON_LEFT
			event.position = pos
			event.pressed = down
			Input.parse_input_event(event)
			Input.flush_buffered_events()
			await process_frame
		await frames()
		return
	check(false, "visible " + title)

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

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	var prior: String = game.record.encode_to_text()
	var history: String = FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else ""
	await press("Field controls")
	await press("Signal memory")
	check(game.ui.page == "memory", "open from controls")
	var board: Node = game.ui.menu.get_node("SignalMemory")
	board.set_process(false)
	var hints: Label = board.find_child("KeyHints", true, false)
	check(hints.visible and hints.text.contains("1–4") and hints.text.contains("R") and game.ui.root.get_global_rect().encloses(hints.get_global_rect()), "keyboard legend")
	board.sequence.assign([0, 1, 2, 3])
	await press("Slow")
	key(KEY_1)
	check(board.phase == board.Phase.READY, "numbers ignored before playback")
	for modifier in ["shift_pressed", "meta_pressed", "alt_pressed", "ctrl_pressed"]:
		key(KEY_R, modifier)
		check(board.phase == board.Phase.READY, "modified replay ignored")
	board.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	key(KEY_R)
	check(board.phase == board.Phase.READY, "no replay while inactive")
	board.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	key(KEY_R)
	check(board.phase == board.Phase.WATCH and board.remaining == 1.4, "R starts at chosen pace")
	board._process(1.45)
	key(KEY_R)
	check(board.cursor == 1, "R does not restart during playback")
	edge(KEY_1, true)
	for i in 3:
		board._process(1.45)
	edge(KEY_1, true)
	edge(KEY_1, true, true)
	edge(KEY_1, false)
	check(board.phase == board.Phase.RECALL and board.cursor == 0, "no held carryover")
	for modifier in ["shift_pressed", "meta_pressed", "alt_pressed", "ctrl_pressed"]:
		key(KEY_1, modifier)
		check(board.cursor == 0, "modified numbers ignored")
	board.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	key(KEY_1)
	key(KEY_R)
	check(board.phase == board.Phase.RECALL and board.cursor == 0, "suspended shortcuts ignored")
	board.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	board.hide()
	key(KEY_R)
	check(board.phase == board.Phase.RECALL, "hidden shortcuts ignored")
	board.show()
	key(KEY_1)
	edge(KEY_1, true, true)
	check(board.cursor == 1 and board.phase == board.Phase.RECALL, "echo ignored")
	key(KEY_R)
	check(board.cursor == 0 and board.phase == board.Phase.WATCH, "partial replay")
	for i in 4:
		board._process(1.45)
	key(KEY_3)
	check(board.phase == board.Phase.MISSED, "wrong number")
	key(KEY_R)
	for i in 4:
		board._process(1.45)
	check(board.phase == board.Phase.RECALL, "replay after miss")
	await frames()
	if "--capture-keys" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://keys.png")
	for i in 4:
		key(KEY_1 + i)
		check(board.cursor == i + 1, "number row")
	key(KEY_R)
	check(board.phase == board.Phase.CLEARED, "no replay over clear")
	choose("Next round")
	board.sequence.assign([3, 2, 1, 0])
	key(KEY_R)
	for i in 4:
		board._process(1.45)
	for i in 4:
		key(KEY_KP_4 - i)
	check(board.phase == board.Phase.CLEARED, "keypad and pad handoff")
	await frames()
	await press("Back")
	key(KEY_R)
	check(game.ui.page == "controls", "shortcuts scoped to memory")
	check(game.record.encode_to_text() == prior and game.score == 0, "no scores")
	check((FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else "") == history, "no history")
	print("MEMORY KEYS: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)

func edge(code: int, down: bool, repeat := false, modifier := "") -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	event.echo = repeat
	if modifier != "":
		event.set(modifier, true)
	root.push_input(event, true)

func key(code: int, modifier := "") -> void:
	edge(code, true, false, modifier)
	edge(code, false)
