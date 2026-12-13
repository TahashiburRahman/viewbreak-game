extends SceneTree
## godot --headless --fixed-fps 60 --path . --script tests/overnight_modes_qa.gd
## Repeat with -- --touch-ui for synthetic mobile input. Uses in-memory scores.
const SECTIONS := ["scores", "scores_scout", "scores_surge"]
const MODES := ["Standard", "Scout", "Surge"]
var checks := 0
var failures := 0
var game: Node

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _steps(n: int) -> void:
	for tick in n:
		await physics_frame
		await process_frame

func _stats() -> Array:
	return [game.run_shots, game.run_hits, game.run_kills, game.run_switches]

func _live() -> Array:
	return [game.player, game.arena, game.player.position, game.health, game.elapsed, game.score,
		game.bots.size(), game.bolts.size(), game.run_shots, game.run_hits, game.run_kills, game.run_difficulty]

func _switch(enabled: bool, total: int) -> void:
	var before := _live()
	if game.touch_mode:
		game.ui.mobile_scope.pressed.emit()
	else:
		game._test_mouse(MOUSE_BUTTON_RIGHT, enabled)
	_check(game.scoped == enabled and game.run_switches == total, "user switch %d" % total)
	_check(_live() == before, "shared simulation through switch %d" % total)
	game._set_scope(enabled)
	_check(game.run_switches == total, "idempotent switch ignored")

func _shoot() -> void:
	for down in [true, false]:
		if game.touch_mode:
			var tap := InputEventScreenTouch.new()
			tap.pressed = down
			tap.position = Vector2(510, 390)
			tap.index = 2
			root.push_input(tap, true)
		else:
			game._test_mouse(MOUSE_BUTTON_LEFT, down)

func _trial(mode: int, sector: int) -> void:
	var label := "%s, sector %d: " % [MODES[mode], sector]
	game.main_menu()
	game.set_run_difficulty(mode)
	game.map_index = sector
	game.start()
	var scale_factor: float = [1.0, 1.35, 0.79][mode]
	_check(is_equal_approx(game.spawn_timer, 2.8 * scale_factor), label + "opening delay")
	game.spawn_timer = 90.0
	await _steps(2)
	_check(game.run_difficulty == mode and game.state == "play", label + "mode applies")
	_check(game.best_score == 20 * mode + 10 + sector, label + "best uses its own mode")
	_check(_stats() == [0, 0, 0, 0], label + "clean start")
	game.set_run_difficulty((mode + 1) % 3)
	_check(game.run_difficulty == mode, label + "cannot change a live run")
	# Put the fixture above scenery, as in faction_hit_qa. Run actual area collision,
	# shot travel, health changes and kill scoring rather than injecting _hit_bot.
	game.player.position = Vector3(0, 9, 0)
	game._spawn_bot()
	var agent: Dictionary = game.bots.front()
	agent.body.position = Vector3(0, 9, -5)
	agent.attack = 90.0
	var hp: int = agent.hp
	game.score = 450
	await _steps(2)
	_switch(true, 1)
	await _steps(6)
	# A miss counts as fired once, even for duplicate input inside the cooldown.
	game.pitch = 1.0
	_shoot()
	_shoot()
	_check(_stats() == [1, 0, 0, 1], label + "miss and cooldown")
	await _steps(15)
	_check(agent.hp == hp, label + "miss did not hit")
	_switch(false, 2)
	_switch(true, 3)
	for i in hp:
		await _steps(6)
		game._face_nearest_bot()
		_shoot()
		await _steps(10)
		_check(game.run_shots == i + 2 and game.run_hits == i + 1, label + "real hit %d" % i)
		_check(game.run_kills == int(i + 1 == hp), label + "kill only at zero HP")
	_check(game.score == 550 and game.bots.is_empty(), label + "clean kill")
	_check(game.rank_index == int(mode == 0), label + "only Standard awards rank")
	var before := _stats()
	game.pause_game()
	var frozen: float = game.elapsed
	await _steps(4)
	_check(game.state == "pause" and _stats() == before and game.elapsed == frozen, label + "pause is not a user switch")
	game.resume_game()
	game.grace_left = 0.0
	game.shield_left = 0.0
	# Force an enemy contact, not a synthetic player shot. Ranged factions only.
	if sector < 2:
		game._bolt(game.player.position + Vector3(0, 1.05, -0.48), Vector3.BACK, false)
		await _steps(3)
		_check(game.health == 100 - [12, 9, 15][mode], label + "enemy damage uses mode")
		_check(_stats() == before, label + "hostile bolt is not a user shot")
	else:
		game._spawn_bot()
		var melee: Dictionary = game.bots.front()
		melee.body.position = game.player.position + Vector3.FORWARD
		melee.attack = 0.0
		melee.seen = true
		melee.in_range = true
		await _steps(3)
		var expected: int = [10, 7, 13][mode] if sector == 2 else [18, 13, 23][mode]
		_check(game.health == 100 - expected, label + "melee damage uses mode")
		_check(_stats() == before, label + "melee is not a user shot")
	_switch(true, 4)
	game.grace_left = 0.0
	game._damage(1000)
	_check(game.state == "defeat" and _stats() == [hp + 1, hp, 1, 4], label + "results retain telemetry")
	game.start()
	await _steps(2)
	_check(_stats() == [0, 0, 0, 0] and game.run_difficulty == mode and game.health == 100, label + "restart clears stats only")

	# Accelerate arrivals, but use normal physics for population gates.
	var cap: int = [7, 5, 9][mode]
	for i in cap + 1:
		game.spawn_timer = 0.0
		await _steps(1)
		if i == 0:
			_check(is_equal_approx(game.spawn_timer, 5.5 * game.active_map.spawn_scale * scale_factor), label + "arrival cadence")
	_check(game.bots.size() == cap, label + "opening crowd cap")

func _run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.record = ConfigFile.new()
	await _steps(2)
	for mode in 3:
		for sector in 4:
			game.record.set_value(SECTIONS[mode], game.MAPS[sector].id, 20 * mode + 10 + sector)
	for mode in 3:
		for sector in 4:
			_check(game.sector_best_score(sector, mode) == 20 * mode + 10 + sector, "isolated best")
			await _trial(mode, sector)
	print("OVERNIGHT MODES: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
