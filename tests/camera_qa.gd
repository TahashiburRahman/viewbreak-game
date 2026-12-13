extends SceneTree

const Roster = preload("res://scripts/characters/roster.gd")

var passes := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(value: bool, label: String) -> void:
	print("PASS " if value else "FAIL ", label)
	if value:
		passes += 1
	else:
		failures += 1

func _run() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	var game := scene.instantiate()
	root.add_child(game)
	var saved_before := FileAccess.get_file_as_bytes("user://settings.cfg")
	var had_file := FileAccess.file_exists("user://settings.cfg")
	_check(game.combat_view == 0, "fresh settings use first person")
	game.start()
	game.spawn_timer = 60.0
	await physics_frame
	await physics_frame
	game.toggle_mobile_scope()
	_check(game.scoped and game.scope.current and game.weapon.visible and not game.avatar.visible, "first-person combat hides body and renders arms")
	var origin: Vector3 = game.player.position + Vector3.UP * 1.54
	game._fire()
	var first_origin: Vector3 = game.bolts.back().node.position
	var first_velocity: Vector3 = game.bolts.back().velocity
	_check(first_origin.is_equal_approx(origin), "first-person bolt starts from simulation eye")
	game.touch_index = 7
	game.touch_axis = Vector2(0.9, 0)
	var aim_yaw: float = game.yaw
	var aim_pitch: float = game.pitch
	game.set_combat_view(1)
	_check(game.touch_index == -1 and game.touch_axis.is_zero_approx(), "switch clears old touch ownership and drag")
	_check(is_equal_approx(game.yaw, aim_yaw) and is_equal_approx(game.pitch, aim_pitch), "switch holds yaw and pitch")
	_check(game.scoped and game.shoulder.current and game.avatar.visible and not game.weapon.visible, "third person renders body without duplicate first-person arms")
	_check(game.shoulder.position.distance_to(origin) > 2.0, "third person uses visible over-shoulder offset")
	game.fire_timer = 0
	game._fire()
	_check(game.bolts.back().node.position.is_equal_approx(first_origin) and game.bolts.back().velocity.is_equal_approx(first_velocity), "third-person bolt matches first-person origin and velocity")
	_check(game.ui.reticle.aim_screen.is_finite(), "third-person reticle projects the same combat ray")
	var original_aim: Vector3 = game.aim_point
	var aim_direction: Vector3 = -game.scope.basis.z
	game.aim_point = origin + aim_direction * 0.70
	_check(game._shoulder_avatar_covers_aim(), "point-blank reticle overlap triggers camera guard")
	for distance in [3.0, 6.0]:
		game.aim_point = origin + aim_direction * distance
		_check(not game._shoulder_avatar_covers_aim(), "shoulder clear envelope at %sm with HUD gap" % distance)
	game.aim_point = original_aim
	# Confirm the all-survivor visual kit points down local -Z when aiming,
	# while the shot-origin equality above is independent of the kit geometry.
	for index in Roster.CHARACTERS.size():
		var model := Roster.character(index)
		game.add_child(model)
		var arm := model.get_node("Body/ArmR") as Node3D
		var grip := arm.get_node("Grip") as Node3D
		for animation in ["aim", "fire"]:
			Models.animate(model, animation, 0.0, 0.5)
			var hand: Vector3 = model.to_local(grip.global_position) - model.to_local(arm.global_position)
			var forward: Vector3 = model.global_basis.inverse() * -grip.global_basis.z.normalized()
			_check(hand.z < -0.30 and forward.z < -0.96 and absf(forward.y) < 0.09, "survivor %02d %s reaches and points forward" % [index + 1, animation])
		model.free()
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.0, 2.8, 0.22)
	collision.shape = shape
	wall.add_child(collision)
	game.add_child(wall)
	wall.position = game.player.position + Vector3(0, 1.38, 0.86)
	await physics_frame
	await physics_frame
	_check(game.combat_view == 1 and not game.shoulder_clear and game.scope.current and not game.avatar.visible, "near wall falls back without changing saved preference")
	wall.queue_free()
	await physics_frame
	await physics_frame
	_check(game.shoulder_clear and game.shoulder.current, "clearing wall restores chosen shoulder view")
	game.pause_game()
	_check(game.state == "pause" and not game.scoped and game.touch_index == -1, "pause safely resets active combat input")
	game.ui._open_settings("pause")
	var setting: OptionButton
	for node in game.ui.menu.find_children("*", "OptionButton", true, false):
		if node.get_item_text(0) == "First person":
			setting = node
			break
	_check(setting != null and setting.selected == 1 and setting.get_item_text(1) == "Third person", "pause settings expose both camera options")
	game.ui._save_settings()
	var persisted := ConfigFile.new()
	_check(persisted.load("user://settings.cfg") == OK and persisted.get_value("camera", "combat") == 1, "camera preference persists to disk")
	var reboot := scene.instantiate()
	root.add_child(reboot)
	_check(reboot.combat_view == 1, "reopen game loads third-person preference")
	if had_file:
		var original := FileAccess.open("user://settings.cfg", FileAccess.WRITE)
		original.store_buffer(saved_before)
	else:
		DirAccess.remove_absolute("user://settings.cfg")
	print("CAMERA QA: ", passes, " pass, ", failures, " fail")
	quit(0 if failures == 0 else 1)
