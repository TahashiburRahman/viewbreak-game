extends "res://tests/action_keys_qa.gd"

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	var ui: Node = game.ui
	ui.relay_compass = true
	tap_key(KEY_G)
	check(not game.manual_mark.is_finite(),"menu")
	for map in 4:
		game.map_index = map
		game.start()
		await physics_frame
		ui.refresh()
		check(not game.manual_mark.is_finite(),"fresh")
		var before := [game.health,game.score,game.elapsed,game.player.position,game.overhead.position,game.run_switches,ui.goal_text.text,game.motion_lock]
		var dest: Vector3 = game.player.position + game._cursor_offset()
		edge(KEY_G)
		edge(KEY_G,true,true)
		edge(KEY_G)
		edge(KEY_G,false)
		if game.touch_mode:
			check(not game.manual_mark.is_finite(),"touch excluded")
			continue
		check(game.manual_mark.distance_to(dest) < 0.01 and ui.waypoint_tag.visible,"project cursor once")
		check(before == [game.health,game.score,game.elapsed,game.player.position,game.overhead.position,game.run_switches,ui.goal_text.text,game.motion_lock],"no side effects")
		check(ui.hud.get_global_rect().encloses(ui.waypoint_tag.get_global_rect()),"in bounds")
		game._set_scope(true)
		tap_key(KEY_G)
		ui.refresh()
		check(not ui.waypoint_tag.visible and game.manual_mark.is_finite() and game.run_shots==0,"hidden in scope")
		game._set_scope(false)
		game.pause_game()
		tap_key(KEY_G)
		check(game.manual_mark.is_finite(),"pause")
		game.resume_game()
		tap_key(KEY_G)
		check(not game.manual_mark.is_finite() and not ui.waypoint_tag.visible,"manual clear")
		game.overhead.position = Vector3(-80,32,80)
		tap_key(KEY_G)
		check(absf(game.manual_mark.x) <= 25.39 and absf(game.manual_mark.z) <= 25.39,"clamp")
		game.player.position = game.manual_mark + Vector3(0.5,0,0)
		game._physics_process(0.016)
		check(not game.manual_mark.is_finite(),"arrival")
		game.overhead.position = Vector3(0,32,0)
		tap_key(KEY_G)
		check(game.manual_mark.is_finite(),"before death")
		game.grace_left = 0
		game._damage(100)
		check(not game.manual_mark.is_finite(),"death")
		game.start()
		tap_key(KEY_G)
	print("WAYPOINT: %d checks, %d failures" % [checks,fails])
	quit(1 if fails else 0)
