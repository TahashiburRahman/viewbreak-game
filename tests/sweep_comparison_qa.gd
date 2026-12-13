extends "res://tests/sweep_pace_qa.gd"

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
	var board: Node = game.ui.menu.get_node("SignalSweep")
	board.set_process(false)
	var results := {}
	for entry in [[1,0],[0,8],[2,4],[1,1],[0,7],[2,9],[0,7],[2,3],[2,4]]:
		var index: int = entry[0]
		var count: int = entry[1]
		var title: String = board.PACES[index].name
		var previous: int = results.get(index, -1)
		if index != board.pace:
			await press(title)
			check(board.comparison.text.contains(title), "switched pace preview")
			check(board.comparison.text.contains("Last round: %d" % previous if previous >= 0 else "No "), "only selected pace preview")
		choose(board.launch.text)
		board._process(0)
		check(board.remaining == 20 and board.running and board.prior == previous, "correct baseline")
		check(game.ui.pad_focus == board.ports[0], "pad on port")
		for i in count:
			board._select(board.ORDER[board.position_index])
		board._process(19.9)
		board.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		board._process(5)
		board.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		board._process(5)
		check(board.running and board.last_catches == results, "no early result")
		var before: String = board.comparison.text
		board._process(board.remaining)
		results[index] = count
		await frames()
		check(not board.running and board.last_catches == results and game.ui.pad_focus == board.launch, "only completed rounds")
		check(board.comparison.text == before and before.contains(title), "comparison held through timeout")
		if previous < 0:
			check(before.contains("First round"), "no phantom baseline")
		else:
			check(before.contains("Previous: %d" % previous), "same pace previous")
			check(before.ends_with("Tied" if previous == count else "%+d" % (count - previous)), "positive, negative or tied")
		check(game.ui.root.get_global_rect().encloses(board.comparison.get_global_rect()) and not board.comparison.get_global_rect().intersects(board.launch.get_global_rect()), "fits beside replay")
		if index == 2 and count == 9 and "--capture" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://comparison.png")
	choose("Replay sweep")
	board._select(0)
	tap(JOY_BUTTON_B)
	await frames()
	await press("Signal sweep")
	check(game.ui.menu.get_node("SignalSweep").last_catches.is_empty(), "fresh session")
	check(game.record.encode_to_text() == initial and game.score == 0, "unranked")
	check((FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else "") == history, "history unchanged")
	print("SWEEP COMPARISON: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
