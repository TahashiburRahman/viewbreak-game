extends "res://tests/disk_history_qa.gd"
## In-memory fixtures only; no saves.

func pad(key: int) -> void:
	for down in [true,false]:
		var e := InputEventJoypadButton.new()
		e.button_index = key
		e.pressed = down
		root.push_input(e,true)

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.simulate = true
	await frames()
	var original: Dictionary = game.sprint_records.times
	var reverse: Dictionary = game.reverse_records.times
	original.clear()
	reverse.clear()
	await press("Recent runs")
	await press("Sprint times")
	check(game.ui.page == "sprint_times" and text_on_page().count("Not yet set") == 8, "empty slots")
	await press("Back")
	check(game.ui.page == "history","back to history")
	await press("Back")
	for i in 4:
		original[game.MAPS[i].id] = [8000,8001,14000,14001][i]
		reverse[game.MAPS[i].id] = [29999,5000,13555,16000][i]
	var snapshot := JSON.stringify([original,reverse])
	await press("Recent runs")
	game.ui.root.offset_left = 90
	game.ui.root.offset_right = -90
	game.ui.root.offset_top = 40
	game.ui.root.offset_bottom = -40
	await frames()
	for i in game.ui._pad_controls().size():
		pad(JOY_BUTTON_DPAD_DOWN)
		if game.ui.pad_focus.text == "Sprint times":
			break
	pad(JOY_BUTTON_A)
	await frames()
	check(game.ui.page == "sprint_times" and game.ui._pad_controls().size()==1,"pad opens")
	var panel: Control = game.ui.menu.get_node("SprintTimes")
	check(game.ui.root.get_global_rect().encloses(panel.get_global_rect()),"safe table")
	for item in panel.find_children("*","Control",true,false):
		if item is Label or item is Button:
			check(panel.get_global_rect().encloses(item.get_global_rect()),"safe cell "+item.text)
	var labels := text_on_page()
	for key in ["8.000s   /   Gold","8.001s   /   Silver","14.000s   /   Silver","14.001s   /   Bronze","29.999s   /   Bronze","5.000s   /   Gold","13.555s   /   Silver","16.000s   /   Bronze"]:
		check(labels.contains(key),key)
	pad(JOY_BUTTON_B)
	check(game.ui.page == "history","pad back")
	await press("Sprint times")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.ui.page == "history" and snapshot == JSON.stringify([original,reverse]),"system back unchanged")
	print("SPRINT TABLE: %d checks, %d failures" % [checks,failed])
	quit(1 if failed else 0)
