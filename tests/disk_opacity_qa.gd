extends "res://tests/disk_touch_size_qa.gd"
## Use -- --touch-ui [--wide] with fresh disposable XDG_DATA_HOME under /tmp.

func _run() -> void:
	profile = OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg") or "--touch-ui" not in OS.get_cmdline_user_args():
		printerr("Use -- --touch-ui with an empty /tmp profile.")
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	check(game.ui.action_opacity == 0 and game.ui.action_size == 1, "fresh default")
	for left in [false, true]:
		for index in [1, 0, 2]:
			await press("Settings")
			if game.ui.left_handed != left:
				await press("Action buttons on left")
			await press(["Compact", "Default", "Large"][index])
			check(game.ui.action_size == index and game.ui.left_handed == left, "size and hand applied")
			for button in game.ui.menu.find_children("*", "Button", true, false):
				check(game.ui.root.get_global_rect().encloses(button.get_global_rect()), "settings safe: " + button.text)
				if button.text in ["Compact", "Default", "Large"]:
					check(button.focus_mode == Control.FOCUS_ALL and game.ui._pad_controls().has(button), "keyboard and pad")
			for step in 5:
				var alpha: int = [85,70,100][game.ui.action_opacity]
				var before := roundi(game.ui.ACTION_ALPHA[game.ui.action_opacity] * 100)
				await press("Button opacity: %d%%" % before)
				for item in game.ui.menu.find_children("*","Label",true,false):
					if item.text == "Dash":
						check(roundi(item.get_theme_stylebox("normal").bg_color.a * 100) == alpha, "live preview")
				for b in [game.ui.mobile_scope, game.ui.mobile_ability]:
					check(roundi(b.get_theme_stylebox("normal").bg_color.a * 100) == alpha, "idle fill")
					check(b.get_theme_stylebox("pressed").bg_color.a == 1 and b.get_theme_color("font_color").a == 1, "solid feedback")
			var saved: int = game.ui.action_opacity
			await press("Done")
			await boot()
			check(game.ui.action_size == index and game.ui.left_handed == left, "persist reboot")
			check(game.ui.action_opacity == saved and game.ui.mobile_ability.get_theme_stylebox("disabled").bg_color.a == 1, "saved opacity and solid countdown")
			game.start()
			game.ui.refresh()
			await frames()
			geometry(index, left)
			await tap(game.ui.mobile_ability)
			check(game.dash_left > 0, "dash pressed")
			await tap(game.ui.mobile_scope)
			check(game.scoped, "enter combat view")
			await tap(game.ui.mobile_ability)
			game.ui.refresh()
			await frames()
			check(game.shield_left > 0 and game.ui.mobile_charge.visible, "shield pressed")
			geometry(index, left)
			check(game.ui.mobile_ability.get_global_rect().encloses(game.ui.mobile_charge.get_global_rect()), "meter contained")
			await tap(game.ui.mobile_scope)
			check(not game.scoped and game.run_shots == 0 and game.touch_index < 0, "exit without stray shot")
			game.main_menu()
			await frames()
	print("TOUCH OPACITY QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
