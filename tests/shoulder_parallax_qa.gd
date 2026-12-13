extends SceneTree
## A clear shoulder mount can still project a locked target onto Floodline's bus.
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", msg)

func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.map_index = 0
	game.start()
	game.set_combat_view(1)
	game._spawn_bot()
	var bot: Node3D = game.bots[0].body
	for x: float in [4.65, 2.0, 4.65, 2.0]:
		game.player.position = Vector3(x, 0, 9)
		bot.position = Vector3(x, 0, 2)
		await physics_frame
		await physics_frame
		if not game.scoped:
			game._set_scope(true)
		game.yaw = 0
		game.pitch = -0.075
		game._update_aim_camera()
		game.ui.refresh()
		var covered := x > 4.0
		_check(game.aim_lock and game.ui.reticle.has_lock, "eye lock preserved")
		_check(covered == (not game._ray(game.shoulder.position, game.aim_point, 1).is_empty()), "fixture crosses the bus edge")
		_check(game.scope.current == covered and game.shoulder.current != covered, "camera sees the target")
		_check(game.shoulder_wall_cover == covered and game.ui.reticle.shoulder_on != covered, "cover label and reticle match the view")
		_check(game.avatar.visible != covered and game.weapon.visible == covered, "correct model visible")
		_check(game.combat_view == 1 and game.scoped, "preference and combat mode preserved")
	game._set_scope(false)
	_check(game.overhead.current and not game.ui.reticle.visible, "normal exit")
	print("Shoulder parallax: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
