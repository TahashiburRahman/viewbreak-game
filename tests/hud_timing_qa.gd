extends SceneTree

var checks := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		print("FAIL ", label)

func _run() -> void:
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
	var game: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.start()
	game.spawn_timer = 90.0
	var ui: Node = game.ui
	await physics_frame
	await process_frame
	game._physics_process(0.1)
	expect(not ui.chain_frame.visible and ui.ability_text.text.contains("READY"), "fresh run")
	game._spawn_bot()
	var target: Node = game.bots[0].body
	for hit in range(game.bots[0].hp):
		game._hit_bot(target)
	ui.refresh()
	expect(ui.chain_frame.visible and ui.chain_text.text.contains("+25") and ui.chain_bar.value == 5.5, "first kill starts chain")
	game._set_scope(true)
	game._ability()
	game._physics_process(0.1)
	expect(ui.chain_frame.visible and ui.chain_bar.value < 5.5 and ui.chain_bar.value > 5.3, "chain continues in combat")
	expect(ui.ability_text.text.contains("UP") and ui.ability_bar.value > 0.9, "active shield drains")
	if game.touch_mode:
		var bg := ui.mobile_ability.get_theme_stylebox("disabled") as StyleBoxFlat
		var fg: Color = ui.mobile_ability.get_theme_color("font_disabled_color")
		expect(bg.bg_color.a == 1 and fg.a == 1 and bg.bg_color.get_luminance() < 0.15 and fg.get_luminance() > 0.8, "opaque cooldown contrast")
		expect(ui.mobile_ability.disabled and ui.mobile_charge.visible and ui.mobile_charge.mouse_filter == Control.MOUSE_FILTER_IGNORE, "locked, meter never eats taps")
		expect(ui.mobile_ability.size.x == [154, 178, 222][ui.action_size] and ui.mobile_ability.get_global_rect().encloses(ui.mobile_charge.get_global_rect()), "active countdown fits")
	for i in 132:
		game._physics_process(1.0 / 60.0)
	expect(not ui.ability_text.text.contains("UP") and ui.ability_bar.value < 0.4, "shield expires, recharging")
	game.shield_timer = 0.005
	ui.refresh()
	expect(ui.ability_text.text.contains("0.1s"), "never display 0.0s on a locked ability")
	game._physics_process(0.01)
	expect(ui.ability_text.text.contains("READY"), "ready after timer")
	if game.touch_mode:
		expect(not ui.mobile_ability.disabled and not ui.mobile_charge.visible and ui.mobile_ability.text == "Shield", "shield input restored")
	game._set_scope(false)
	game.transition = 0.0
	game._ability()
	ui.refresh()
	expect(ui.ability_text.text.contains("DASH") and ui.ability_bar.value < 0.01, "dash has separate cooldown")
	if game.touch_mode:
		for left in [false, true]:
			ui.left_handed = left
			ui._layout_touch()
			await process_frame
			for x in [-100.0, 150.0, ui.hud.size.x / 2.0, ui.hud.size.x - 150, ui.hud.size.x + 100]:
				for y in [-100.0, 0.0, 990.0]:
					ui._position_relay(Vector2(x, y))
					var rect: Rect2 = ui.relay_indicator.get_global_rect()
					expect(ui.hud.get_global_rect().encloses(rect), "arrow in safe area")
					for control: Control in [ui.mobile_ability, ui.mobile_scope, ui.pause_button, ui.chain_frame, ui.status_text.get_parent().get_parent(), ui.health_text.get_parent().get_parent()]:
						expect(not rect.intersects(control.get_global_rect()), "arrow clear of HUD")
	game.chain = 8
	ui.refresh()
	expect(ui.chain_text.text.contains("+100"), "bonus capped")
	game.chain_left = 0.001
	game._physics_process(0.01)
	expect(not ui.chain_frame.visible, "chain times out")
	print("HUD QA: %s checks, %s failures" % [checks, failed])
	quit(1 if failed else 0)
