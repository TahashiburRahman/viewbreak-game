extends SceneTree
## Fresh disposable Linux XDG_DATA_HOME under /tmp. Use -- --touch-ui [--wide].
var game: Node
var checks := 0
var failed := 0
var profile: String

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func frames() -> void:
	for i in 3:
		await process_frame

func boot() -> void:
	if is_instance_valid(game):
		game.free()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()

func tap(button: Button) -> void:
	check(button.is_visible_in_tree() and not button.disabled, "enabled: " + button.text)
	var point := button.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame
	await frames()

func press(title: String) -> void:
	for b in game.ui.menu.find_children("*", "Button", true, false):
		if b.text == title and not (b is OptionButton):
			await tap(b)
			return
	check(false, "missing " + title)

func geometry(index: int, left: bool) -> void:
	var ui: Node = game.ui
	var hud: Rect2 = ui.hud.get_global_rect()
	var view: Rect2 = ui.mobile_scope.get_global_rect()
	var action: Rect2 = ui.mobile_ability.get_global_rect()
	var widths := [154, 178, 222]
	check(view.size.x == widths[index] and action.size.x == widths[index], "width %d: %s / %s" % [index, view, action])
	check((view.position.x - hud.position.x if left else hud.end.x - view.end.x) == 42, "mirrored margin")
	check(hud.encloses(view) and hud.encloses(action), "HUD safe bounds")
	check(action.end.y + 13 == view.position.y and view.end.y == hud.end.y - 22, "distinct targets")
	check(not view.intersects(ui.notice_text.get_global_rect()), "notice outside view")
	check(ui.mobile_blocks(view.get_center()) and ui.mobile_blocks(action.get_center()), "hit regions")
	if index == 1:
		check(view.size == Vector2(178,84) and action.size == Vector2(178,72), "default dimensions")
	for i in 12:
		var x := (i * 27.0) if left else (hud.size.x - i * 27.0)
		ui._position_relay(Vector2(x, hud.size.y + 80))
		var arrow: Rect2 = ui.relay_indicator.get_global_rect()
		check(not arrow.intersects(view) and not arrow.intersects(action), "relay clear")

func _run() -> void:
	profile = OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg") or "--touch-ui" not in OS.get_cmdline_user_args():
		printerr("Use -- --touch-ui with an empty /tmp profile.")
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	await boot()
	check(game.ui.action_size == 1, "fresh default")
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
			await press("Done")
			await boot()
			check(game.ui.action_size == index and game.ui.left_handed == left, "persist reboot")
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
	print("TOUCH SIZE QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
