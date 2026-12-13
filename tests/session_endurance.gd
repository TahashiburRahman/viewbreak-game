extends SceneTree
## One main instance throughout. No forced wave, timer edits or simulated invulnerability.
## godot --headless --fixed-fps 60 --path . --script tests/session_endurance.gd -- --touch-ui
## Add --long for 120 deployments. Use a fresh XDG_DATA_HOME.
const AT := Vector2(475, 411)
var game: Node
var checks := 0
var failures := 0
var shots := 0
var total_ticks := 0
var active_ticks := 0
var holds := 0
var overhead_entries := 0
var shoulder_entries := 0
var first_entries := 0
var peak_bots := 0
var stable := {}
var last_bytes := 0
var warm_bytes := 0
var max_step := 0
var peak_bytes := 0
var current := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if ok:
		return
	failures += 1
	if failures <= 12:
		printerr("SESSION FAIL ", current, ": ", message)

func _ticks(n: int) -> void:
	for t in n:
		await physics_frame
		await process_frame

func _tap_button(caption: String) -> void:
	for button in game.ui.root.find_children("*", "Button", true, false):
		if button.text.get_slice("\n", 0) != caption or not button.is_visible_in_tree():
			continue
		var pos: Vector2 = button.get_global_rect().get_center()
		for pressed in [true, false]:
			var event := InputEventScreenTouch.new()
			event.index = 0
			event.position = pos
			event.pressed = pressed
			Input.parse_input_event(event)
			Input.flush_buffered_events()
			await process_frame
		await _ticks(3)
		return
	_check(false, "button missing: " + caption)

func _finger(index: int, pressed: bool, cancel := false) -> void:
	var event := InputEventScreenTouch.new()
	event.position = AT
	event.index = index
	event.pressed = pressed
	event.canceled = cancel
	root.push_input(event, true)

func _swipe(index: int) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = AT + Vector2(115, 0)
	event.relative = Vector2(115, 0)
	event.screen_relative = event.relative
	root.push_input(event, true)

func _neutral() -> bool:
	return game.touch_index == -1 and game.touch_axis.is_zero_approx()

func _interruption() -> void:
	_finger(4, true)
	_swipe(4)
	_finger(7, true)
	_swipe(7)
	_check(game.touch_index == 4 and game.touch_axis.x > 0.8, "second finger stole owner")
	var before: float = game.elapsed
	# simulate suppresses local high-score writes; allow the real lifecycle callback here.
	game.simulate = false
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT if current % 2 else Node.NOTIFICATION_APPLICATION_PAUSED)
	game.simulate = true
	await _ticks(4)
	_check(game.state == "pause" and game.elapsed == before and _neutral(), "lifecycle didn't relinquish input")
	await _tap_button("Resume")
	_swipe(4)
	_finger(4, false)
	_finger(7, false)
	_check(game.state == "play" and _neutral() and game.elapsed > before, "stale touch after resume")
	holds += 1

func _play(ticks: int) -> void:
	var seen := false
	for tick in ticks:
		if game.state != "play":
			break
		var start := Time.get_ticks_usec()
		if tick % 60 == 0:
			var saved := [game.player, game.player.position, game.elapsed, game.health, game.score, game.arena, game.bots.size(), game.relay_stage]
			game.ui.mobile_scope.pressed.emit()
			_check(saved == [game.player, game.player.position, game.elapsed, game.health, game.score, game.arena, game.bots.size(), game.relay_stage], "state loss on switch")
			if game.shoulder.current:
				shoulder_entries += 1
			elif game.scope.current:
				first_entries += 1
			elif game.overhead.current:
				overhead_entries += 1
			_check(game.overhead.current == (not game.scoped) and _neutral(), "camera or pointer drift")
		if game.scoped and tick % 20 == 12:
			var prior: int = game.run_shots
			_finger(2, true)
			_finger(2, false, true)
			_check(game.run_shots == prior and _neutral(), "cancelled touch fired")
			_finger(2, true)
			_finger(2, false)
			_check(game.run_shots == prior + 1, "live tap lost")
			shots += game.run_shots - prior
		await physics_frame
		await process_frame
		max_step = maxi(max_step, Time.get_ticks_usec() - start)
		total_ticks += 1
		if not game.bots.is_empty():
			active_ticks += 1
			seen = true
			peak_bots = maxi(peak_bots, game.bots.size())
		if tick % 90 == 0:
			peak_bytes = maxi(peak_bytes, OS.get_static_memory_usage())
			_check(game.player.position.is_finite() and game.bots.size() <= 6 + game.heat_level + int(game.RUN_PROFILES[game.run_difficulty].crowd), "bounds/population")
	_check(seen and game.elapsed > 4 and game.state in ["play", "defeat"], "no natural threats or invalid end state")

