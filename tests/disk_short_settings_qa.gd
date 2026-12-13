extends "res://tests/disk_pad_menu_qa.gd"
## Synthetic inputs on unclipped and deliberately inset landscape Settings.
func settle() -> void:
	for i in 5:
		await process_frame

func click(point: Vector2, wheel := false) -> void:
	for down in [true,false]:
		var e: InputEvent
		if game.touch_mode and not wheel:
			e = InputEventScreenTouch.new()
		else:
			e = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_WHEEL_DOWN if wheel else MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = point
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await process_frame
	await settle()

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name()!="Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile+"/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size=Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await settle()
	var ui: Node=game.ui
	ui._open_settings("menu")
	await settle()
	var body: ScrollContainer=ui.settings_body
	var panel: Control=body.get_parent().get_parent()
	var done: Button=body.get_parent().get_child(-1)
	check(not body.get_v_scroll_bar().visible and body.size==Vector2(808,526 if game.touch_mode else 505),"normal body "+str(body.size))
	check(panel.size==Vector2(840,654 if game.touch_mode else 626) and panel.position.y==47,"normal panel "+str(panel.get_rect()))
	var sizes := []
	for item in ui._pad_controls():
		sizes.append(item.size.y)
	ui.root.offset_left=100
	ui.root.offset_right=-100
	ui.root.offset_top=100
	ui.root.offset_bottom=-100
	await settle()
	var track: ScrollBar=body.get_v_scroll_bar()
	check(track.visible and ui.root.get_global_rect().encloses(panel.get_global_rect()),"compact panel "+str(panel.get_global_rect()))
	var fixed := done.get_global_rect()
	check(fixed.position.y>body.get_global_rect().end.y and ui.root.get_global_rect().encloses(fixed),"pinned Done")
	await click(body.get_global_rect().get_center(),true)
	check(body.scroll_vertical>0,"wheel")
	body.scroll_vertical=0
	await settle()
	await click(track.get_global_rect().end-Vector2(track.size.x/2,24))
	check(body.scroll_vertical>0,"pointer or touch scrollbar")
	var index:=0
	for item in ui._pad_controls():
		tap(JOY_BUTTON_DPAD_DOWN)
		await settle()
		check(ui.pad_focus==item and item.size.y>=sizes[index],"pad order and size "+str(index))
		if body.is_ancestor_of(item):
			check(body.get_global_rect().encloses(item.get_global_rect()),"pad visible "+str(index))
		check(done.get_global_rect()==fixed,"fixed footer")
		index+=1
	ui.hide_pad_focus()
	for item in ui._pad_controls():
		item.grab_focus()
		await settle()
		if body.is_ancestor_of(item):
			check(body.get_global_rect().encloses(item.get_global_rect()),"keyboard visible "+str(item))
	ui.reduce_motion=true
	await click(done.get_global_rect().get_center())
	check(ui.page=="menu","Done returns")
	var cfg:=ConfigFile.new()
	check(cfg.load("user://settings.cfg")==OK and cfg.get_value("display","reduce_motion",false),"Done saves")
	game.start()
	game.pause_game()
	ui._open_settings("pause")
	await settle()
	ui.reduce_motion=false
	tap(JOY_BUTTON_B)
	await settle()
	check(ui.page=="pause" and game.state=="pause" and cfg.load("user://settings.cfg")==OK and not cfg.get_value("display","reduce_motion",true),"B saves and restores pause")
	print("SHORT SETTINGS: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
