extends "res://tests/results_qa.gd"
## Exercise extract with real menu input, including the locked state and a mode change.

func find_button(title: String) -> Button:
	for child in game.ui.menu.find_children("*", "Button", true, false):
		if child.text.begins_with(title):
			return child
	return null

func _run() -> void:
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	game.ui.story_on = true
	await frames()
	var mission_story: String = game.story_beat().victory
	game.set_run_format(game.ENDLESS)
	game.start()
	game.ui.refresh()
	expect(game.ui.location_text.text.contains("CIRCUIT 01") and not game.ui.extract_hint.visible, "first circuit")
	game.pause_game()
	await frames()
	var lock := find_button("Extract")
	expect(lock != null and lock.disabled, "locked extraction")
	if lock:
		await press(lock.text)
	expect(game.state == "pause", "premature extraction ignored")
	await press("Resume")
	game.relay_stage = 3
	game._spawn_bot(true)
	var boss: Dictionary = game.bots[0]
	for i in boss.hp:
		game._hit_bot(boss.body)
	game.ui.refresh()
	await frames()
	expect(game.ui.location_text.text.contains("CIRCUIT 02") and game.ui.goal_text.text.contains("RELAYS 0 / 3"), "phase reset")
	expect(game.ui.extract_hint.is_visible_in_tree(), "HUD signals extraction")
	expect(game.ui.root.get_global_rect().encloses(game.ui.extract_hint.get_global_rect()), "hint inside safe area")
	game.pause_game()
	await frames()
	expect(caption().contains("1 CLEARED"), "pause labels cleared circuits")
	await press("Settings")
	await press("Done")
	var active := find_button("Extract")
	expect(active != null and not active.disabled, "settings return preserves extraction")
	for control in game.ui.menu.find_children("*", "Button", true, false):
		expect(game.ui.root.get_global_rect().encloses(control.get_global_rect()), control.text + " inside safe area")
	await press("Extract")
	expect(game.state == "victory" and caption().contains("Extracted"), "extract success")
	expect(caption().contains("CIRCUITS CLEARED  1") and not caption().contains(mission_story), "no mission ending")
	await press("Restart")
	game.ui.refresh()
	expect(not game.ui.extract_hint.visible and game.wave_index == 1, "restart clears hint")
	game._damage(100)
	await frames()
	expect(caption().contains("Signal lost") and caption().contains("CIRCUITS CLEARED  0"), "defeat is not extraction")
	game.main_menu()
	game.set_run_format(game.MISSION)
	game.start()
	game.ui.refresh()
	expect(not game.ui.location_text.text.contains("CIRCUIT"), "no leftover circuit")
	game.pause_game()
	await frames()
	expect(not find_button("Extract"), "mission cannot extract")
	print("ENDLESS HUD QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
