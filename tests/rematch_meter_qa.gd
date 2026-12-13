extends "res://tests/rematch_qa.gd"

func _run() -> void:
	root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	game.set_physics_process(false)
	var ui: Node = game.ui
	var meter: Label = ui.rematch_text
	ui.root.offset_left = 96
	ui.root.offset_right = -96
	ui.root.offset_top = 42
	ui.root.offset_bottom = -42
	for format in [game.MISSION, game.ENDLESS]:
		game.main_menu()
		game.set_run_format(format)
		game.start()
		ui.refresh()
		check(not meter.visible, "standard run has no extra HUD")
		for kind in 3:
			game.score = 9999999
			game._damage(100)
			game.take_challenge(kind)
			ui.refresh()
			check(meter.text.contains(["RELAYS","TAKEDOWNS","POINTS"][kind]) and meter.text.contains("0 / "), "fresh goal")
			game.health = 12
			game._notice("Relay linked", 3)
			for active in [false, true]:
				game.chain = 3 if active else 0
				game.chain_left = 4 if active else 0
				game.relay_stage = 2 if active else 1
				game.run_kills = 4 if active else 2
				game.score = 10000010 if active else 9999999
				ui.refresh()
				await settle()
				check(meter.is_visible_in_tree() and meter.text.begins_with("MET" if active else "GOAL"), "completion")
				check(meter.text.ends_with("%d / %d" % [game.challenge_progress(),game.challenge_target]), "uncapped progress")
				check(ui.health_text.text.begins_with("LOW") and ui.notice_text.text == "Relay linked", "alerts unchanged")
				check(ui.root.get_global_rect().encloses(meter.get_global_rect()) and meter.mouse_filter == Control.MOUSE_FILTER_IGNORE, "safe bounds")
				for item in [ui.health_text.get_parent().get_parent(),ui.chain_frame,ui.goal_text.get_parent().get_parent(),ui.notice_text,ui.mobile_scope,ui.mobile_ability]:
					if item.visible:
						check(not meter.get_global_rect().intersects(item.get_global_rect()), "clear HUD")
				for x in range(-20, 320, 10):
					ui._position_relay(Vector2(x, 140))
					check(not meter.get_global_rect().intersects(ui.relay_indicator.get_global_rect()), "clear arrow")
	game.main_menu()
	game.sprint = true
	game.start()
	ui.refresh()
	check(ui.location_text.text.contains("SPRINT") and not meter.visible, "Sprint clean")
	print("REMATCH METER: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
