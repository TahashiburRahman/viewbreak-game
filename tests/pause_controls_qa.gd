extends "res://tests/disk_history_qa.gd"
## Injected Godot GUI clicks, touch, keys, controller and system Back.

func key(code: Key, repeat := false) -> void:
	for down in [true,false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = down
		e.echo = repeat and down
		root.push_input(e,true)

func pad(code: int) -> void:
	for down in [true,false]:
		var e := InputEventJoypadButton.new()
		e.device = 1
		e.button_index = code
		e.pressed = down
		root.push_input(e,true)

func snapshot() -> Array:
	return [game.player.position, game.player.velocity, game.health, game.score, game.elapsed, game.relay_stage, game.sprint, game.run_format, game.dash_left, game.shield_timer, game.touch_index, game.touch_axis, game.pad_id, game.map_index]

func bounds() -> void:
	for b in game.ui.menu.find_children("*","Control",true,false):
		if b is Button or b is Label:
			check(game.ui.root.get_global_rect().encloses(b.get_global_rect()),"safe "+b.text)

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	var ui: Node = game.ui
	await press("Field controls")
	check(ui.page=="controls" and ui._pad_controls().size()==3, "day-one controls")
	await press("Back")
	check(ui.page=="menu","day-one back")
	var label := "Controls" if game.touch_mode else "Controls  [H]"
	for format in [0,1,2]:
		game.main_menu()
		game.set_run_format(game.ENDLESS if format==1 else game.MISSION)
		game.sprint = format == 2
		game.start()
		await frames()
		game.health = 37
		game.elapsed = 4.25
		game.score = 175
		game.shield_timer = 4.0
		game.dash_left = 0.12
		game.touch_index = 5
		game.touch_axis = Vector2.RIGHT
		ui.root.offset_left = 94
		ui.root.offset_right = -94
		ui.root.offset_top = 34
		ui.root.offset_bottom = -34
		await frames()
		for down in [true,false]:
			var e: InputEvent
			if game.touch_mode:
				e = InputEventScreenTouch.new()
			else:
				e = InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT
			e.position = ui.pause_button.get_global_rect().get_center()
			e.pressed = down
			Input.parse_input_event(e)
			Input.flush_buffered_events()
			await process_frame
		await frames()
		check(game.state=="pause" and game.touch_index==-1 and game.touch_axis==Vector2.ZERO, "pause cleans ownership")
		var before := snapshot()
		bounds()
		await press(label)
		bounds()
		check(game.state=="pause" and ui.page=="pause_controls" and ui._pad_controls().size()==1,"reference without practice")
		check(text_on_page().contains("GAMEPAD") and text_on_page().contains("Drag to move" if game.touch_mode else "Move with WASD"),"shared guide")
		game._physics_process(0.16)
		await press("Back to pause")
		check(ui.page=="pause" and snapshot()==before,"GUI back frozen")
		key(KEY_H)
		key(KEY_H,true)
		check(ui.page=="pause_controls","H no repeat")
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		key(KEY_ESCAPE)
		check(ui.page=="pause_controls","no background escape")
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		key(KEY_ESCAPE)
		check(ui.page=="pause" and snapshot()==before,"escape one level")
		key(KEY_H)
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		check(ui.page=="pause" and snapshot()==before,"Android Back one level")
		for i in ui._pad_controls().size():
			pad(JOY_BUTTON_DPAD_DOWN)
			if ui.pad_focus.text == label:
				break
		pad(JOY_BUTTON_A)
		check(ui.page=="pause_controls" and ui.pad_focus.text=="Back to pause","pad reference focus")
		pad(JOY_BUTTON_START)
		check(ui.page=="pause_controls" and game.state=="pause","no Start leak")
		pad(JOY_BUTTON_B)
		check(ui.page=="pause" and snapshot()==before and ui.pad_focus.text=="Resume","pad B one level")
		await frames()
		await press("Resume")
		check(ui.page=="play" and game.state=="play" and snapshot()==before,"only explicit resume")
	print("PAUSE CONTROLS: %d checks, %d failures" % [checks,failed])
	quit(1 if failed else 0)
