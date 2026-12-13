extends SceneTree
var checks := 0
var failures := 0
var game: Node

func _initialize() -> void:
	call_deferred("_run")

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func step(ticks: int) -> void:
	for tick in range(ticks):
		game._physics_process(1.0 / 60.0)

func _run() -> void:
	root.size = Vector2i(1600,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	for view in range(2):
		game.start()
		game.spawn_timer = 120
		await physics_frame
		await physics_frame
		game.set_combat_view(view)
		game.toggle_mobile_scope()
		step(60)
		expect(game.scope.current if view == 0 else game.shoulder.current, "requested camera is genuinely current")
		var torso := game.avatar.get_node("Body") as Node3D
		var arm := game.avatar.get_node("Body/ArmL") as Node3D
		var draw_arm := game.avatar.get_node("Body/ArmR") as Node3D
		var baseline_torso: float = torso.rotation.x
		var baseline_arm: float = arm.rotation.z
		var base_aim: float = draw_arm.rotation.x
		var baseline_kit: Vector3 = game.weapon.position
		var eye: Vector3 = game.player.position + Vector3.UP * 1.54
		var camera_basis: Basis = game.scope.basis
		game.ui.reduce_flash = true
		game._fire()
		var bolt: Dictionary = game.bolts[-1]
		expect(bolt.node.position.is_equal_approx(eye) and bolt.velocity.is_equal_approx(-camera_basis.z * 55), "shot uses unchanged gameplay origin and speed")
		expect(is_equal_approx(game.fire_timer, 0.2), "fires with original 0.2s cooldown")
		expect(game.sparks.is_empty(), "reduced flash omits muzzle burst")
		game._fire()
		expect(game.bolts.size() == 1, "repeat inside cooldown does not fire")
		step(2)
		expect(game.weapon.position.z > baseline_kit.z + 0.045 and game.weapon.rotation.x > 0.04, "first-person kit visibly kicks back and tilts")
		expect(draw_arm.rotation.x > base_aim + 0.045 and torso.rotation.x > baseline_torso + 0.012, "third-person hand and torso recoil")
		expect(game.scope.basis.is_equal_approx(camera_basis), "recoil never shakes the aim view")
		step(28)
		expect(game.fire_timer == 0.0 and game.weapon.position.is_equal_approx(baseline_kit) and game.weapon.rotation.is_zero_approx(), "first-person visual and cooldown recover")
		expect(absf(draw_arm.rotation.x - base_aim) < 0.006, "third-person hand returns to aim")
		game._ability()
		expect(is_equal_approx(game.shield_left, 2.1) and is_equal_approx(game.shield_timer, 7.0), "shield retains active duration and cooldown")
		game._damage(12)
		expect(game.health == 100, "active shield still prevents damage")
		step(18)
		expect(game.weapon.position.x < baseline_kit.x - 0.11 and game.weapon.position.y < baseline_kit.y - 0.06, "first-person brace tucks weapon")
		expect(arm.rotation.z > baseline_arm + 0.31 and torso.rotation.x < baseline_torso - 0.09, "third-person forearm and torso visibly brace")
		var shade := game.shield.material_override as StandardMaterial3D
		expect(shade.albedo_color.a < 0.14, "shield visual respects reduce flash")
		game._fire()
		expect(game.fire_timer > 0 and game.shield_left > 0, "shield still permits firing")
		step(140)
		expect(game.shield_left == 0.0 and game.shield_timer > 0, "shield expires without shortening cooldown")
		expect(game.weapon.position.is_equal_approx(baseline_kit) and absf(arm.rotation.z - baseline_arm) < 0.006, "both versions recover from brace")
		game.grace_left = 0
		game._damage(12)
		expect(game.health == 88, "original damage applies after shield expiration")
		game.ui.reduce_flash = false
	print("COMBAT POSE QA: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
