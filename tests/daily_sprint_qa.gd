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
	if "--capture-daily" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()
	var midnight := Time.get_unix_time_from_datetime_string("2028-03-01T00:00:00")
	var before: Dictionary = game.daily_sprint_pair(midnight - 0.001)
	var after: Dictionary = game.daily_sprint_pair(midnight)
	check(before.date == "2028-02-29" and after.date == "2028-03-01", "UTC leap midnight")
	check(before.sector != after.sector, "rotation")
	var routes := {}
	for i in 8:
		var t := midnight + i * 86400
		var p: Dictionary = game.daily_sprint_pair(t)
		check(p == game.daily_sprint_pair(t + 86399.99), "same UTC date")
		routes[Vector2i(p.sector, int(p.reverse))] = true
	check(routes.size() == 8, "both directions on all maps")
	game.main_menu("maps")
	await frames()
	var daily := game.ui.menu.find_child("DailySprint", true, false) as Button
	var today: Dictionary = game.daily_sprint_pair(Time.get_unix_time_from_system())
	check(daily.text.contains(game.MAPS[today.sector].name) and daily.text.contains("Reverse" if today.reverse else "Forward"), "preview")
	for b in game.ui.menu.find_children("*", "Button", true, false):
		check(game.ui.menu.get_child(0).get_global_rect().encloses(b.get_global_rect()), "safe " + b.text)
	await capture("picker")
	await press(daily.text)
	await wait_deploy()
	check(game.sprint and game.daily_sprint_date == today.date and game.map_index == today.sector and game.reverse_sprint == today.reverse, "actual launch")
	check(game.ui.location_text.text.begins_with("DAILY"), "HUD")
	game._physics_process(30.0)
	await frames()
	check(game.state == "defeat", "timed out")
	await press("Retry sprint")
	check(game.daily_sprint_date == today.date and game.map_index == today.sector and game.reverse_sprint == today.reverse and game.elapsed == 0.0, "same retry")
	for i in 3:
		game.elapsed = 3.0 * (i+1)
		game.player.position = game.RELAY_ROUTES[today.sector][2-i if today.reverse else i]
		game._update_dispatch(0.016)
	await frames()
	check(game.state == "victory" and game.bots.is_empty(), "practice complete")
	var times: RefCounted = game.reverse_records if today.reverse else game.sprint_records
	check(times.result == 9000, "correct route results")
	await capture("result")
	await press("Sector select")
	check(not game.sprint and game.daily_sprint_date.is_empty(), "clear daily")
	await press("Deploy")
	await wait_deploy()
	check(not game.sprint and game.run_format == game.MISSION and game.daily_sprint_date.is_empty(), "normal mission")
	game.main_menu()
	await frames()
	print("DAILY SPRINT QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
