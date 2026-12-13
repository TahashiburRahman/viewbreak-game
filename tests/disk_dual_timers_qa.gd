extends "res://tests/disk_touch_size_qa.gd"

func _run() -> void:
	profile = OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	var cfg := ConfigFile.new()
	cfg.set_value("display","both_timers","yes")
	for key in ["larger_text","big_notices","bold_relay"]:
		cfg.set_value("display",key,true)
	cfg.set_value("audio","readiness",true)
	check(cfg.save("user://settings.cfg")==OK,"fixture")
	await boot()
	check(not game.ui.both_timers and not game.ui.timer_strip.visible,"malformed default")
	await press("Settings")
	await press("Both timers")
	await press("Done")
	await boot()
	var ui: Node = game.ui
	check(ui.both_timers and ui.big_notices and ui.larger_text and game.sound.readiness,"upgrade")
	ui.root.offset_left = 100
	ui.root.offset_right = -100
	ui.root.offset_top = 100
	ui.root.offset_bottom = -100
	game.start()
	game.health = 5
	game.challenge = 1
	game.challenge_target = 3
	game.chain = 2
	game.chain_left = 2
	game._notice("Linked",3)
	var strip: Label = ui.timer_strip
	for left in [false,true]:
		for size in 3:
			ui.action_size = size
			ui.left_handed = left
			ui.action_opacity = 2
			ui._layout_touch()
			for scoped in [false,true]:
				game._set_scope(scoped)
				game.shield_timer = 6.81
				game.shield_left = 1.42
				game.dash_timer = 2.71
				ui.both_timers=false
				ui.refresh()
				await frames()
				var base := [ui.mobile_scope.get_global_rect(),ui.mobile_ability.get_global_rect(),ui.ability_frame.get_global_rect(),ui.ability_text.text,ui.mobile_ability.text,ui.mobile_ability.disabled,ui.mobile_charge.value,game.sound.stream]
				ui.both_timers=true
				ui.refresh()
				await frames()
				check(strip.text=="Dash 2.8s   /   Shield 6.9s" and strip.visible,"actual cooldown not shield duration")
				check(base==[ui.mobile_scope.get_global_rect(),ui.mobile_ability.get_global_rect(),ui.ability_frame.get_global_rect(),ui.ability_text.text,ui.mobile_ability.text,ui.mobile_ability.disabled,ui.mobile_charge.value,game.sound.stream],"HUD and audio unchanged")
				var rect:=strip.get_global_rect()
				check(strip.mouse_filter==Control.MOUSE_FILTER_IGNORE and rect.size==Vector2(220,28) and ui.hud.get_global_rect().encloses(rect),"safe "+str(rect))
				for item in [ui.notice_text,ui.mobile_scope,ui.mobile_ability,ui.ability_frame,ui.rematch_text,ui.chain_frame,ui.health_text]:
					check(not item.visible or not rect.intersects(item.get_global_rect()),"clear HUD")
				if not scoped:
					for x in [-100,100,245,280,800,2000]:
						ui._position_relay(Vector2(x,1400))
						check(not rect.intersects(ui.relay_indicator.get_global_rect()),"arrow clear")
				game.shield_timer=0.001
				game.shield_left=0
				game.dash_timer=0
				game.transition=0.01
				ui.refresh()
				check(strip.text.contains("Shield 0.1s") and strip.text.contains("Dash OK" if scoped else "Dash 0.1s"),"locks")
				game.shield_timer=0
				game.transition=0
				ui.refresh()
				check(strip.text=="Dash OK   /   Shield OK","ready")
	print("DUAL TIMERS: %d checks, %d failures" % [checks,failed])
	quit(1 if failed else 0)
