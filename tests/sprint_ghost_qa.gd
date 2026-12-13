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
	if "--capture-ghost" in OS.get_cmdline_user_args():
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
	await press("Reverse")
	await wait_deploy()
	var ghost: RefCounted = game.sprint_ghost
	check(ghost.marker == null, "off")
	game.motion_lock = true
	var start: Vector3 = game.player.position
	for i in 20:
		game.player.position = start + Vector3.RIGHT * (i+1) * 0.15
		game._physics_process(0.1)
	check(ghost.live.size() == 21, "sampled")
	game._physics_process(30)
	await frames()
	check(game.can_retry_ghost() and ghost.prior.size() == 22, "timeout retained")
	check(not ghost.available(Vector2i(game.map_index, 0)), "direction isolation")
	check(not ghost.available(Vector2i((game.map_index+1)%4, 1)), "sector isolation")
	await capture("retry")
	await press("Retry with ghost")
	check(ghost.marker != null and ghost.marker.get_child_count() == 3, "visual ghost")
	check(ghost.marker.find_children("*", "CollisionObject3D", true, false).is_empty(), "noncolliding")
	game.motion_lock = true
	game._physics_process(1.55)
	check(absf(ghost.marker.position.x - 2.325) < 0.01, "interpolation")
	check(game.relay_stage == 0 and game.health == 100 and game.score == 0, "no interaction")
	await capture("ghost")
	var saved := [game.elapsed, ghost.marker.position, ghost.live.size()]
	game.pause_game()
	game._physics_process(60)
	await frames()
	check(saved == [game.elapsed, ghost.marker.position, ghost.live.size()], "pause frozen")
	await press("Resume")
	game._physics_process(0.1)
	check(ghost.marker.position.x > 2.325, "clock resumes")
	game._set_scope(true)
	game._physics_process(0.1)
	check(not ghost.marker.visible, "hidden scoped")
	game._set_scope(false)
	game._physics_process(0.1)
	check(ghost.marker.visible, "returns overhead")
	for i in 3:
		game.elapsed = 3.0 * (i+1)
		game.player.position = game.relay_position()
		game._update_dispatch(0.016)
	await frames()
	check(game.state == "victory" and ghost.marker == null, "clean finish")
	await press("Retry with ghost")
	game._physics_process(9.1)
	check(not ghost.marker.visible, "hide past finish")
	game._physics_process(30)
	await frames()
	await press("Retry sprint")
	check(ghost.marker == null and ghost.live.size() == 1, "plain retry off")
	for i in 400:
		ghost.tick(i * 0.1, start, false)
	check(ghost.live.size() <= 301, "hard bound")
	game.main_menu()
	game.start()
	check(ghost.marker == null and ghost.live.is_empty() and not game.can_retry_ghost(), "mission reset")
	game.main_menu()
	await frames()
	print("SPRINT GHOST QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
