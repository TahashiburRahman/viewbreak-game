extends SceneTree
## Fixtures place the courier on each relay, then speed through the boss fight.
## Uses real projectile collisions, with normal spawns and automatic ticks disabled.
## godot --headless --fixed-fps 60 --path . --script tests/endless_qa.gd
var game: Node
var checks := 0
var failures := 0
var completed := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 12:
			printerr("ENDLESS FAIL: ", what)

func _result() -> Array:
	return [game.arena, game.player, game.elapsed, game.health, game.score, game.wave_index,
		game.waves_cleared, game.run_shots, game.run_hits, game.run_kills, game.run_switches]

func _wave(sector: int, n: int) -> void:
	var label := "sector %d wave %d: " % [sector, n]
	game._set_scope(false)
	for relay in 3:
		var route_index := 2 - relay if n % 2 == 0 else relay
		_check(game.relay_position() == game.RELAY_ROUTES[sector][route_index], label + "alternating route")
		game.player.position = game.relay_position()
		game._update_dispatch(0.03)
		_check(game.relay_stage == relay + 1, label + "relay %d" % relay)
	var last_relay: Vector3 = game.player.position
	game._update_dispatch(2.2)
	var expected: int = game.INTERCEPTORS[sector].hp + mini(12, (n - 1) * 2)
	_check(game.interceptor_hp == expected and game.interceptor_max_hp == expected, label + "boss progression")
	_check(game.bots.size() == 1 and game.bots[0].boss, label + "exactly one interceptor")
	if failures:
		return
	var boss: Dictionary = game.bots[0]
	game.player.position = Vector3(0, 9, 0)
	boss.body.position = Vector3(0, 9, -5)
	await physics_frame
	await physics_frame
	game._set_scope(true)
	var prior := _result()
	for shot in expected:
		game.fire_timer = 0.0
		game._fire()
		if shot == expected - 1 and n % 2 == 1:
			# Move on top of the next wave's first relay while the shot is in flight.
			game.player.position = last_relay
		for step in 10:
			if game.bolts.is_empty():
				break
			game._update_bolts(1.0 / 60.0)
		_check(game.bolts.is_empty() and game.run_hits == prior[8] + shot + 1, label + "shot %d connects" % shot)
		if failures:
			return
	_check(game.state == "play" and game.wave_index == n + 1 and game.waves_cleared == n, label + "loop, not victory")
	_check(game.relay_stage == 0 and game.interceptor_hp == 0 and game.bots.is_empty(), label + "fresh objectives")
	_check(game.arena == prior[0] and game.player == prior[1] and game.elapsed == prior[2], label + "world continuity")
	_check(game.health == mini(100, prior[3] + 8), label + "capped repair")
	_check(game.score > prior[4] and game.run_kills == n and game.run_shots == game.run_hits, label + "cumulative results")
	_check(not game.can_extract(), label + "no live extraction")
	game.extract_run()
	_check(game.state == "play", label + "ignore unpaused request")
	_check(game.rank_index == 0, label + "unranked")
	game._set_scope(false)
	if n % 2 == 1:
		game._update_dispatch(0.03)
		_check(game.relay_stage == 0 and game.relay_requires_clear, label + "no free relay on reversal")
		game.player.position += Vector3.RIGHT * 1.5
		game._update_dispatch(0.03)
		_check(not game.relay_requires_clear and game.relay_stage == 0, label + "leave before re-entering")
	else:
		_check(not game.relay_requires_clear, label + "distant courier not locked")
	completed += 1
	await process_frame

func _run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	for sector in 4:
		game.main_menu()
		game.set_run_difficulty(sector % 3)
		game.set_run_format(1)
		game.map_index = sector
		game.start()
		game.elapsed = 12.5
		game.health = 85
		game.set_run_format(0)
		_check(game.run_format == 1 and game.wave_index == 1 and game.waves_cleared == 0, "locked Endless start")
		game.pause_game()
		_check(not game.can_extract(), "cannot leave before a clear")
		game.extract_run()
		_check(game.state == "pause", "early extraction rejected")
		game.resume_game()
		for n in range(1, 9):
			await _wave(sector, n)
			if failures:
				break
		if failures:
			break
		game.pause_game()
		_check(game.can_extract(), "earned extraction")
		var final := _result()
		await process_frame
		await process_frame
		game._click_button("Extract")
		await process_frame
		var extracted := false
		for widget in game.ui.menu.find_children("*", "Label", true, false):
			if widget.text == "Extracted":
				extracted = true
		_check(extracted, "distinct extraction debrief")
		_check(game.state == "victory" and game.ui.page == "victory" and not game.can_extract(), "debrief")
		_check(final == _result(), "extraction preserves counters")
		game.extract_run()
		game._damage(1000)
		_check(game.state == "victory" and final == _result(), "terminal extraction")
		game.start()
		_check(game.run_format == 1 and game.waves_cleared == 0 and game.wave_index == 1 and game.score == 0 and game.run_hits == 0 and game.health == 100, "retry resets Endless")
		game.main_menu()
		game.set_run_format(0)
		game.start()
		game.pause_game()
		_check(game.run_format == 0 and not game.can_extract(), "mission restores normal rules")
		await process_frame
	_check(completed == 32, "all waves completed")
	print("ENDLESS QA: %d loops, %d checks, %d failures" % [completed, checks, failures])
	quit(1 if failures else 0)
