extends "res://tests/pause_controls_qa.gd"

## Opt-in with a new XDG_DATA_HOME=$(mktemp -d), repeat with -- --touch-ui.
func audit() -> void:
	var ui: Node = game.ui
	var safe: Rect2 = ui.root.get_global_rect()
	var options := []
	for item in ui.menu.find_children("*","Control",true,false):
		if item.is_visible_in_tree() and ((item is BaseButton and not item.disabled) or (item is HSlider and item.editable)):
			options.append(item)
	check(not options.is_empty(),"page has actions")
	var seen := []
	var areas := []
	for b in options:
		var r: Rect2 = b.get_global_rect()
		var tag: String = ui.page + " " + (b.text if b is Button else str(b.name))
		check(safe.encloses(r),tag + " outside " + str(r) + str(safe))
		for other in areas:
			check(not other.intersects(r), tag + " overlaps " + str(other))
		areas.append(r)
		pad(JOY_BUTTON_DPAD_DOWN)
		if is_instance_valid(ui.pad_focus):
			seen.append(ui.pad_focus)
	for b in options:
		check(seen.has(b), ui.page + " focus " + str(b.name))
	print(ui.page," ",options.size()," controls; ",safe)

func _run() -> void:
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not data.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(data + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	var config := ConfigFile.new()
	config.set_value("touch","action_size",2)
	config.set_value("touch","left_handed",true)
	check(config.save("user://settings.cfg")==OK,"legacy")
	for size in [Vector2i(1280,960),Vector2i(1280,800),Vector2i(1680,720)]:
		root.size = size
		game = load("res://scenes/main.tscn").instantiate()
		root.add_child(game)
		game.set_physics_process(false)
		await frames()
		var ui: Node = game.ui
		ui.root.offset_left = 96
		ui.root.offset_right = -24
		ui.root.offset_top = 32
		ui.root.offset_bottom = -12
		await frames()
		check(ui.action_size == 2,"legacy XL")
		audit()
		await press("Settings")
		audit()
		await press("Done")
		await press("Play")
		audit()
		await press("Choose map")
		audit()
		await press("Deploy")
		for tick in 150:
			if game.state == "play":
				break
			await process_frame
		check(game.state == "play","deploy")
		await frames()
		var safe: Rect2 = ui.root.get_global_rect()
		var pause: Rect2 = ui.pause_button.get_global_rect()
		check(safe.encloses(pause),"safe pause")
		if game.touch_mode:
			check(ui.left_handed, "legacy left handed")
			var scope: Rect2 = ui.mobile_scope.get_global_rect()
			var ability: Rect2 = ui.mobile_ability.get_global_rect()
			check(safe.encloses(scope) and safe.encloses(ability), "safe actions")
			check(not scope.intersects(ability) and not scope.intersects(pause) and not ability.intersects(pause),"distinct actions")
		for down in [true,false]:
			var e: InputEvent
			if game.touch_mode:
				e = InputEventScreenTouch.new()
			else:
				e = InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT
			e.position = pause.get_center()
			e.pressed = down
			Input.parse_input_event(e)
			Input.flush_buffered_events()
			await process_frame
		check(game.state=="pause","pause hit")
		if game.state != "pause":
			quit(1)
			return
		await frames()
		audit()
		await press("Controls" if game.touch_mode else "Controls  [H]")
		audit()
		check(ui.page=="pause_controls","paused reference")
		await press("Back to pause")
		await press("Settings")
		audit()
		await press("Done")
		check(ui.page=="pause","settings return")
		await press("Resume")
		check(game.state=="play","resume")
		game.queue_free()
		await frames()
	print("ASPECT: ",checks," checks ",failed," failures")
	quit(1 if failed else 0)
