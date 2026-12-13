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
	var initial: String = game.record.encode_to_text()
	var history: String = FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else ""
	await press("Field controls")
	await press("Signal sweep")
	check(game.ui.page == "sweep", "practice entry")
	var board: Node = game.ui.menu.get_node("SignalSweep")
	board.set_process(false)
	check(board.pace == 1 and board.goal == 12, "classic default")
	for idx in [1, 0, 2]:
		var goal: int = [8, 12, 18][idx]
		var window: float = [2.30, 1.60, 1.05][idx]
		var floor_time: float = [1.40, 0.78, 0.48][idx]
		if idx == 2:
			choose("Quick")
		elif idx == 0:
			var result: String = board.stats.text
			await press("Steady")
			check(board.stats.text == result, "previous denominator preserved")
		check(board.pace == idx and board.pace_choices[idx].button_pressed, "pace selection")
		for choice in board.pace_choices:
			check(game.ui.root.get_global_rect().encloses(choice.get_global_rect()) and game.ui._pad_controls().has(choice), "choice reachable")
		await press("Start sweep" if idx == 1 else "Replay sweep")
		board._process(0)
		check(board.goal == goal and board.remaining == 20 and is_equal_approx(board.beat, window), "goal and timing")
		board._choose_pace((idx + 1) % 3)
		check(board.pace == idx and board.pace_choices[0].disabled, "locked during sweep")
		board._process(window - 0.02)
		check(board.escaped == 0, "no premature escape")
		board._process(0.03)
		check(board.escaped == 1 and is_equal_approx(board.beat, window - 0.01), "normal escape preserves spill")
		board._select(board.ORDER[board.position_index])
		check(board.streak == 1 and board.beat < window, "accelerate on catch")
		board._select((board.ORDER[board.position_index] + 1) % 6)
		check(board.streak == 0 and board.misses == 1 and board.best == 1, "miss resets streak")
		board.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		var before: float = board.remaining
		board._process(5.0)
		board._select(board.ORDER[board.position_index])
		board.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		board._process(5.0)
		check(board.remaining == before and board.caught == 1, "suspend preserves state")
		for i in goal - 2:
			board._select(board.ORDER[board.position_index])
		check(not board.coach.text.contains("Goal reached"), "no early goal")
		board._select(board.ORDER[board.position_index])
		check(board.coach.text.contains("Goal reached") and board.caught == goal, "exact goal")
		for i in 20:
			board._select(board.ORDER[board.position_index])
		check(is_equal_approx(board.beat, floor_time), "acceleration floor")
		await frames()
		if idx == 2 and "--capture-sweep-pace" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://sweep-pace.png")
		board._process(board.remaining)
		await frames()
		check(not board.running and board.coach.text.contains("Goal reached") and board.launch.visible, "stop and retry")
	await press("Back")
	await press("Signal sweep")
	check(game.ui.menu.get_node("SignalSweep").pace == 1, "new session normal")
	check(game.record.encode_to_text() == initial and game.score == 0, "scores unchanged")
	check((FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else "") == history, "history unchanged")
	print("SWEEP PACE: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
