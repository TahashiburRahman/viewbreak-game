extends "res://tests/disk_touch_size_qa.gd"

func fonts(large: bool) -> void:
	var ui: Node = game.ui
	var sizes := [19,26,18] if large else [16,22,14]
	var i := 0
	for label in [ui.health_text,ui.score_text,ui.goal_text]:
		check(label.get_theme_font_size("font_size")==sizes[i],"font "+label.text)
		i += 1
	check(ui.status_text.get_theme_font_size("font_size")==16 and ui.notice_text.get_theme_font_size("font_size")==23,"other text independent")

func fit() -> void:
	var ui: Node = game.ui
	ui.refresh()
	await frames()
	fonts(true)
	var vital: Control = ui.health_text.get_parent().get_parent()
	var mission: Control = ui.goal_text.get_parent().get_parent()
	check(vital.size.x <= 200 and vital.size.y <= 90,"vital fit %s %s %s" % [vital.size,ui.health_text.text,ui.score_text.text])
	check(mission.size.x <= 324 and mission.size.y <= 101,"goal fit %s %s" % [mission.size,ui.goal_text.text])
	check(ui.root.get_global_rect().encloses(vital.get_global_rect()) and ui.root.get_global_rect().encloses(mission.get_global_rect()),"insets")
	check(not vital.get_global_rect().intersects(ui.chain_frame.get_global_rect()),"chain")
	for label in [ui.health_text,ui.score_text,ui.goal_text]:
		check(label.get_parent().get_global_rect().encloses(label.get_global_rect()),"text in stack")
		check(label.get_combined_minimum_size().x <= label.size.x,"no clipping")
		for action in [ui.mobile_scope,ui.mobile_ability,ui.pause_button]:
			check(not action.visible or not label.get_global_rect().intersects(action.get_global_rect()),"clear buttons")

func _run() -> void:
	profile = OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	var cfg := ConfigFile.new()
	for key in ["big_notices","bold_relay","relay_compass"]:
		cfg.set_value("display",key,true)
	cfg.set_value("touch","action_size",2)
	check(cfg.save("user://settings.cfg")==OK,"legacy fixture")
	await boot()
	fonts(false)
	await press("Settings")
	await press("Larger text")
	for b in game.ui.menu.find_children("*","Button",true,false):
		check(game.ui.root.get_global_rect().encloses(b.get_global_rect()),"safe "+b.text)
	await press("Done")
	await boot()
	var ui: Node = game.ui
	check(ui.larger_text and ui.relay_compass and ui.bold_relay and ui.big_notices and ui.action_size==2,"persist")
	ui.root.offset_left = 100
	ui.root.offset_right = -100
	ui.root.offset_top = 48
	ui.root.offset_bottom = -48
	for left in [true,false]:
		ui.left_handed = left
		ui._layout_touch()
		game.map_index = 1
		game.start()
		game.chain_left = 4
		game.chain = 3
		game.health = 30
		game.heat_level = 5
		game.score = 9999999
		game.player.position = game.relay_position()+Vector3(50,0,50)
		await fit()
		check(ui.goal_text.text.contains("NW 71m") and ui.goal_text.get_theme_color("font_color")==Color.WHITE,"compass")
		game.health = 100
		game.score = 9999999999
		game.relay_stage = 3
		game.interceptor_hp = 3
		game.interceptor_max_hp = 8
		await fit()
		game.sprint = true
		game.relay_stage = 0
		game.elapsed = 0
		await fit()
		check(ui.score_text.text.contains("30.0s"),"timer")
		game.no_guide = true
		await fit()
		game.main_menu()
	ui.root.offset_left = 0
	ui.root.offset_right = 0
	ui.root.offset_top = 0
	ui.root.offset_bottom = 0
	await frames()
	await press("Settings")
	await press("Larger text")
	await press("Done")
	await boot()
	fonts(false)
	check(game.ui.bold_relay and not game.ui.larger_text,"classic restored")
	print("LARGER QA: %d checks, %d failures" % [checks,failed])
	quit(1 if failed else 0)
