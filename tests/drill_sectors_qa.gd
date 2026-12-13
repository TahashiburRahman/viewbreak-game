extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func settle() -> void:
	for i in 4:
		await process_frame

func mouse(at: Vector2, index: MouseButton, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = at
	e.button_index = index
	e.pressed = down
	root.push_input(e, true)

func motion(at: Vector2, dragging: bool, delta := Vector2.ZERO) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.relative = delta
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if dragging else 0
	root.push_input(e, true)

func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.character_index = 7
	game.map_index = 2
	game.ui.show_page("characters")
	await settle()
	var select: Node = game.ui.menu.get_child(0)
	var saved := [game.character_index, game.map_index, game.run_format, game.score, game.sprint, game.state, game.elapsed, game.best_score]
	game._click_button(select.drill_button.text)
	await settle()
	var drill := select.get_node("RelayDrill")
	var previous: String = drill.course_button.text
	check(drill.course == 0 and "Starter" in previous, "starter unchanged")
	var seen := {}
	for sector in 4:
		game._click_button(drill.course_button.text)
		await settle()
		check(drill.stage == 0 and not drill.scoped and not drill.cleared, "reset")
		check(drill.course == sector+1 and game.MAPS[sector].name in drill.course_button.text, "sector label")
		check(drill.get_global_rect().encloses(drill.course_button.get_global_rect()), "visible selector")
		var path: PackedVector2Array = drill.courses[drill.course]
		seen[str(path)] = true
		var rect: Rect2 = drill.board.get_global_rect()
		var center := rect.get_center()
		for i in 3:
			var source: Vector3 = game.RELAY_ROUTES[sector][i]
			check(is_equal_approx(path[i].x,0.5 + source.x * 0.095), "horizontal bend")
			var target := rect.position + rect.size * path[i]
			check(rect.grow(-54).has_point(target), "ring inside board")
			if i:
				check(path[i].y < path[i-1].y and ((path[i]-path[i-1])*rect.size).length() > 108, "ordered distinct")
		if "--capture-board" in OS.get_cmdline_user_args() and sector == 1:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://sector.png")
		motion(rect.position + rect.size * path[2], game.touch_mode)
		check(drill.stage == 0, "no skipping")
		if game.touch_mode:
			mouse(rect.position + rect.size * path[0], MOUSE_BUTTON_LEFT, true)
		for i in 3:
			motion(rect.position + rect.size * path[i], game.touch_mode)
			check(drill.stage == i + 1, "real board input")
		if game.touch_mode:
			mouse(center, MOUSE_BUTTON_LEFT, false)
			game._click_button("Scope")
		else:
			mouse(center, MOUSE_BUTTON_RIGHT, true)
		mouse(center, MOUSE_BUTTON_LEFT, true)
		mouse(center, MOUSE_BUTTON_LEFT, false)
		mouse(center, MOUSE_BUTTON_RIGHT, false)
		await settle()
		check(drill.cleared, "sector completed")
		game._click_button("Replay drill")
		await settle()
		check(drill.stage == 0 and drill.course == sector+1 and drill.courses[drill.course] == path, "retain course")
		if game.touch_mode:
			mouse(rect.position + rect.size * path[0], MOUSE_BUTTON_LEFT, true)
		motion(rect.position + rect.size * path[0], game.touch_mode)
		if game.touch_mode:
			mouse(rect.position + rect.size * path[0], MOUSE_BUTTON_LEFT, false)
		check(drill.stage == 1, "partial route")
	check(seen.size() == 4, "distinct paths")
	game._click_button(drill.course_button.text)
	await settle()
	check(drill.course_button.text == previous and drill.stage == 0, "wrap")
	game._click_button("Back to roster")
	await settle()
	check(saved == [game.character_index, game.map_index, game.run_format, game.score, game.sprint, game.state, game.elapsed, game.best_score], "practice only")
	check(game.ui.page == "characters" and not select.has_node("RelayDrill"), "exit")
	print("DRILL SECTORS: ", checks, " checks / ", failures, " failures")
	quit(1 if failures else 0)
