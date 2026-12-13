extends SceneTree
## Script positions and direct hits, normal relay/circuit transitions and results.
var game: Node
var checks := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		if failed < 5:
			printerr("RELAY TOTALS FAIL: ", label)

func link(count: int) -> void:
	game.player.position = Vector3.ZERO
	game._update_dispatch(0.02)
	for i in count:
		game.player.position = game.relay_position()
		game._update_dispatch(0.02)
	check(game.relay_stage == count, "expected linked relays %d" % count)

func circuit() -> void:
	link(3)
	game._update_dispatch(2.1)
	var boss: Dictionary = game.bots.back()
	for hit in boss.hp:
		game.run_shots += 1
		game._hit_bot(boss.body)

func summary(expected: String) -> void:
	for i in 4:
		await process_frame
	var row := ""
	for label in game.ui.menu.find_children("*", "Label", true, false):
		if label.text.begins_with("TIME  "):
			row = label.text
			check(game.ui.root.get_global_rect().encloses(label.get_global_rect()), "summary fits")
	check(row.contains("    /    " + expected + "    /    "), expected + " actual: " + row)

func _run() -> void:
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	for map in 4:
		game.main_menu()
		game.map_index = map
		game.set_run_format(game.ENDLESS)
		game.start()
		circuit()
		game.ui.refresh()
		check(game.ui.goal_text.text.contains("RELAYS 0 / 3"), "live HUD still shows new circuit")
		game.pause_game()
		game.extract_run()
		check(game.state == "victory", "immediate extraction")
		await summary("TOTAL RELAYS  3")
		game.take_challenge(0)
		circuit()
		circuit()
		link(2)
		game.pause_game()
		game.extract_run()
		check(game.challenge_progress() == 8, "same count as rematch")
		await summary("TOTAL RELAYS  8")
		game.start()
		circuit()
		link(1)
		game._damage(100)
		check(game.state == "defeat", "defeat in next circuit")
		await summary("TOTAL RELAYS  4")
		game.main_menu()
		game.set_run_format(game.MISSION)
		game.start()
		circuit()
		check(game.state == "victory", "ordinary mission")
		await summary("RELAYS  3/3")
	print("RELAY TOTALS: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
