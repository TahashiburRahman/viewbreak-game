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
	if "--capture-sprint" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()
	var prior: String = game.record.encode_to_text()
	var history: String = FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else ""
	for sector in 4:
		game.main_menu()
		game.map_index = sector
		game.set_run_format(sector % 2)
		game.set_run_difficulty(sector % 3)
		game.main_menu("maps")
		await frames()
		var picker: Node = game.ui.menu.get_child(0)
		check(picker.dispatch_hint.size.x >= 420, "map hint retains width")
		if sector == 1:
			await capture("picker")
		await press("Sprint • 30s")
		await wait_deploy()
		check(game.sprint and game.state == "play" and game.active_map.id == game.MAPS[sector].id, "sprint selected")
		check(game.ui.score_text.text.contains("30.0s") and game.ui.location_text.text == "RELAY SPRINT", "visible clock")
		game.spawn_timer = 0
		game._physics_process(0.1)
		check(game.bots.is_empty() and game.ui.goal_text.text.contains("PRACTICE"), "no enemies")
		game.elapsed = 12.0
		game._set_scope(true)
		game._physics_process(0.25)
		check(game.ui.score_text.text.contains("17.8s") and game.relay_stage == 0, "scope uses same timer")
		game.pause_game()
		game._physics_process(19.0)
		check(game.state == "pause" and game.elapsed == 12.25 and not game.can_extract(), "pause freezes race")
		await frames()
		await press("Resume")
		game.elapsed = 29.9
		game._physics_process(0.1)
		await frames()
		check(game.state == "defeat" and game.elapsed == 30.0 and game.health == 100, "timeout without damage")
		await press("Retry sprint")
		check(game.sprint and game.elapsed == 0 and game.state == "play", "retry race")
		game.elapsed = 8.0
		game.ui.refresh()
		if sector == 1:
			await capture("live")
		for i in 3:
			game.player.position = game.relay_position()
			game._update_dispatch(0.016)
			check(game.relay_stage == i + 1, "relay link")
		await frames()
		check(game.state == "victory" and game.bots.size() == 0 and game.interceptor_wait == 0, "no interceptor")
		if sector == 1:
			await capture("victory")
		await press("Sector select")
		check(not game.sprint and game.run_format == sector % 2 and game.run_difficulty == sector % 3, "resume standard selection")
		await press("Deploy")
		await wait_deploy()
		game.ui.refresh()
		check(not game.sprint and game.ui.score_text.text.contains("SCORE"), "ordinary deploy")
		game.spawn_timer = 0
		game._physics_process(0.016)
		check(game.bots.size() == 1, "ordinary enemy restored")
	check(game.record.encode_to_text() == prior, "rank unchanged")
	check((FileAccess.get_sha256(PATH) if FileAccess.file_exists(PATH) else "") == history, "no history changes")
	print("SPRINT QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
