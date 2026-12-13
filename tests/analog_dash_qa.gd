extends "res://tests/pad_qa.gd"
## A small but live command must steer Dash immediately, before facing catches up.
func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.sound.muted = true
	for preset in 3:
		game.pad_zone = preset
		for mouse in [0.2, 0.7, 2.0]:
			game.dead_zone = mouse
			for sign_x in [-1.0, 1.0]:
				game.start()
				await physics_frame
				var threshold: float = game.PAD_ZONES[preset]
				stick(JOY_AXIS_LEFT_X, sign_x * lerpf(threshold, 1, 0.08))
				check(game._move_axis().x * sign_x > 0.07, "live axis")
				tap(JOY_BUTTON_A)
				check(game.dash_left > 0 and game.dash_direction.x * sign_x > 0.99, "analog dash follows input")
				step(1)
				check(game.player.velocity.x * sign_x > 1, "first step")
			game.start()
			await physics_frame
			var forward: Vector3 = -game.player.basis.z
			stick(JOY_AXIS_LEFT_X, game.PAD_ZONES[preset] * 0.8)
			tap(JOY_BUTTON_A)
			check(game.dash_direction.is_equal_approx(forward), "inside dead zone still uses facing")
	if game.touch_mode:
		game.dead_zone = 0.7
		game.start()
		await physics_frame
		var finger := InputEventScreenTouch.new()
		finger.position = Vector2(330, 380)
		finger.pressed = true
		root.push_input(finger, true)
		var drag := InputEventScreenDrag.new()
		drag.relative = Vector2(20, 0)
		drag.position = finger.position + drag.relative
		root.push_input(drag, true)
		check(game.touch_axis.x > 0.07, "live drag")
		var button := InputEventScreenTouch.new()
		button.index = 1
		button.position = game.ui.mobile_ability.get_global_rect().get_center()
		for pressed in [true, false]:
			button.pressed = pressed
			root.push_input(button, true)
		check(game.dash_left > 0 and game.dash_direction.x > 0.99, "small touch drag steers dash")
		finger.pressed = false
		root.push_input(finger, true)
	print("ANALOG DASH: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
