extends SceneTree
## Bounded overload fixture: bypass the normal population cap, not the AI or physics.
## godot --headless --fixed-fps 60 --path . --script tests/overnight_stress.gd
## Append -- --soak for a longer, denser run. Isolate XDG_DATA_HOME as for camera QA.

const SCENE := preload("res://scenes/main.tscn")
var checks := 0
var failures := 0
var swaps := 0
var peak_nodes := 0
var peak_memory := 0
var sample_us: Array[int] = []
var recorded := 0
var last_cleanup: Array[int] = []
var first_cleanup: Array[int] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 12:
			printerr("SWARM FAIL: ", label)

func _snapshot(game: Node) -> Array:
	return [game.player, game.player.position, game.arena, game.health, game.score,
		game.elapsed, game.relay_stage, game.bots.size(), game.bolts.size()]

func _wave(game: Node, count: int, ticks: int, sector: int) -> void:
	var grid: AStarGrid2D = game.district._navigation
	var cells: Array[Vector3] = []
	for z in range(-24, 25, 2):
		for x in range(-24, 25, 2):
			var p := Vector3(x, 0, z)
			if not grid.is_point_solid(Vector2i(x, z)) and p.distance_squared_to(game.player.position) > 9.0:
				cells.append(p)
	cells.shuffle()
	_check(cells.size() >= count, "not enough distinct walkable cells")
	if cells.size() < count:
		return
	game.spawn_timer = 3600.0
	var start_us := Time.get_ticks_usec()
	for index in count:
		game._spawn_bot()
		game.bots.back().body.position = cells[index]
	var setup_us := Time.get_ticks_usec() - start_us
	_check(game.bots.size() == count, "fixture population")
	var started: float = game.elapsed
	var local_max := 0
	for tick in ticks:
		if tick % 4 == 0:
			var before := _snapshot(game)
			game._set_scope(not game.scoped)
			swaps += 1
			_check(before == _snapshot(game), "switch lost world state")
			_check(game.scope.current if game.scoped else game.overhead.current, "wrong active camera")
		var t := Time.get_ticks_usec()
		await physics_frame
		await process_frame
		var elapsed_us := Time.get_ticks_usec() - t
		sample_us[recorded] = elapsed_us
		recorded += 1
		local_max = maxi(local_max, elapsed_us)
		_check(game.state == "play" and game.bots.size() == count, "unexpected run termination or population loss")
		_check(game.player.position.is_finite() and game.health > 0 and game.health <= 100, "invalid player")
		if tick % 10 == 0:
			peak_nodes = maxi(peak_nodes, get_node_count())
			peak_memory = maxi(peak_memory, OS.get_static_memory_usage())
	var moved := 0
	for i in game.bots.size():
		var body: CharacterBody3D = game.bots[i].body
		_check(body.is_inside_tree() and body.position.is_finite() and body.velocity.is_finite(), "invalid live enemy")
		if body.position.distance_squared_to(cells[i]) > 0.0001:
			moved += 1
	_check(moved > count / 2.0 and game.elapsed > started, "AI or clock stalled")
	game.pause_game()
	var paused := _snapshot(game)
	await physics_frame
	await process_frame
	_check(game.state == "pause" and paused == _snapshot(game), "paused swarm continued simulating")
	game.resume_game()
	var previous: WeakRef = weakref(game.arena)
	var enemy: WeakRef = weakref(game.bots.front().body)
	game.start()
	await process_frame
	await process_frame
	_check(previous.get_ref() == null and enemy.get_ref() == null, "old actors survived restart")
	_check(game.bots.is_empty() and game.bolts.is_empty() and game.sparks.is_empty()
		and game.overhead.current and game.health == 100 and game.score == 0, "dirty restart")
	print("SWARM sector=%d bots=%d moved=%d spawn_us=%d max_step_us=%d" % [sector, count, moved, setup_us, local_max])

func _run() -> void:
	var soak := "--soak" in OS.get_cmdline_user_args()
	var loops := 8 if soak else 2
	var count := 256 if soak else 128
	var ticks := 90 if soak else 30
	sample_us.resize(loops * 4 * ticks)
	var initial_nodes := get_node_count()
	var initial_orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	for spin in loops:
		for sector in 4:
			var game := SCENE.instantiate()
			root.add_child(game)
			game.simulate = true
			seed(4100 + sector + spin * 31)
			game.rng.seed = 5100 + sector + spin * 31
			game.combat_view = 0
			game.map_index = sector
			game.character_index = (spin * 4 + sector) % 10
			game.start()
			await process_frame
			await process_frame
			await _wave(game, count, ticks, sector)
			var prior: WeakRef = weakref(game)
			game.queue_free()
			for n in 3:
				await process_frame
			_check(prior.get_ref() == null and get_node_count() == initial_nodes, "scene nodes survived teardown")
			_check(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) == initial_orphans, "orphan node growth")
		last_cleanup = [get_node_count(), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), OS.get_static_memory_usage()]
		if spin == 0:
			first_cleanup = last_cleanup.duplicate()
		print("SWARM cleanup pass=%d nodes/resources/static_bytes=%s" % [spin + 1, last_cleanup])
	sample_us.resize(recorded)
	sample_us.sort()
	if not sample_us.is_empty():
		print("Headless wall time per process/physics step (not device FPS): median=%dus p95=%dus max=%dus peak_sampled_nodes=%d peak_sampled_static_bytes=%d first_to_last_cleanup_bytes=%d" %
			[sample_us[sample_us.size() >> 1], sample_us[ceili(sample_us.size() * 0.95) - 1], sample_us.back(), peak_nodes, peak_memory, last_cleanup[2] - first_cleanup[2]])
	_check(sample_us.size() == loops * 4 * ticks, "incomplete sample")
	print("OVERNIGHT STRESS: %d scenes, %d spawned, %d steps, %d switches, %d checks, %d failures" % [loops * 4, loops * 4 * count, sample_us.size(), swaps, checks, failures])
	quit(1 if failures else 0)
