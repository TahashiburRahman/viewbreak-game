extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _expect(result: bool, label: String) -> void:
	checks += 1
	failures += 0 if result else 1
	print("PASS " if result else "FAIL ", label)

func _run() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	var game := scene.instantiate()
	root.add_child(game)
	game.simulate = true
	for sector in range(4):
		game.map_index = sector
		game.start()
		game.spawn_timer = 90.0
		game.player.position = Vector3(0, 9, 0)
		game._spawn_bot()
		var agent: Dictionary = game.bots[0]
		var bot: CharacterBody3D = agent.body
		bot.position = Vector3(0, 9, -5.0)
		agent.attack = 90.0
		await physics_frame
		await physics_frame
		var y := float(agent.aim_height) + 9.0
		var zone := bot.get_node("CombatHitZones") as Area3D
		var name: String = game.active_map.kind
		var center_hit: Dictionary = game._ray(Vector3(0, y, 0), Vector3(0, y, -10), 1 | game.HURTBOX_LAYER)
		_expect(center_hit.get("collider") == zone, name + " core hit volume on center")
		var wide_miss: Dictionary = game._ray(Vector3(1.32, y, 0), Vector3(1.32, y, -10), 1 | game.HURTBOX_LAYER)
		_expect(wide_miss.is_empty(), name + " broad scenery/gap is not a hit")
		_expect(bot.collision_layer == 4 and bot.get_child(0).shape.radius <= 0.43, name + " original navigation footprint")
		if sector == 0:
			var below: Dictionary = game._ray(Vector3(0, 9.23, 0), Vector3(0, 9.23, -10), 1 | game.HURTBOX_LAYER)
			_expect(below.is_empty(), "robot chassis undercarriage gap is not a false hit")
		game.set_combat_view(1 if sector % 2 else 0)
		game.toggle_mobile_scope()
		_expect(game.aim_lock, name + " selected combat camera locks visible body")
		var hp: int = agent.hp
		game._fire()
		for frame in range(11):
			await physics_frame
		_expect(hp > int(agent.hp), name + " real gameplay bolt reduces HP in chosen camera")
	print("FACTION QA: ", checks, " checks, ", failures, " fail")
	quit(0 if failures == 0 else 1)
