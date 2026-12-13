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
		if label.is_visible_in_tree(): lines.append(label.text)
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
	var entries := []
	for i in 8:
		entries.append({"time": 1735689600 - i * 60, "sector": game.MAPS[i % 4].id,
			"format": i % 2, "difficulty": i % 3, "won": i % 3 != 0, "score": 1001 + i})
	write_data(JSON.stringify(entries))
	var unchanged := FileAccess.get_file_as_bytes(PATH)
	await press("Recent runs")
	check(text_on_page().contains("2025-01-01 00:00") and text_on_page().contains("UTC"), "UTC date")
	var outcomes := ["All results", "Complete", "Extracted", "Defeat"]
	for outcome in 4:
		for area in 5:
			var labels := text_on_page()
			var expected := 0
			var previous := -1
			for i in 8:
				var category := 3 if i % 3 == 0 else 1 if i % 2 == 0 else 2
				var visible := (outcome == 0 or category == outcome) and (area == 0 or area == i % 4 + 1)
				var at := labels.find("%06d" % (1001 + i))
				check((at >= 0) == visible, "membership")
				if visible:
					check(at > previous, "source order")
					expected += 1
					previous = at
			check(labels.contains("%d of 8 shown" % expected), "counter")
			check(labels.contains("No runs match") == (expected == 0), "empty filter")
			for b in game.ui._pad_controls():
				check(game.ui.root.get_global_rect().encloses(b.get_global_rect()), "safe filter")
			await press("All sectors" if area == 0 else game.MAPS[area - 1].name)
		await press(outcomes[outcome])
	await press("All results")
	await press("All sectors")
	await press("Reset")
	check(text_on_page().contains("8 of 8 shown"), "reset restores all")
	game.ui.hide_pad_focus()
	_pad(JOY_BUTTON_DPAD_DOWN)
	_pad(JOY_BUTTON_A)
	check(game.ui.pad_focus.text == "Complete", "controller activates filter")
	_pad(JOY_BUTTON_DPAD_RIGHT)
	_pad(JOY_BUTTON_A)
	check(game.ui.pad_focus.text == game.MAPS[0].name, "sector focus retained")
	_pad(JOY_BUTTON_B)
	check(game.ui.page == "menu", "controller back")
	check(FileAccess.get_file_as_bytes(PATH) == unchanged and not FileAccess.file_exists(PATH + ".tmp"), "read-only")
	print("FILTER QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)

func _pad(key: int) -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.device = 2
		event.button_index = key
		event.pressed = down
		root.push_input(event, true)
