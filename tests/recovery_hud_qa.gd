extends SceneTree
## godot --headless --fixed-fps 60 --path . --script tests/recovery_hud_qa.gd -- --touch-ui
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, caption: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("RECOVERY FAIL: ", caption)

func _run() -> void:
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var ui: Node = game.ui
	ui.reduce_flash = true
	ui.reduce_motion = true
	for sector in 4:
		game.map_index = sector
		game.start()
		ui.refresh()
		await process_frame
		_check(ui.health_text.text == "VITALS   100 / 100", "full health on restart")
		game.health = 30
		for item in game.pickups:
			item.delay = 8.9
		game.pickups[0].delay = 0.02
		ui.refresh()
		_check(ui.health_text.text == "LOW 30  •  MED 1s", "nearest respawn rounds up")
		_check(ui.health_text.get_theme_color("font_color") != ui.CYAN, "visible low alert")
		game._update_pickups(0.03)
		game.player.position = game.pickups[0].point + Vector3(2.2, 0, 0)
		ui.refresh()
		_check(ui.health_text.text == "LOW 30  •  MED 3m", "respawn changes seconds to distance")
		game._set_scope(true)
		ui.refresh()
		_check(ui.health_text.text == "LOW 30  •  MED 3m", "combat view keeps recovery cue")
		game._set_scope(false)
		game.player.position = game.pickups[0].point
		game._interact(true)
		ui.refresh()
		_check(game.health == 66 and ui.health_text.text == "VITALS   066 / 100", "collection restores display")
		_check(ui.health_text.get_theme_color("font_color") == ui.CYAN, "recovery clears alert")
		game.health = 22
		for stage in 3:
			game.relay_stage = stage
			game.player.position = game.relay_position() + Vector3(12.4, 0, 0)
			ui.refresh()
			await process_frame
			_check(ui.goal_text.text.contains("13m"), "current relay distance")
			_check(ui.goal_text.get_parent().get_parent().size.x <= 324, "objective panel fits")
			_check(ui.health_text.get_parent().get_parent().size.x <= 200, "vitals panel fits")
		game.relay_stage = 3
		ui.refresh()
		_check(ui.goal_text.text == "INTERCEPTOR INBOUND", "no stale relay distance")
	print("RECOVERY HUD: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
