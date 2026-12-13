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
	var pattern: Array = board.sequence.duplicate()
	var state: int = board.rng.state
	check(board.pace == 1 and board.pace_choices[1].button_pressed, "normal default")
	for index in [1, 2, 0]:
		var seconds: float = [1.4, 0.9, 0.5][index]
		if index == 2:
			choose("Fast")
		else:
			await press("Normal" if index == 1 else "Slow")
		check(board.pace == index and board.pace_choices[index].button_pressed, "pace selected")
		check(board.pace_readout.text.contains("%.1f s" % seconds), "timing visible")
		for choice in board.pace_choices:
			check(game.ui.root.get_global_rect().encloses(choice.get_global_rect()), "choice fits")
			check(game.ui._pad_controls().has(choice), "choice in controller order")
		if index == 0 and "--capture-pace" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://pace.png")
		await press("Show sequence" if index == 1 else "Replay sequence")
		for choice in board.pace_choices:
			check(choice.disabled and not game.ui._pad_controls().has(choice), "pace locked during clues")
		board._set_pace((index + 1) % 3)
		check(board.pace == index, "direct pace change rejected mid-clue")
		for i in pattern.size():
			check(board.cursor == i and is_equal_approx(board.remaining, seconds), "full beat length")
			board._process(seconds - 0.02)
			check(board.cursor == i and board.phase == board.Phase.WATCH, "no early advance")
			if i == 1:
				board.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
				board.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
				board._process(5.0)
				board.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
				board._process(2.0)
				board.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
				board._process(1.0)
				check(board.cursor == i and is_equal_approx(board.remaining, 0.02), "freeze and skip return delta")
			board._process(0.03)
		check(board.phase == board.Phase.RECALL and board.sequence == pattern and board.rng.state == state, "same pattern restored")
		board._process(90.0)
		check(board.cursor == 0 and board.phase == board.Phase.RECALL, "answers untimed")
		await frames()
		if index != 0:
			await press(board.pads[(pattern[0] + 1) % 4].text)
			check(board.phase == board.Phase.MISSED, "miss permits easier replay")
	for i in pattern:
		await press(board.pads[i].text)
	await press("Next round")
	check(board.pace == 0 and board.sequence.size() == 4, "pace kept between rounds")
	await press("Back")
	await press("Signal memory")
	check(game.ui.menu.get_node("SignalMemory").pace == 1, "fresh practice restores default")
	check(game.record.encode_to_text() == prior and game.score == 0, "no leaderboard changes")
	check((FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else "") == history, "no history changes")
	print("MEMORY PACE: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
