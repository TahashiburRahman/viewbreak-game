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

func watch(board: Node) -> void:
	for i in board.sequence.size():
		check(board.phase == board.Phase.WATCH and board.cursor == i, "beat %d" % i)
		check(board.prompt.text.contains(board.TAGS[board.sequence[i]]), "text cue")
		board._process(0.91)
	check(board.phase == board.Phase.RECALL and board.cursor == 0, "recall")
	await frames()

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
	for length in range(3, 8):
		var sequence: Array = board.sequence.duplicate()
		check(sequence.size() == length, "length")
		for i in sequence.size():
			check(sequence[i] >= 0 and sequence[i] < 4 and (i == 0 or sequence[i] != sequence[i-1]), "valid anchor")
		await press("Show sequence")
		for pad: Button in board.pads:
			check(pad.disabled and game.ui.root.get_global_rect().encloses(pad.get_global_rect()), "locked safe pad")
		if length == 3 and "--capture-memory" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://memory.png")
		board._answer(sequence[0])
		check(board.phase == board.Phase.WATCH and board.cursor == 0, "locked during playback")
		await watch(board)
		if length == 3:
			await press(board.pads[(sequence[0] + 1) % 4].text)
			check(board.phase == board.Phase.MISSED and board.prompt.text.contains("Step 1"), "wrong answer")
			await press("Replay sequence")
			check(board.sequence == sequence, "sequence retained")
			await watch(board)
			await press(board.pads[sequence[0]].text)
			check(board.cursor == 1, "progress")
			await press("Replay sequence")
			check(board.cursor == 0 and board.sequence == sequence, "restart partial")
			await watch(board)
		for pad in sequence:
			await press(board.pads[pad].text)
		check(board.phase == board.Phase.CLEARED and board.cursor == length, "round clear")
		await press("Play again" if length == 7 else "Next round")
	check(board.phase == board.Phase.READY and board.sequence.size() == 3, "fresh loop")
	await press("Show sequence")
	game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await frames()
	check(game.ui.page == "controls", "device Back during playback")
	await press("Signal memory")
	await press("Back")
	check(game.ui.page == "controls", "exit")
	await press("Back")
	check(game.ui.page == "menu" and game.state == "menu", "title")
	check(game.record.encode_to_text() == prior and game.score == 0, "no leaderboard changes")
	check((FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else "") == history, "no history changes")
	print("MEMORY QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
