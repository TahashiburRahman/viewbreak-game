extends SceneTree
## Input through real buttons; accelerated clock and scripted relay positions.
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

func wait_deploy() -> void:
	for i in 300:
		if game.state == "play":
			return
		await process_frame
	check(false, "deployment timeout")

func capture(label: String) -> void:
	if "--capture-reverse" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not data.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(data + "/"):
		quit(2)
		return
	var normal := "user://sprint-times-v1.json"
	var reverse := "user://reverse-sprint-times-v1.json"
	for file in [normal, reverse, normal + ".tmp", reverse + ".tmp", PATH]:
		if FileAccess.file_exists(file):
			printerr("Use a fresh /tmp profile")
			quit(2)
			return
	var seed := FileAccess.open(normal, FileAccess.WRITE)
	seed.store_string('{"digital":7000,"quarantine":7999,"rift":5300,"orbit":6010}')
	seed.close()
	var original := FileAccess.get_sha256(normal)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	for sector in 4:
		game.main_menu()
		game.map_index = sector
		game.character_index = 3
		game.set_run_format(sector % 2)
		game.main_menu("maps")
		await frames()
		var id: String = game.MAPS[sector].id
		check(game.reverse_records.best(id) == 0 and game.sprint_records.best(id) > 0, "unmigrated")
		var picker := game.ui.menu.get_child(0) as Control
		check(picker.dispatch_hint.size.x >= 420, "hint width")
		for button in picker.find_children("*", "Button", true, false):
			check(picker.get_global_rect().encloses(button.get_global_rect()), "picker safe")
		if sector == 1:
			await capture("picker")
		await press("Reverse")
		await wait_deploy()
		check(game.sprint and game.reverse_sprint and game.ui.location_text.text == "REVERSE SPRINT", "reverse selected")
		check(game.relay_position() == game.RELAY_ROUTES[sector][2] and game.relay_stage == 0, "starts at third")
		game.player.position = game.RELAY_ROUTES[sector][0]
		game._update_dispatch(0.016)
		check(game.relay_stage == 0, "near original start cannot link early")
		game.elapsed = 1.25
		game.pause_game()
		game._physics_process(35.0)
		check(game.elapsed == 1.25 and game.reverse_sprint, "pause freezes")
		game.resume_game()
		game.elapsed = 29.99
		game._physics_process(0.01)
		await frames()
		check(game.state == "defeat" and game.reverse_records.best(id) == 0, "timeout no PB")
		await press("Retry sprint")
		check(game.reverse_sprint and game.relay_stage == 0 and game.elapsed == 0.0, "retry")
		for i in 3:
			game.elapsed = (i + 1) * 3.0 + sector
			var point: Vector3 = game.RELAY_ROUTES[sector][2-i]
			check(game.relay_position() == point, "reversed order")
			game.player.position = point
			game._update_dispatch(0.016)
			check(game.relay_stage == i + 1, "link")
		await frames()
		check(game.state == "victory" and game.bots.is_empty(), "finish")
		check(game.reverse_records.best(id) == (9 + sector) * 1000, "dedicated best")
		check(FileAccess.get_sha256(normal) == original, "normal untouched")
		if sector == 1:
			await capture("reverse")
		await press("Sector select")
		check(not game.sprint and not game.reverse_sprint and game.run_format == sector % 2, "restored")
		check(game.ui.menu.get_child(0).overview.text.contains(game.reverse_records.display(game.reverse_records.best(id))), "PB visible")
		await press("Sprint • 30s")
		await wait_deploy()
		check(game.sprint and not game.reverse_sprint and game.relay_position() == game.RELAY_ROUTES[sector][0], "default unchanged")
	game.reverse_records.load_times(game.MAPS)
	check(game.reverse_records.times.size() == 4 and FileAccess.get_sha256(normal) == original, "reverse disk round trip")
	check(not FileAccess.file_exists(PATH) and not FileAccess.file_exists(game.RECORD_PATH), "no ranking or run writes")
	game.main_menu()
	await frames()
	print("REVERSE QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
