extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var arena_script: Script = load("res://scripts/gameplay/viewbreak_arenas.gd")
	var failures := 0
	for id in ["digital", "orbit", "quarantine", "rift"]:
		var arena: Node3D = arena_script.new(id)
		root.add_child(arena)
		var grid: AStarGrid2D = arena.get("_navigation")
		var spawns: Array = arena.get("spawn_points")
		var pickups: Array = arena.get("pickup_points")
		var marks := [Vector3(0,0,8)] + spawns + pickups
		for i in marks.size():
			var p: Vector3 = marks[i]
			var cell := Vector2i(roundi(p.x), roundi(p.z))
			if grid.is_point_solid(cell):
				printerr("blocked ", id, " ", p)
				failures += 1
			for j in range(i + 1, marks.size()):
				var q: Vector3 = marks[j]
				var target := Vector2i(roundi(q.x), roundi(q.z))
				var route := grid.get_id_path(cell, target)
				if route.is_empty():
					printerr("disconnected ", id, " ", p, " ", q)
					failures += 1
		print(id, ": ", arena.get_child_count(), " root nodes; ", spawns.size(), " spawns + ", pickups.size(), " pickups; checked ", marks.size() * (marks.size()-1) / 2, " pair routes")
		root.remove_child(arena)
		arena.queue_free()
	quit(failures)
