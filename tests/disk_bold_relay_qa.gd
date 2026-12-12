extends "res://tests/disk_touch_size_qa.gd"
## Fresh Linux profile. Upgrade from v20 keys without the new preference.
func _run() -> void:
	profile = OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	var cfg := ConfigFile.new()
	cfg.set_value("display","relay_compass",true)
	cfg.set_value("display","big_notices",true)
	cfg.set_value("touch","action_size",2)
	cfg.set_value("gamepad","speed",2)
	check(cfg.save("user://settings.cfg")==OK,"fixture")
	await boot()
	var ui: Node = game.ui
	check(ui.relay_compass and not ui.bold_relay and ui.big_notices,"v20 legacy flags")
	check(ui.relay_indicator.get_theme_color("font_color")==ui.LILAC and ui.relay_indicator.get_theme_constant("outline_size")==4 and not ui.relay_indicator.has_theme_stylebox_override("normal"),"exact classic")
	await press("Settings")
	await press("Bold relay")
	for b in ui.menu.find_children("*","Button",true,false):
		check(ui.root.get_global_rect().encloses(b.get_global_rect()),"safe "+b.text)
		if b.text=="Bold relay":
			check(ui._pad_controls().has(b) and b.button_pressed,"pad reachable")
	await press("Done")
	await boot()
	ui = game.ui
	check(ui.bold_relay and ui.relay_compass and ui.big_notices and game.pad_speed==2 and ui.action_size==2,"retained keys")
	var arrow: Label = ui.relay_indicator
	check(arrow.get_theme_color("font_color")==Color.WHITE and arrow.get_theme_stylebox("normal").bg_color==Color.BLACK,"contrast")
	ui.root.offset_left = 90
	ui.root.offset_right = -90
	ui.root.offset_top = 36
	ui.root.offset_bottom = -36
	for arena in 4:
		game.map_index = arena
		game.start()
		game.chain = 2
		game.chain_left = 3
		game.challenge = 1
		game.challenge_target = 3
		game.health = 11
		game._notice("Linked",3)
		ui.refresh()
		await frames()
		check(ui.goal_text.get_theme_color("font_color")==Color.WHITE and ui.health_text.text.begins_with("LOW"),"bearing only")
		for left in [true,false]:
			ui.left_handed = left
			ui._layout_touch()
			for target in [Vector2(-100,-100),Vector2(2000,-100),Vector2(-100,1200),Vector2(2000,1200),Vector2(540,1200)]:
				ui._position_relay(target)
				await process_frame
				var rect := arrow.get_global_rect()
				check(rect.size == Vector2(40,40) and ui.hud.get_global_rect().encloses(rect),"unchanged 40px safe arrow "+str(rect))
				for item in [ui.mobile_scope,ui.mobile_ability,ui.notice_text,ui.rematch_text,ui.chain_frame,ui.goal_text]:
					if item.visible:
						check(not rect.intersects(item.get_global_rect()),"exclusion")
		game.relay_stage = 3
		ui.refresh()
		check(not arrow.visible and ui.goal_text.get_theme_color("font_color")==ui.LILAC,"no post-relay styling")
		game.main_menu()
	ui.root.offset_left=0
	ui.root.offset_right=0
	ui.root.offset_top=0
	ui.root.offset_bottom=0
	await frames()
	await press("Settings")
	await press("Bold relay")
	await press("Done")
	await boot()
	check(not game.ui.bold_relay and game.ui.relay_compass and not game.ui.relay_indicator.has_theme_stylebox_override("normal"),"restore")
	print("BOLD RELAY: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
