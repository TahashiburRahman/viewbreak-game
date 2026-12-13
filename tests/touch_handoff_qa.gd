extends SceneTree

var game: Node
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func expect(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL ", label)

func frames(count: int = 2) -> void:
	for i in count:
		await physics_frame
		await process_frame

func touch(pos: Vector2, pressed: bool, index: int = 5, canceled: bool = false) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pos
	event.pressed = pressed
	event.canceled = canceled
	event.index = index
	root.push_input(event, true)

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.sound.muted = true
	if not game.touch_mode:
		print("SKIP: use -- --touch-ui")
		quit()
		return
	for side in [false, true]:
		for size in 3:
			for begin_scoped in [false, true]:
				game.start()
				game.ui.left_handed = side
				game.ui.action_size = size
				game.ui._layout_touch()
				await frames()
				game._physics_process(0.1)
				var view: Vector2 = game.ui.mobile_scope.get_global_rect().get_center()
				var action: Vector2 = game.ui.mobile_ability.get_global_rect().get_center()
				if begin_scoped:
					touch(view, true, 2)
					touch(view, false, 2)
					game._physics_process(0.1)
				touch(action, true, 1)
				expect(game.ui.mobile_ability.button_pressed and game.scoped == begin_scoped, "initial finger held")
				touch(view, true, 2)
				touch(view, false, 2)
				game._physics_process(0.1)
				expect(game.scoped != begin_scoped and not game.ui.mobile_ability.disabled, "new action ready")
				touch(action, false, 1)
				expect(game.shield_timer == 0 and game.dash_timer == 0 and game.run_shots == 0, "old release spends neither action")
				touch(action, true, 1)
				touch(action, false, 1)
				expect((game.shield_timer > 0 if game.scoped else game.dash_timer > 0), "fresh tap activates new action")
	print("TOUCH HANDOFF: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
