extends SceneTree
## Accelerated split-boundary test. A separate run uses real simulated steering.
var game: Node
var checks := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func frames() -> void:
	for i in 4:
		await process_frame

func capture(label: String) -> void:
	if "--capture-splits" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()
	var before: Dictionary = game.sprint_records.times.duplicate()
	var stamps := [1234, 3456, 7890]
	var legs := [1234, 2222, 4434]
	for count in 4:
		game.map_index = count
		game.sprint = true
		game.start()
		check(game.sprint_splits.is_empty(), "clean start")
		for i in count:
			game.elapsed = stamps[i] / 1000.0
			game.player.position = game.relay_position()
			game._set_scope(true)
			game._update_dispatch(0.016)
			check(game.sprint_splits.size() == i, "scope cannot link")
			game._set_scope(false)
			game._update_dispatch(0.016)
			check(game.sprint_splits.size() == i + 1 and game.sprint_splits[i] == stamps[i], "cumulative")
			check(game.sprint_leg_ms(i) == legs[i], "leg delta")
			if i < 2:
				game._update_dispatch(0.016)
				check(game.sprint_splits.size() == i + 1, "stay on prior ring")
				game.pause_game()
				game._physics_process(47.0)
				game.resume_game()
				game.ui.refresh()
				check(game.sprint_splits[i] == stamps[i] and game.elapsed == stamps[i] / 1000.0, "pause invariant")
				check(game.ui.location_text.text.contains("+%.3fs" % (legs[i] / 1000.0)), "HUD")
				if i == 1 and count == 2:
					await frames()
					await capture("leg")
		if count < 3:
			game.elapsed = 29.99
			game._physics_process(0.01)
		await frames()
		check(game.state == ("victory" if count == 3 else "defeat"), "outcome")
		check(game.sprint_splits.size() == count, "no timeout entry")
		var summary: Control = game.ui.menu.find_child("SprintSummary", true, false)
		var panel: Control = summary.find_child("SprintSplits", true, false)
		check(game.ui.root.get_global_rect().encloses(summary.get_global_rect()), "summary bounds")
		check(panel.get_child_count() == 3, "three slots")
		for i in 3:
			var labels := panel.get_child(i).find_children("*", "Label", true, false)
			check(labels[1].text == ("%.3fs" % (stamps[i] / 1000.0) if i < count else "Unlinked"), "slot caption")
			check(panel.get_global_rect().encloses(labels[1].get_global_rect()), "slot bounds")
		if count == 3:
			check(game.sprint_records.result == game.sprint_splits.back(), "PB matches last split")
		if count >= 2:
			await capture("splits%d" % count)
		game._click_button("Retry sprint")
		check(game.sprint and game.sprint_splits.is_empty() and game.ui.location_text.text == "RELAY SPRINT", "retry")
		game.main_menu()
		await frames()
		check(not game.sprint and game.sprint_splits.is_empty(), "leave")
	game.start()
	game.player.position = game.relay_position()
	game._update_dispatch(0.016)
	check(game.sprint_splits.is_empty() and game.relay_stage == 1, "normal mode")
	check(game.sprint_records.times == before, "PBs untouched")
	game.main_menu()
	await create_timer(0.75).timeout
	game.queue_free()
	await frames()
	print("SPLITS QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
