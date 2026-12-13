extends SceneTree
## Rendered regression: several picker changes can arrive before the next draw.
## Run with godot --path . --script tests/selection_burst_qa.gd -- --touch-ui
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _settle() -> void:
	for _i in 3:
		await process_frame

func _check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		printerr("FAIL ", message)

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Rendered display required for GL texture counters")
		quit(2)
		return
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	await _settle()
	for width in [1280, 1600]:
		root.size = Vector2i(width, 720)
		game.ui.show_page("maps")
		await _settle()
		var menu: Node = game.ui.menu.get_child(0)
		game.set_run_format(0)
		game.set_run_difficulty(0)
		menu._update_difficulty()
		for label in ["Standard", "Scout", "Surge"]:
			var rect: Rect2 = menu.difficulty_button.get_global_rect()
			_check(menu.get_global_rect().encloses(rect), "difficulty button in bounds")
			_check(rect.end.x <= menu.difficulty_hint.get_global_rect().position.x, "no overlap")
			_check(menu.difficulty_button.text == "Difficulty: " + label, "correct mode")
			if label != "Standard":
				_check(menu.difficulty_hint.text.contains("No ranks") and menu.dispatch_hint.text.begins_with(label), "separate unranked score")
			game._click_button("Difficulty: " + label)
			await _settle()
		_check(game.run_difficulty == 0, "difficulty wraps to Standard")
		var chosen: int = game.map_index
		game._click_button("Format: Mission")
		await _settle()
		_check(game.run_format == 1 and menu.format_button.text == "Format: Endless", "switch to Endless")
		for mode in ["Standard", "Scout", "Surge"]:
			_check(menu.format_button.get_global_rect().end.x <= menu.difficulty_button.get_global_rect().position.x, "format button clear of difficulty")
			_check(menu.dispatch_hint.text.contains("extract") and menu.difficulty_hint.text.contains("No ranks"), "explain Endless")
			_check(menu.dispatch_hint.size.x >= 420, "room for Endless instructions")
			game._click_button("Difficulty: " + mode)
			await _settle()
		game._click_button("Format: Endless")
		await _settle()
		_check(game.run_format == 0 and game.map_index == chosen and not menu.dispatch_hint.text.contains("extract"), "return to Mission without losing map")
		for button in menu.find_children("*", "Button", true, false):
			_check(menu.get_global_rect().encloses(button.get_global_rect()), "all actions in bounds")
		game.ui.show_page("menu")
		await _settle()
	var warm_textures := 0
	var warm_nodes := 0
	for cycle in 5:
		for page in ["characters", "maps"]:
			game.ui.show_page(page)
			await _settle()
			var picker: Node = game.ui.menu.get_child(0)
			var first: Node = picker.exhibit
			for index in [1, 0, 3, 2, 3, 0, 1]:
				picker._choose(index)
			_check(picker.exhibit == first, "same-frame burst must not allocate a new stage")
			await _settle()
			_check(is_instance_valid(picker.exhibit) and picker.exhibit != first, "draw latest preview")
			if page == "maps":
				_check(picker.exhibit.get_child(1).arena_id == game.MAPS[1].id, "last map selected")
			else:
				_check(picker.figure.get_meta("idle_pose") == game.Roster.IDLE_POSES[1], "last courier selected")
			# Leave mid-burst without ever drawing the pending stages.
			for index in [3, 0, 3, 1, 2, 1, 0]:
				picker._choose(index)
			game.ui.show_page("menu")
			await _settle()
		var textures := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)
		print("Selection burst ", cycle, " textures=", textures, " nodes=", get_node_count())
		if cycle == 1:
			warm_textures = textures
			warm_nodes = get_node_count()
		elif cycle > 1:
			_check(textures <= warm_textures + 1048576, "no repeated preview texture growth")
			_check(get_node_count() == warm_nodes, "no retained stages")
	print("Rendered selection burst: ", failures, " failures")
	quit(1 if failures else 0)
