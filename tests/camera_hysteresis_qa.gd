extends SceneTree
var failures := 0
var checks := 0
var game: Node

func _initialize() -> void:
	call_deferred("_run")

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func step() -> void:
	await physics_frame
	await physics_frame

func _run() -> void:
	root.size = Vector2i(1600,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.map_index = 3
	game.start()
	game.spawn_timer = 90.0
	game._spawn_bot()
	var bot: Dictionary = game.bots[0]
	var rim: Node3D = bot.overhead_rim
	expect(rim != null and rim.visible, "Signal Fault guardian rim visible overhead")
	var player_pos: Vector3 = game.player.position
	bot.body.position = player_pos + Vector3(0,0,-1.8)
	await step()
	game.set_combat_view(1)
	game.toggle_mobile_scope()
	expect(game.scope.current and game.close_camera_latched and not game.shoulder_wall_cover and "CLOSE VIEW" in game.combat_view_label(), "actual close enemy triggers close view, not wall label")
	expect(not rim.visible, "rim hidden in first-person fallback")
	var eye: Vector3 = player_pos + Vector3.UP * 1.54
	game._fire()
	var original: Dictionary = game.bolts.back()
	expect(original.node.position.is_equal_approx(eye), "close view keeps shot from gameplay eye")
	# Repeated movement around the old 2.45 m cutoff. Reset safe time by returning
	# before the hold expires, including when the projection momentarily clears.
	for frame in range(240):
		bot.body.position = player_pos + Vector3(0,0,-(2.30 if frame % 6 == 0 else 2.76))
		await step()
		game._update_aim_camera(1.0 / 60.0)
		expect(game.scope.current and not game.shoulder_wall_cover and game.close_camera_latched, "threshold crossing does not flap")
	# Open for fewer than 9 ticks should remain latched; then clear consistently.
	bot.body.position = player_pos + Vector3(0,0,-5.8)
	await step()
	for i in range(8):
		game._update_aim_camera(1.0 / 60.0)
		expect(game.scope.current, "open for less than 0.14 s retains close view")
	game._update_aim_camera(1.0 / 60.0)
	expect(game.shoulder.current and not game.close_camera_latched and game.combat_view_label() == "THIRD PERSON", "stable open target returns to shoulder")
	expect(not rim.visible, "rim hidden in true third person")
	game.fire_timer = 0
	game._fire()
	expect(game.bolts.back().node.position.is_equal_approx(eye) and game.bolts.back().velocity.is_equal_approx(original.velocity), "same firing origin and velocity after recovery")
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.4, 3.0, 0.25)
	collision.shape = shape
	wall.add_child(collision)
	game.add_child(wall)
	wall.position = player_pos + Vector3(0,1.5,0.9)
	await step()
	game._update_aim_camera(0.0)
	expect(game.scope.current and game.shoulder_wall_cover and "COVER" in game.combat_view_label(), "physical wall falls back immediately, even without tick")
	wall.queue_free()
	await step()
	game._update_aim_camera(0.0)
	expect(game.shoulder.current and not game.shoulder_wall_cover, "wall removal immediately returns to shoulder when not latched")
	game.toggle_mobile_scope()
	expect(game.overhead.current and rim.visible and not game.close_camera_latched, "overhead restores rim and resets close latch")
	print("CAMERA HYSTERESIS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
