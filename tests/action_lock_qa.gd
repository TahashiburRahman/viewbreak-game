extends SceneTree
## Input events go through the same buttons as play. The simulation step is
## controlled so last-frame availability can be tested without a timing race.
var game: Node
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures < 5:
			printerr("ACTION LOCK FAIL: ", label)

func press(button: Button) -> void:
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = button.get_global_rect().get_center()
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame

func _run() -> void:
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var ui: Node = game.ui
	for hand in [false, true]:
		for size in 3:
			game.start()
			ui.left_handed = hand
			ui.action_size = size
			ui._layout_touch()
			game._physics_process(0.05)
			await process_frame
			if game.touch_mode:
				await press(ui.mobile_scope)
				check(game.scoped and not ui.mobile_ability.disabled, "Shield ready on entry")
				await press(ui.mobile_ability)
				check(game.shield_left > 0.0, "Shield still available immediately")
				await press(ui.mobile_scope)
			else:
				game._test_mouse(MOUSE_BUTTON_RIGHT, true)
				game._test_mouse(MOUSE_BUTTON_RIGHT, false)
			check(not game.scoped and game.transition > 0 and game.dash_timer == 0.0, "overhead return guard")
			check(ui.ability_text.text.contains("DASH") and not ui.ability_text.text.contains("READY"), "never announce unavailable dash")
			if game.touch_mode:
				check(ui.mobile_ability.disabled and ui.mobile_charge.visible, "return lock reflected on touch")
				await press(ui.mobile_ability)
				check(game.dash_left == 0 and game.touch_index < 0, "guarded press consumes no charge or movement")
			game._physics_process(game.transition - 0.001)
			check(ui.ability_text.text.contains("0.1s"), "locked until last millisecond")
			game._physics_process(0.002)
			check(ui.ability_text.text.contains("READY"), "ready as soon as guard clears")
			if game.touch_mode:
				check(not ui.mobile_ability.disabled and ui.mobile_ability.text == "Dash", "action enabled again")
				await press(ui.mobile_ability)
			else:
				game._ability()
			check(game.dash_left > 0.0, "first eligible input works")
			game._set_scope(true)
			game._set_scope(false)
			check(ui.ability_bar.value < 0.01, "real cooldown remains dominant")
	print("ACTION LOCK: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
