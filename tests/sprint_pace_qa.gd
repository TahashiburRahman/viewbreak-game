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
	if "--capture-pace" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()
	game.main_menu("maps")
	await frames()
	var daily := game.ui.menu.find_child("DailySprint", true, false) as Button
	await press(daily.text)
	await wait_deploy()
	var sector: int = game.map_index
	var reverse: bool = game.reverse_sprint
	var day: String = game.daily_sprint_date
	check(game.sprint_reference.is_empty(), "fresh session")
	link(3500)
	link(7250)
	check(game.sprint_pace(1).is_empty(), "no imaginary first delta")
	game._physics_process(30.0)
	await frames()
	check(game.state == "defeat", "timeout")
	await press("Retry sprint")
	check(game.sprint_reference == [3500,7250] and game.daily_sprint_date == day, "partial reference on daily retry")
	link(3100)
	check("0.400s ahead vs last" in game.ui.notice_text.text, "first ahead")
	game.pause_game()
	game._physics_process(45.0)
	await frames()
	await press("Resume")
	check(game.elapsed == 3.1 and game.sprint_pace(0) == "0.400s ahead", "pause preserves")
	link(7500)
	check("0.250s behind vs last" in game.ui.notice_text.text, "cumulative not leg")
	await capture("relay")
	link(10500)
	await frames()
	check(game.state == "victory" and game.sprint_pace(2).is_empty(), "unmatched split")
	check(game.sprint_reference == [3500,7250], "frozen after result")
	await press("Retry sprint")
	check(game.sprint_reference == [3100,7500,10500], "fresh prior")
	link(3100)
	link(7612)
	link(10000)
	await frames()
	var summary := game.ui.menu.find_child("SprintSummary", true, false) as Control
	var panel := summary.find_child("SprintSplits", true, false)
	for i in 3:
		var labels := panel.get_child(i).find_children("*", "Label", true, false)
		check(labels.size() == 3 and labels[2].text == ["Level","0.112s behind","0.500s ahead"][i], "visible delta")
		check(panel.get_child(i).get_global_rect().encloses(labels[2].get_global_rect()), "delta bounds")
	check(game.ui.root.get_global_rect().encloses(summary.get_global_rect()), "result bounds")
	await capture("result")
	await press("Sector select")
	check(game.sprint_reference.is_empty(), "picker clears snapshot")
	await press("Reverse" if not reverse else "Sprint • 30s")
	await wait_deploy()
	check(game.reverse_sprint != reverse and game.sprint_reference.is_empty(), "opposite direction")
	game.map_index = (sector + 1) % 4
	game.reverse_sprint = reverse
	game.start()
	await frames()
	check(game.sprint_reference.is_empty(), "other sector")
	game.map_index = sector
	game.start()
	await frames()
	check(game.sprint_reference == [3100,7612,10000], "same route outside daily")
	game._physics_process(30.0)
	await frames()
	await press("Retry sprint")
	check(game.sprint_reference.is_empty(), "zero-link timeout replaces reference")
	game.main_menu()
	game.start()
	await frames()
	check(not game.sprint and game.sprint_reference.is_empty() and game.sprint_pace(0).is_empty(), "mission")
	game.main_menu()
	await frames()
	print("SPRINT PACE QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)

func link(ms: int) -> void:
	game.elapsed = ms / 1000.0
	game.player.position = game.relay_position()
	game._update_dispatch(0.016)
	game.ui.refresh()
