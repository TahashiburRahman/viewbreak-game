extends "res://tests/disk_padzone_qa.gd"
## Synthetic pad motion only. Fresh disposable Linux profile.
func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	check(game.pad_speed == 1, "v18 default")
	game.pad_zone = 2
	game.look_response = 1
	game.look_sensitivity = 1.25
	game.invert_y = true
	for index in [2,0,1]:
		game.ui._open_settings("menu")
		for i in 4:
			await process_frame
		var picker: OptionButton
		for b in game.ui.menu.find_children("*","Button",true,false):
			check(game.ui.root.get_global_rect().encloses(b.get_global_rect()),"safe "+b.text)
			if b is OptionButton and b.get_item_text(0) == "Gentle":
				picker = b
		check(picker != null and game.ui._pad_controls().has(picker), "pad reachable")
		var row: Control = picker.get_parent().get_parent()
		check(row.size.x <= 410, "row width "+str(row.size.x))
		for n in game.ui._pad_controls().size():
			tap(JOY_BUTTON_DPAD_DOWN)
			if game.ui.pad_focus == picker:
				break
		check(game.ui.pad_focus == picker, "D-pad focus")
		tap(JOY_BUTTON_DPAD_RIGHT)
		check(game.pad_speed == index,"D-pad preset")
		tap(JOY_BUTTON_B)
		await boot()
		check(game.pad_speed == index and game.pad_zone == 2 and game.look_response == 1 and game.invert_y and game.look_sensitivity == 1.25,"independent save")
		game.start()
		await physics_frame
		stick(JOY_AXIS_RIGHT_X,0.3)
		check(game.pad_id == -1,"wide dead zone preserved")
		tap(JOY_BUTTON_LEFT_SHOULDER)
		stick(JOY_AXIS_LEFT_X,1)
		stick(JOY_AXIS_RIGHT_X,1)
		stick(JOY_AXIS_RIGHT_Y,1)
		stick(JOY_AXIS_RIGHT_X,-1,2)
		check(game.pad_id == 1 and game.pad_look == Vector2.ONE and game._move_axis() == Vector2.RIGHT,"owner and independent sticks")
		game.yaw = 0
		game.pitch = 0
		step(1)
		var angle: float = 2.75 / 60.0 * [0.65,1.0,1.4][index] * 1.25 / sqrt(2.0)
		check(is_equal_approx(game.yaw,-angle) and is_equal_approx(game.pitch,angle*0.6),"normalized pad with Steady and inversion")
		for unit in [0.004,0.0024]:
			game.yaw = 0
			game.pitch = 0
			game._look_delta(Vector2.ONE,unit)
			check(is_equal_approx(game.yaw,-unit*1.25) and is_equal_approx(game.pitch,unit*1.25*0.6),"pointer gain unchanged")
		game._pad_connection(1,false)
		check(game.pad_id == -1 and game.pad_look == Vector2.ZERO and game.state == "pause","disconnect")
		game.main_menu()
	print("PAD SPEED: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