func _sample(slot: int) -> void:
	var snapshot := [get_node_count(), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))]
	last_bytes = OS.get_static_memory_usage()
	if stable.has(slot):
		var baseline: Array = stable[slot]
		_check(snapshot[0] == baseline[0] and snapshot[1] <= baseline[1], "retained nodes after restart: %s vs %s" % [snapshot, baseline])
		_check(snapshot[2] <= baseline[2] + 4, "resource growth: %s vs %s" % [snapshot, baseline])
	else:
		stable[slot] = snapshot
	if slot == 11:
		if warm_bytes == 0:
			warm_bytes = last_bytes
		_check(last_bytes <= warm_bytes + 4194304, "retained static memory exceeds warm sample by 4 MiB")
		print("SESSION restart=%d nodes/orphans/resources=%s static_bytes=%d" % [current + 1, snapshot, last_bytes])

func _run() -> void:
	var long_run := "--long" in OS.get_cmdline_user_args()
	var count := 120 if long_run else 24
	var ticks := 720 if long_run else 300
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	if not game.touch_mode:
		printerr("Requires -- --touch-ui")
		quit(2)
		return
	var session_id: int = game.get_instance_id()
	for i in count:
		current = i
		var slot := i % 12
		var sector := slot % 4
		var survivor := slot % 10
		root.size = Vector2i(1280 if slot % 2 else 1600, 720)
		await _ticks(3)
		seed(431 + i)
		game.rng.seed = 802 + i
		game.set_combat_view((sector + floori(slot / 4.0)) % 2)
		await _tap_button("Play")
		await _tap_button(game.Roster.CHARACTERS[survivor].name)
		await _tap_button("Choose map")
		await _tap_button(game.MAPS[sector].name)
		var mode: int = game.run_difficulty
		await _tap_button("Difficulty: " + game._difficulty_label())
		await _tap_button("Deploy")
		_check(game.state == "play" and game.map_index == sector and game.character_index == survivor and game.run_difficulty == (mode + 1) % 3, "picker → deploy")
		if failures > 0:
			break
		await _interruption()
		await _play(ticks)
		if game.state == "play":
			game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
			await _ticks(3)
		_check(game.state in ["defeat", "pause"], "restart unreachable")
		var old_arena: WeakRef = weakref(game.arena)
		var old_player: WeakRef = weakref(game.player)
		var old_kit: WeakRef = weakref(game.weapon)
		await _tap_button("Restart")
		await _ticks(4)
		_check(game.get_instance_id() == session_id and game.state == "play" and game.overhead.current and _neutral(), "did not resume in same scene")
		_check(game.score == 0 and game.health == 100 and game.run_shots == 0 and game.run_switches == 0 and game.bots.is_empty() and game.bolts.is_empty(), "stale run data")
		_check(old_arena.get_ref() == null and old_player.get_ref() == null and old_kit.get_ref() == null, "prior arena/player/kit retained")
		_sample(slot)
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await _ticks(3)
		await _tap_button("Main menu")
		_check(game.ui.page == "menu", "lost menu")
		if failures:
			break
	_check(holds == count and total_ticks >= count * 240 and first_entries > 0 and shoulder_entries > 0 and overhead_entries > 0, "incomplete session")
	print("SESSION ENDURANCE: %d interruptions, %d live steps (%d with enemies, peak %d), %d shots; overhead/first/shoulder=%d/%d/%d, max_headless_step_us=%d, peak_sampled_static_bytes=%d, cleanup_delta_bytes=%d; %d checks, %d failures" % [holds, total_ticks, active_ticks, peak_bots, shots, overhead_entries, first_entries, shoulder_entries, max_step, peak_bytes, last_bytes - warm_bytes, checks, failures])
	quit(1 if failures else 0)
