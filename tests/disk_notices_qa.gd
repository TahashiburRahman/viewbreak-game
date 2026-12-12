extends "res://tests/disk_audio_qa.gd"

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		printerr("Use a fresh XDG_DATA_HOME under /tmp.")
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	expect(not game.ui.big_notices and game.ui.notice_text.size == Vector2(590,48), "default geometry")
	await press("Settings")
	await press("Large notices")
	await press("Done")
	await boot()
	var ui: Node = game.ui
	var label: Label = ui.notice_text
	expect(ui.big_notices and label.get_theme_font_size("font_size") == 23 and label.has_theme_stylebox_override("normal"), "saved large type and backing")
	game.start()
	await frames()
	game.challenge = 3
	game.health = 21
	ui.action_size = 2
	for inset in [100, 0]:
		ui.root.offset_left = inset
		ui.root.offset_right = -inset
		ui.root.offset_top = inset / 2
		ui.root.offset_bottom = -inset / 2
		for mirror in [false, true]:
			ui.left_handed = mirror
			ui._layout_touch()
			for line in ["RELAY SPRINT   /   Link 3 in 30 seconds. Dash to save time.", "CIRCUIT 1234 CLEARED  •  PAUSE FOR CHARGE OR EXTRACTION", "PULSE  •  Short then long beats. Move on violet!"]:
				game._notice(line, 3)
				ui.refresh()
				await frames()
				var rect := label.get_global_rect()
				expect(label.visible and label.get_line_count() <= label.get_visible_line_count(), "no clipping: " + line)
				expect(ui.root.get_global_rect().encloses(rect), "safe area")
				for other in [ui.mobile_scope, ui.mobile_ability, ui.ability_frame, ui.rematch_text, ui.health_text, ui.goal_text, ui.pause_button]:
					if other.is_visible_in_tree():
						expect(not rect.intersects(other.get_global_rect()), "clear of " + str(other.name))
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://notices.png")
	game.feedback_time = 0
	ui.refresh()
	expect(not label.visible, "no empty plate")
	game.pause_game()
	await frames()
	await press("Settings")
	await press("Large notices")
	await press("Done")
	game.resume_game()
	game._notice("HEALTH FULL", 1)
	ui.refresh()
	await frames()
	expect(label.visible and label.size == Vector2(590,48) and not label.has_theme_stylebox_override("normal"), "classic restored")
	print("NOTICES: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
