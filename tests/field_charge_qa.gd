extends SceneTree
## Input through real buttons; real Endless circuit clear and scripted ability cooldowns.
const PATH := "user://recent-runs.json"
var checks := 0
var failed := 0
var game: Node

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func frames() -> void:
	for i in 3:
		await process_frame

func press(title: String) -> void:
	for button in game.ui.menu.find_children("*", "Button", true, false):
		if button.text != title or not button.is_visible_in_tree():
			continue
		var pos: Vector2 = button.get_global_rect().get_center()
		for down in [true, false]:
			var event: InputEvent
			if game.touch_mode:
				event = InputEventScreenTouch.new()
			else:
				event = InputEventMouseButton.new()
				event.button_index = MOUSE_BUTTON_LEFT
			event.position = pos
			event.pressed = down
			Input.parse_input_event(event)
			Input.flush_buffered_events()
			await process_frame
		await frames()
		return
	check(false, "visible " + title)

func charge() -> Button:
	return game.ui.menu.find_child("FieldCharge", true, false) as Button

func clear_circuit() -> void:
	game.relay_stage = 3
	game._spawn_bot(true)
	var boss: Dictionary = game.bots.back()
	for i in boss.hp:
		game._hit_bot(boss.body)
	game.ui.refresh()

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()
	game.set_run_format(game.ENDLESS)
	game.start()
	game.dash_timer = 1.0
	game.pause_game()
	await frames()
	check(charge().disabled and not game.can_claim_charge(), "before first clear")
	game.claim_field_charge()
	check(game.dash_timer == 1.0 and game.charge_spent_at == 0, "locked")
	await press("Resume")
	game.dash_timer = 0
	game.health = 60
	clear_circuit()
	check(game.health == 60 + game.WAVE_RECOVERY and game.waves_cleared == 1, "ordinary recovery")
	check(game.has_field_charge() and not game.can_claim_charge(), "pause required")
	game.pause_game()
	await frames()
	check(charge().disabled and charge().text.contains("held"), "ready cooldowns cannot waste charge")
	game.claim_field_charge()
	check(game.has_field_charge(), "retained")
	await press("Resume")
	game._ability()
	check(game.dash_timer == game.DASH_RECOVERY, "normal dash duration")
	game.shield_timer = 6.25
	game.claim_field_charge()
	check(game.dash_timer == game.DASH_RECOVERY and game.shield_timer == 6.25, "no passive change")
	game.pause_game()
	await frames()
	check(not charge().disabled, "action ready")
	for button in game.ui.menu.find_children("*", "Button", true, false):
		check(game.ui.root.get_global_rect().encloses(button.get_global_rect()), "button bounds " + button.text)
	if "--capture-charge" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://charge.png")
	await press("Settings")
	game.claim_field_charge()
	check(game.has_field_charge(), "not claimable behind settings")
	await press("Done")
	var saved := [game.health, game.score, game.relay_stage, game.elapsed, game.dash_left, game.shield_left, game.wave_index, game.best_score]
	await press("Use charge  /  −2s Dash & Shield")
	check(game.state == "pause" and charge().disabled and charge().text.contains("used"), "spent")
	check(is_equal_approx(game.dash_timer, 0.8) and game.shield_timer == 4.25, "two seconds")
	check(saved == [game.health, game.score, game.relay_stage, game.elapsed, game.dash_left, game.shield_left, game.wave_index, game.best_score], "side-effect isolation")
	game.claim_field_charge()
	check(game.shield_timer == 4.25, "double press blocked")
	await press("Resume")
	game.pause_game()
	await frames()
	check(not game.has_field_charge() and charge().disabled, "reopening cannot duplicate")
	await press("Resume")
	clear_circuit()
	clear_circuit()
	check(game.waves_cleared == 3 and game.has_field_charge(), "refill on later clear")
	game.dash_timer = 0.25
	game.shield_timer = 3.5
	game.pause_game()
	await frames()
	game.ui._pad_mark(charge())
	game.ui.pad_menu(JOY_BUTTON_A)
	await frames()
	check(game.dash_timer == 0 and game.shield_timer == 1.5 and not game.can_claim_charge(), "clamp and nonstacking")
	check(game.ui.pad_focus.text == "Resume", "pad focus restored")
	await press("Extract")
	check(game.state == "victory", "can still extract")
	await press("Restart")
	check(game.charge_spent_at == 0 and not game.has_field_charge(), "restart resets")
	for sprint in [false, true]:
		game.main_menu()
		game.set_run_format(game.ENDLESS if sprint else game.MISSION)
		game.sprint = sprint
		game.start()
		game.pause_game()
		await frames()
		check(charge() == null and not game.can_claim_charge(), "no practice/mission control")
	game.main_menu()
	await frames()
	print("FIELD CHARGE QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
