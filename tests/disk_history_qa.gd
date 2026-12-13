extends SceneTree
## Run only on a clean temporary XDG_DATA_HOME under /tmp (Linux).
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
	for i in 5:
		await process_frame

func write_data(text: String) -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func text_on_page() -> String:
	var lines := PackedStringArray()
	for label in game.ui.menu.find_children("*", "Label", true, false):
		lines.append(label.text)
	return "\n".join(lines)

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
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	if OS.get_name() != "Linux" or not data.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(data + "/") or FileAccess.file_exists(PATH) or FileAccess.file_exists(PATH + ".tmp") or FileAccess.file_exists(game.RECORD_PATH):
		printerr("Use a fresh /tmp profile.")
		game.free()
		quit(2)
		return
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	await press("Recent runs")
	check(game.ui.page == "history" and text_on_page().contains("Finish a mission"), "empty archive")
	await press("Back")
	check(game.ui.page == "menu", "back")
	game.simulate = true
	game.start()
	game._damage(100)
	check(not FileAccess.file_exists(PATH), "simulation skipped")
	game.simulate = false
	for i in 12:
		game.main_menu()
		game.map_index = i % 4
		game.set_run_format(i % 2)
		game.set_run_difficulty(i % 3)
		game.start()
		game.score = i * 100
		if i % 3 == 0:
			game._damage(100)
		elif game.run_format == game.ENDLESS:
			game.waves_cleared = 1
			game.pause_game()
			game.extract_run()
		else:
			game._finish_run()
		game._finish_run()
		var runs: Array = game.RunHistory.read(game.MAPS)
		check(not game.history_error and runs.size() == mini(8, i + 1), "one row and cap")
		if runs.is_empty():
			quit(1)
			return
		check(runs[0].score == i * 100 and runs[0].won == (i % 3 != 0), "latest")
		check(runs[0].sector == game.MAPS[i % 4].id and runs[0].format == i % 2 and runs[0].difficulty == i % 3, "profile")
		check(runs[0].time > 0 and runs.back().score == maxi(0, i - 7) * 100, "timestamp and eviction")
		await process_frame
	check(not FileAccess.file_exists(game.RECORD_PATH), "independent of leaderboards")
	game.main_menu()
	await frames()
	await press("Recent runs")
	var labels := text_on_page()
	for word in ["Extracted", "Complete", "Defeat", "Endless", "Mission", "001100", "Signal Fault"]:
		check(labels.contains(word), "view " + word)
	var frame := game.ui.menu.find_child("RecentRuns", true, false) as Control
	check(frame != null and game.ui.root.get_global_rect().encloses(frame.get_global_rect()), "bounds")
	if "--capture-history" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://history.png")
	game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.ui.page == "menu", "device Back")
	var valid: Dictionary = game.RunHistory.read(game.MAPS)[0]
	for key in valid.keys():
		var bad := valid.duplicate()
		bad[key] = []
		write_data(JSON.stringify([bad, valid, null, {}]))
		check(game.RunHistory.read(game.MAPS).size() == 1, "reject malformed " + key)
	for value in ["{", "[]", "null", " ".repeat(16500)]:
		write_data(value)
		check(game.RunHistory.read(game.MAPS).is_empty(), "corrupt or oversize")
	game.start()
	game._damage(100)
	check(game.RunHistory.read(game.MAPS).size() == 1, "self-heal")
	print("HISTORY QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
