extends SceneTree
## Input through real buttons; accelerated guided timeout then fixed-step analog steering, no warps.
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
	if "--capture-noguide" in OS.get_cmdline_user_args():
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
	for file in [normal, reverse]:
		var seed := FileAccess.open(file, FileAccess.WRITE)
		seed.store_string('{"digital":29000,"quarantine":29000,"rift":29000,"orbit":29000}')
		seed.close()
	var original := FileAccess.get_sha256(normal)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	game.ui.relay_compass = true
	game.ui.bold_relay = true
	for route in 8:
		var sector := route % 4
		var rev := route >= 4
		game.main_menu()
		game.map_index = sector
		game.main_menu("maps")
		await frames()
		await press("Reverse" if rev else "Sprint • 30s")
		await wait_deploy()
		check(game.sprint and not game.no_guide and game.ui.relay_indicator.visible, "guided entry")
		game._physics_process(30.0)
		await frames()
		if route == 0:
			await capture("entry")
		var prior: Dictionary = game.last_sprint_attempts.duplicate(true)
		await press("No guide • practice")
		check(game.no_guide and game.reverse_sprint == rev and game.map_index == sector, "variant")
		game._toggle_waypoint()
		game._set_scope(true)
		game._set_scope(false)
		check(not game.ui.waypoint_tag.visible and not game.manual_mark.is_finite() and not "amber" in game.feedback, "no hints")
		game.pause_game()
		game._physics_process(31.0)
		await frames()
		check(game.elapsed == 0.0 and game.no_guide, "frozen")
		await press("Resume")
		game._physics_process(30.0)
		await frames()
		check(game.state == "defeat" and not game.can_retry_ghost(), "expiry")
		await press("Retry no guide")
		if route == 0:
			await capture("active")
		game.pad_id = 0
		var clean := true
		for tick in 1801:
			if game.state != "play":
				break
			var diff: Vector3 = game.relay_position() - game.player.position
			game.pad_move = Vector2(diff.x, diff.z).normalized()
			game._physics_process(1.0/60.0)
			if game.state == "play":
				clean = clean and not game.ui.relay_indicator.visible and game.relay_beacon.visible and game.ui.goal_text.text == "RELAYS %d / 3  •  NO GUIDE PRACTICE" % game.relay_stage
		game.pad_id = -1
		await frames()
		print("route ",route,": ",game.state," ",game.elapsed)
		check(clean and game.no_guide, "no guide, beacon active")
		check(game.state == "victory" and game.sprint_splits.size() == 3, "steered")
		check(game.last_sprint_attempts == prior and game.sprint_ghost.live.is_empty(), "session unchanged")
		check(game.sprint_records.best(game.active_map.id) == 29000 and game.reverse_records.best(game.active_map.id) == 29000, "both memory PBs untouched")
		check(FileAccess.get_sha256(normal) == original and FileAccess.get_sha256(reverse) == original and not FileAccess.file_exists(PATH), "disk unchanged")
		await press("Sector select")
		check(not game.no_guide and not game.sprint, "reset")
	var daily := game.ui.menu.find_child("DailySprint", true, false) as Button
	await press(daily.text)
	await wait_deploy()
	game._physics_process(30.0)
	game.practice_without_guide()
	check(not game.no_guide and game.state == "defeat", "daily blocked")
	game.main_menu()
	await frames()
	print("NO GUIDE: %d checks / %d failures" % [checks,failed])
	quit(1 if failed else 0)
