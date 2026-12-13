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
	var initial: String = select.drill_button.text
	check(initial.contains("relay drill") or initial == "Relay drill", "discoverable entry")
	game._click_button(initial)
	await settle()
	var drill := select.get_node("RelayDrill")
	var rect: Rect2 = drill.board.get_global_rect()
	check(rect.size.x > 625 and rect.size.y > 235, "usable board")
	var center := rect.get_center()
	var first: Vector2 = rect.position + rect.size * drill.ROUTE[0]
	motion(center, false)
	mouse(center, MOUSE_BUTTON_RIGHT, true)
	mouse(center, MOUSE_BUTTON_RIGHT, false)
	check(not drill.scoped, "scope locked")
	motion(rect.position + rect.size * drill.ROUTE[2], false)
	check(drill.stage == 0, "cannot skip")
	if game.touch_mode:
		motion(first, false)
		check(drill.stage == 0, "no hover on touch")
		mouse(first, MOUSE_BUTTON_LEFT, true)
	for i in 3:
		motion(rect.position + rect.size * drill.ROUTE[i], game.touch_mode)
		check(drill.stage == i + 1, "relay %d" % i)
	if game.touch_mode:
		mouse(center, MOUSE_BUTTON_LEFT, false)
		game._click_button("Scope")
	else:
		mouse(center, MOUSE_BUTTON_RIGHT, true)
	check(drill.scoped, "enter scope")
	mouse(center + Vector2(105, 0), MOUSE_BUTTON_LEFT, true)
	mouse(center + Vector2(105, 0), MOUSE_BUTTON_LEFT, false)
	check(not drill.cleared, "miss")
	if game.touch_mode:
		game._click_button("Overhead")
	else:
		mouse(center, MOUSE_BUTTON_RIGHT, false)
	check(not drill.scoped and drill.stage == 3, "release keeps route")
	if game.touch_mode:
		game._click_button("Scope")
	else:
		mouse(center, MOUSE_BUTTON_RIGHT, true)
	mouse(center, MOUSE_BUTTON_LEFT, true)
	mouse(center, MOUSE_BUTTON_LEFT, false)
	mouse(center, MOUSE_BUTTON_RIGHT, false)
	check(drill.cleared and drill.completed(), "completion retained")
	await settle()
	if "--capture-drill" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://complete.png")
	game._click_button("Replay drill")
	check(not drill.scoped and not drill.cleared and drill.stage == 0, "restart")
	await settle()
	if "--capture-drill" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://drill.png")
	# Both endpoints are outside the ring, but a single input sample crosses it.
	var edge := first - Vector2(78, 0)
	var sweep := Vector2(156, 0)
	if game.touch_mode:
		motion(edge + sweep, false, sweep)
		check(drill.stage == 0, "fast hover is not a touch drag")
		mouse(edge, MOUSE_BUTTON_LEFT, true)
		mouse(edge, MOUSE_BUTTON_LEFT, false)
		mouse(edge + sweep, MOUSE_BUTTON_LEFT, true)
		motion(edge + sweep, true)
		check(drill.stage == 0, "lifting and retouching does not bridge a gap")
		mouse(edge + sweep, MOUSE_BUTTON_LEFT, false)
		mouse(edge, MOUSE_BUTTON_LEFT, true)
	motion(edge, game.touch_mode)
	motion(edge + Vector2(0, -62), game.touch_mode, Vector2(0, -62))
	motion(edge + sweep + Vector2(0, -62), game.touch_mode, sweep)
	check(drill.stage == 0, "nearby sweep misses")
	motion(edge + sweep, game.touch_mode, Vector2(0, 62))
	motion(edge, game.touch_mode, -sweep)
	check(drill.stage == 1, "fast crossing links a ring without landing on it")
	if game.touch_mode:
		mouse(edge, MOUSE_BUTTON_LEFT, false)
	game._click_button("Back to roster")
	await settle()
	check(select.drill_button.text == "Relay drill" and not select.has_node("RelayDrill"), "prompt retires")
	check(game.character_index == 7 and game.map_index == 2 and game.ui.page == "characters", "same selection")
	game._click_button("Relay drill")
	await settle()
	check(select.has_node("RelayDrill"), "reopen")
	game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()
	check(game.ui.page == "characters" and not select.has_node("RelayDrill"), "Android Back closes drill first")
	await settle()
	game._click_button("Choose map")
	await settle()
	check(game.ui.page == "maps", "normal navigation")
	print("Relay drill: ", checks, " checks / ", failures, " failures")
	quit(1 if failures else 0)
