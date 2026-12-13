extends SceneTree
## Stresses the shipped Godot scene with active bots, actual input events and cameras.
## Fixture positions the first threat; runs normal physics, movement, and damage afterward.

var game: Node
var checks := 0
var failures := 0
var switches := 0
var genuine_third := 0
var active_ticks := 0
var point := Vector2(410, 490)

func _initialize() -> void:
	call_deferred("_run")

func expect(ready: bool, label: String) -> void:
	checks += 1
	if not ready:
		failures += 1
		print("FAIL ", label)

func frames(count: int) -> void:
	for n in count:
		await physics_frame
		await process_frame
		if game.state == "play" and not game.bots.is_empty():
			active_ticks += 1

func finger(pressed: bool, index: int, pos: Vector2, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pos
	event.pressed = pressed
	event.canceled = canceled
	event.index = index
	root.push_input(event, true)

func swipe(index: int, displacement: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = point + displacement
	event.relative = displacement
	event.screen_relative = displacement
	root.push_input(event, true)

func run_state() -> Array:
	return [game.player, game.player.position, game.arena, game.health, game.score,
		game.elapsed, game.relay_stage, game.bots.size()]

func expect_same(before: Array, label: String) -> void:
	expect(before == run_state(), label + " shares live player, arena, HP, score, time, relay and threats")
	expect(game.touch_index == -1 and game.touch_axis.is_zero_approx(), label + " clears pointer ownership")

func _open_threat() -> bool:
	game.spawn_timer = 8.0
	game._spawn_bot()
	var bot: Dictionary = game.bots[-1]
	bot.attack = 1.2
	var eye: Vector3 = game.player.position + Vector3.UP * 1.54
	for step in [Vector3(0,0,-6), Vector3(1.0,0,-6), Vector3(-2,0,-6), Vector3(0,0,6)]:
		var pos: Vector3 = game.player.position + step
		if game._ray(eye, pos + Vector3.UP, 1).is_empty():
			bot.body.position = pos
			return true
	return false

func pick_click(button: Button) -> void:
	var pos := button.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.position = pos
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame

func _run() -> void:
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	await frames(2)
	expect(game.touch_mode, "synthetic touch enabled")
	for sector in 4:
		game.map_index = sector
		game.character_index = sector * 3
		game.rng.seed = 20004 + sector * 101
		game.set_combat_view(0)
		game.start()
		await frames(2)
		expect(_open_threat(), "sector %s starts with open threat" % sector)
		await frames(2)
		expect(not game.bots.is_empty() and game.overhead.current, "normal session started")
		# Seed a non-zero score to catch an in-place reset; actual hits may add more.
		game.score = 125 + sector * 25
		var hit_during_switches := false
		var seen_third := false
		for i in 24:
			if game.state != "play" or game.health < 35:
				hit_during_switches = hit_during_switches or game.health < 100
				game.start()
				game.score = 125 + sector * 25
				await frames(2)
				_open_threat()
				await frames(2)
			if game.bots.is_empty():
				_open_threat()
				await frames(2)
			game.set_combat_view(0)
			finger(true, 5, point)
			swipe(5, Vector2(65, 0))
			expect(game.touch_index == 5 and game.touch_axis.x > 0.0, "overhead drag is real input")
			var state := run_state()
			game.ui.mobile_scope.pressed.emit()
			switches += 1
			expect_same(state, "overhead → first person")
			expect(game.scoped and game.scope.current and not game.avatar.visible and game.weapon.visible, "first-person body/kit state")
			var old_bolts: int = game.bolts.size()
			finger(false, 5, point)
			expect(game.bolts.size() == old_bolts, "orphaned overhead release does not fire")
			await frames(6)
			var old_yaw: float = game.yaw
			finger(true, 6, point)
			swipe(6, Vector2(35, 7))
			expect(game.touch_index == 6 and not is_equal_approx(old_yaw, game.yaw), "scope swipe changes aim")
			var cancel_bolts: int = game.bolts.size()
			var cancel_timer: float = game.fire_timer
			finger(false, 6, point + Vector2(35, 7), true)
			expect(game.touch_index == -1 and game.bolts.size() == cancel_bolts and game.fire_timer == cancel_timer, "canceled scope swipe does not fire")
			# Restore initial facing to exercise open third-person capture and fallback.
			game.yaw = old_yaw
			game.pitch = 0.0
			state = run_state()
			game.set_combat_view(1)
			switches += 1
			expect_same(state, "first → third person")
			expect(game.scoped and game.overhead.current == false, "modes never detach from combat")
			if game.shoulder.current:
				genuine_third += 1
				seen_third = true
				expect(game.avatar.visible and not game.weapon.visible, "third-person uses real model, no duplicate kit")
			else:
				expect(game.scope.current and not game.avatar.visible, "valid near-target or geometry fallback to first person")
			if i % 4 == 0:
				await frames(2)
				var prior: float = game.fire_timer
				finger(true, 7, point)
				finger(false, 7, point)
				expect(game.fire_timer > prior, "valid combat tap fires")
			finger(true, 9, point)
			state = run_state()
			game.ui.mobile_scope.pressed.emit()
			switches += 1
			expect_same(state, "third person → overhead")
			expect(game.overhead.current and not game.scoped and game.avatar.visible, "return to overhead active")
			finger(false, 9, point, true)
			await frames(8)
			hit_during_switches = hit_during_switches or game.health < 100
		expect(seen_third, "sector %s gets genuine third person" % sector)
		expect(hit_during_switches, "sector %s received real enemy damage during switch run" % sector)
		# Open ground → actual third-person → real in-arena collision → recovery.
		game.bots.clear()
		game.start()
		game.spawn_timer = 90.0
		await frames(3)
		game.set_combat_view(1)
		await pick_click(game.ui.mobile_scope)
		expect(game.scoped and game.shoulder.current, "open shoulder via actual touch button")
		var wall := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(3.3, 3.0, 0.25)
		collision.shape = shape
		wall.add_child(collision)
		game.arena.add_child(wall)
		wall.position = game.player.position + game.scope.basis.z * 0.9 + Vector3.UP * 1.4
		await frames(3)
		expect(game.scoped and game.combat_view == 1 and game.scope.current and not game.shoulder_clear, "physical wall triggers first-person fallback")
		wall.queue_free()
		await frames(3)
		expect(game.scoped and game.shoulder.current, "removing wall restores shoulder")
		finger(true, 6, point)
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		var stopped: float = game.elapsed
		await frames(4)
		expect(game.state == "pause" and game.overhead.current and game.touch_index == -1 and game.elapsed == stopped, "Back/pause clears touch, restores overhead, stops time")
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await frames(4)
		expect(game.state == "play" and game.elapsed > stopped and not game.scoped, "Back resumes same run in overhead")
		await pick_click(game.ui.mobile_scope)
		await frames(6)
		game.grace_left = 0.0
		game.shield_left = 0.0
		game._damage(1000)
		await frames(2)
		expect(game.state == "defeat" and game.overhead.current and game.touch_index == -1, "defeat during combat returns overhead and clears pointer")
		for button in game.ui.root.find_children("*", "Button", true, false):
			if button.is_visible_in_tree() and button.text == "Restart":
				await pick_click(button)
				break
		await frames(4)
		expect(game.state == "play" and game.health == 100 and game.score == 0 and game.bots.is_empty() and game.bolts.is_empty() and game.overhead.current, "actual restart button clears run with overhead restored")
	print("VIEW SWITCH STRESS: %d switches, %d genuine shoulder entries, %d live-threat ticks, %d checks, %d failures" % [switches, genuine_third, active_ticks, checks, failures])
	quit(1 if failures else 0)
