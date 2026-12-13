extends SceneTree
## Use real heal, cooldown and restart paths. No user profile writes.
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	for sector in range(4):
		game.map_index = sector
		game.start()
		await physics_frame
		await physics_frame
		for item in game.pickups:
			var point: Vector3 = item.point
			var sign: Dictionary = game.district._station_signs[point]
			var rail: Material = sign.rail.material_override
			var lamp: Material = sign.lamp.material_override
			game.player.position = point
			game.health = 100
			game._interact(true)
			check(sign.upright.visible and item.node.visible and item.delay == 0, "full health keeps the plus")
			game.health = 42
			game._interact(true)
			check(game.health == 78 and item.delay == 14 and not item.node.visible, "real heal and cooldown")
			check(not sign.upright.visible and sign.bar.visible, "spent item shows minus")
			check(sign.rail.material_override != rail and sign.lamp.material_override != lamp, "dim rim and lamp")
			for other in game.pickups:
				if other.point != point:
					var neighbor: Dictionary = game.district._station_signs[other.point]
					check(neighbor.upright.visible and neighbor.rail.material_override == rail, "neighbor stays active")
			game._update_pickups(13.9)
			check(not sign.upright.visible and not item.node.visible, "no early recharge")
			game._update_pickups(0.11)
			check(sign.upright.visible and item.node.visible and sign.rail.material_override == rail and sign.lamp.material_override == lamp, "recharged")
		var first: Dictionary = game.pickups[0]
		game.player.position = first.point
		game.health = 1
		game._interact(true)
		var prior: Node = game.district
		game.start()
		await physics_frame
		check(prior == game.district and game.district._station_signs[first.point].upright.visible, "same-map restart resets sign")
	print("Station signals: ", checks, " checks; ", failures, " failures")
	quit(0 if failures == 0 else 1)
