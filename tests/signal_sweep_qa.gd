extends SceneTree
## Input through real buttons; advance the local round clock with scripted deltas.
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

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	var initial: String = game.record.encode_to_text()
	var history: String = FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else ""
	await press("Field controls")
	await press("Signal sweep")
	check(game.ui.page == "sweep", "practice entry")
	var board: Node = game.ui.menu.get_node("SignalSweep")
	board.set_process(false)
	for button in board.ports:
		check(button.disabled and game.ui.root.get_global_rect().encloses(button.get_global_rect()), "safe initial pad")
	await press("Start sweep")
	check(board.running and not board.launch.visible, "started")
	board._process(0.0)
	board._process(1.65)
	check(board.escaped == 1 and board.ports[1].text.contains("LIVE"), "automatic rotation")
	await press("01")
	check(board.misses == 1 and board.streak == 0 and board.coach.text.contains("02"), "miss coach")
	if "--capture-sweep" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://sweep.png")
	for i in 12:
		var active: int = board.ORDER[board.position_index]
		var caption: String = board.ports[active].text
		check(caption.contains("LIVE"), "single active caption")
		await press(caption)
		check(board.caught == i + 1 and board.streak == i + 1, "success")
		check(not board.ports[active].text.contains("LIVE"), "next port")
		board._process(0.33)
	check(board.best == 12 and board.coach.text.contains("Goal reached"), "goal")
	check(board.stats.text.contains("92%"), "accuracy from selections")
	var time_before: float = board.remaining
	board.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	board.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	board.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	board._process(30.0)
	board._select(board.ORDER[board.position_index])
	check(board.remaining == time_before and board.caught == 12, "suspension")
	board.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	board._process(30.0)
	check(board.remaining == time_before, "skip stale delta")
	board._process(time_before)
	await frames()
	check(not board.running and board.remaining == 0.0 and board.launch.visible, "round ended")
	board._select(board.ORDER[board.position_index])
	check(board.caught == 12, "no post-round points")
	await press("Replay sweep")
	check(board.running and board.caught == 0 and board.best == 0 and board.remaining == 20.0, "fresh replay")
	board._process(20.1)
	check(board.coach.text.contains("Try again"), "goal missed")
	await press("Back")
	check(game.ui.page == "controls", "back")
	await press("Signal sweep")
	await press("Start sweep")
	game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await frames()
	check(game.ui.page == "controls", "device back")
	await press("Back")
	check(game.ui.page == "menu" and game.state == "menu", "return")
	check(game.record.encode_to_text() == initial and game.score == 0, "game scores unchanged")
	check((FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else "") == history, "history unchanged")
	print("SWEEP QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
