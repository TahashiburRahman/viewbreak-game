extends "res://tests/memory_focus_qa.gd"
## Use deterministic clues and actual controller events. Only advance the local clock.
func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	choose("Field controls")
	for pace in ["Slow", "Normal", "Fast"]:
		for first in 4:
			choose("Signal memory")
			var board: Node = game.ui.menu.get_node("SignalMemory")
			board.set_process(false)
			board.sequence.assign([first, (first + 1) % 4, (first + 2) % 4])
			choose(pace)
			choose("Show sequence")
			for i in 3:
				board._process(1.5)
			check(board.phase == board.Phase.RECALL and board.cursor == 0, "no auto-answer")
			check(game.ui.pad_focus == board.pads[0], "fixed first anchor, no answer hint")
			tap(JOY_BUTTON_A)
			check(game.ui.page == "memory", "confirm answers instead of leaving")
			check(board.cursor == 1 if first == 0 else board.phase == board.Phase.MISSED, "answer recorded")
			if game.ui.page == "memory":
				tap(JOY_BUTTON_B)
			check(game.ui.page == "controls", "B returns")
			await process_frame
	choose("Signal memory")
	var memory: Node = game.ui.menu.get_node("SignalMemory")
	memory.set_process(false)
	var key := InputEventKey.new()
	key.keycode = KEY_R
	for down in [true, false]:
		key.pressed = down
		root.push_input(key, true)
	for i in 3:
		memory._process(1.5)
	check(memory.phase == memory.Phase.RECALL and game.ui.pad_focus == null, "keyboard gets no controller outline")
	print("MEMORY RECALL: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
