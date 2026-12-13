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

func patch() -> Button:
	return game.ui.menu.find_child("FieldPatch", true, false) as Button

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	await frames()
	game.set_run_format(game.ENDLESS)
	game.start()
	game.health = 73
	game.pause_game()
	await frames()
	game.patch_field_charge()
	check(patch().disabled and game.health == 73 and game.charge_spent_at == 0, "locked first circuit")
	await press("Resume")
	game.health = 92
	clear_circuit()
	game.pause_game()
	await frames()
	check(patch().disabled and patch().text.contains("Full HP"), "full health disabled")
	game.patch_field_charge()
	check(game.health == 100 and game.has_field_charge(), "no waste at cap")
	await press("Resume")
	game._damage(4)
	game.patch_field_charge()
	check(game.health == 96 and game.has_field_charge(), "no automatic use")
	game.shield_timer = 4.0
	game.dash_timer = 1.0
	game.pause_game()
	await frames()
	check(not charge().disabled and not patch().disabled and patch().text.contains("+4 HP"), "both offered, honest capped amount")
	check(not charge().get_global_rect().intersects(patch().get_global_rect()), "independent targets")
	for button in game.ui.menu.find_children("*", "Button", true, false):
		check(game.ui.root.get_global_rect().encloses(button.get_global_rect()), "safe: " + button.text)
	if "--capture-patch" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://patch.png")
	await press("Settings")
	game.patch_field_charge()
	check(game.has_field_charge() and game.health == 96, "settings block")
	await press("Done")
	var before := [game.score, game.elapsed, game.shield_timer, game.dash_timer, game.waves_cleared, game.best_score]
	await press("Patch up  /  +4 HP")
	check(game.health == 100 and patch().disabled and charge().disabled and not game.has_field_charge(), "patch spends shared charge")
	game.claim_field_charge()
	game.patch_field_charge()
	check(before == [game.score, game.elapsed, game.shield_timer, game.dash_timer, game.waves_cleared, game.best_score], "no points, time, cooldown or double use")
	await press("Resume")
	game.health = 52
	clear_circuit()
	game.pause_game()
	await frames()
	check(game.health == 60 and game.can_patch_charge(), "ordinary recovery remains separate")
	game.ui._pad_mark(patch())
	game.ui.pad_menu(JOY_BUTTON_A)
	await frames()
	check(game.health == 68 and game.ui.pad_focus.text == "Resume", "pad patch restores focus")
	game.patch_field_charge()
	check(game.health == 68 and not game.can_claim_charge(), "cannot claim twice")
	await press("Resume")
	clear_circuit()
	game.pause_game()
	await frames()
	game.claim_field_charge()
	game.patch_field_charge()
	check(game.health == 76 and not game.can_patch_charge(), "cooldown branch excludes patch")
	for sprint in [false, true]:
		game.main_menu()
		game.set_run_format(game.ENDLESS if sprint else game.MISSION)
		game.sprint = sprint
		game.start()
		game.health = 70
		game.waves_cleared = 1
		game.pause_game()
		await frames()
		game.patch_field_charge()
		check(patch() == null and not game.can_patch_charge() and game.health == 70, "no mission/sprint benefit")
	print("FIELD PATCH: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
