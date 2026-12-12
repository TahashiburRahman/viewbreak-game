extends "res://tests/disk_touch_size_qa.gd"
## Synthetic settings and HUD only. Fresh /tmp profile.
func _run() -> void:
	profile = OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	check(not game.ui.relay_compass, "default off")
	game.start()
	game.player.position = game.relay_position() + Vector3(0,0,13)
	game.ui.refresh()
	check(game.ui.goal_text.text == "RELAYS 0 / 3  •  13m  •  HAZARD 1", "default unchanged: " + game.ui.goal_text.text)
	game.main_menu()
	await frames()
	await press("Settings")
	await press("Relay compass")
	for b in game.ui.menu.find_children("*","Button",true,false):
		check(game.ui.root.get_global_rect().encloses(b.get_global_rect()),"settings bounds: " + b.text)
		if b.text == "Relay compass":
			check(game.ui._pad_controls().has(b) and b.button_pressed, "enabled and pad reachable")
	await press("Done")
	await boot()
	var ui: Node = game.ui
	check(ui.relay_compass, "saved")
	ui.root.offset_left = 96
	ui.root.offset_right = -96
	for sprint in [false,true]:
		game.sprint = sprint
		game.reverse_sprint = sprint
		game.start()
		game.health = 18
		game.challenge = -1 if sprint else 0
		game.challenge_target = 2
		game._notice("Linked",3)
		for stage in 3:
			game.relay_stage = stage
			var i := 0
			for direction in ["N","NE","E","SE","S","SW","W","NW"]:
				var point := Vector2.UP.rotated(i * PI / 4.0) * 39.5
				game.player.position = game.relay_position() - Vector3(point.x,0,point.y)
				ui.refresh()
				await process_frame
				check(ui.goal_text.text.contains("•  "+direction+" 40m  •"),ui.goal_text.text)
				check(ui.goal_text.text.contains("PRACTICE" if sprint else "HAZARD"), "context")
				check(ui.goal_text.get_parent().get_parent().size.x <= 324,"same panel")
				check(ui.health_text.text.begins_with("LOW") and ui.notice_text.text == "Linked","critical and notice")
				check(ui.rematch_text.visible != sprint and ui.score_text.text.contains("LEFT" if sprint else "SCORE"),"timer and rematch")
				i += 1
		game.player.position = game.relay_position()
		check(ui._relay_range() == "0m","no false north")
		game.player.position.z += 10
		game._set_scope(true)
		ui.refresh()
		check(ui._relay_range() == "10m", "scope distance only")
		game._set_scope(false)
		game.relay_stage = 3
		ui.refresh()
		check(not ui.relay_indicator.visible and not ui.goal_text.text.contains("10m"),"hidden after final relay")
		game.main_menu()
	print("BEARING QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
