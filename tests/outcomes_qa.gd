extends SceneTree
var failures := 0
func _initialize() -> void:
	call_deferred("_run")
func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1
func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	game.start()
	game._spawn_bot(true)
	var boss: Dictionary = game.bots[0]
	boss.hp = 1
	game.interceptor_hp = 1
	game.player.position = Vector3(0, 9, 0)
	boss.body.position = Vector3(0, 9, -5)
	game.health = 1
	await physics_frame
	await physics_frame
	game._bolt(Vector3(0, 9 + float(boss.aim_height), -4), Vector3.FORWARD, true)
	game._bolt(Vector3(0, 10.05, -0.48), Vector3.BACK, false)
	game._update_bolts(1.0 / 60.0)
	check(game.state == "defeat" and game.health == 0 and game.score == 0, "Defeat is terminal on same-tick collision: state=%s hp=%d score=%d" % [game.state,game.health,game.score])
	game.start()
	game.elapsed = 63.5
	game._damage(100)
	for i in 180:
		game._physics_process(1.0 / 60.0)
	check(is_equal_approx(game.elapsed, 63.5), "Defeat freezes run clock: elapsed=%s" % game.elapsed)
	game.start()
	game._spawn_bot()
	var bot: Dictionary = game.bots[0]
	game._damage(100)
	game._hit_bot(bot.body)
	check(bot.hp == 2, "Defeat does not permit damage after run: enemy HP=%s" % bot.hp)
	print("OUTCOME FAILED: ", failures)
	quit(1 if failures else 0)
