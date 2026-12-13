extends SceneTree
## Synthetic WASD events along actual routes. No direct edits to position, links or boss state.
var game: Node
var checks := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)

func scope(active: bool, pad: bool) -> void:
	if pad:
		var button := InputEventJoypadButton.new()
		button.device = 1
		button.button_index = JOY_BUTTON_LEFT_SHOULDER
		for down in [true, false]:
			button.pressed = down
			root.push_input(button, true)
	elif game.touch_mode:
		var touch := InputEventScreenTouch.new()
		touch.position = game.ui.mobile_scope.get_global_rect().get_center()
		for down in [true, false]:
			touch.pressed = down
			root.push_input(touch, true)
	else:
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_RIGHT
		mouse.pressed = active
		root.push_input(mouse, true)
	check(game.scoped == active, "view change")

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.sound.muted = true
	for mode in [game.MISSION, game.ENDLESS]:
		game.main_menu()
		game.set_run_format(mode)
		for pad in [false, true]:
			game.start()
			await physics_frame
			scope(true, pad)
			scope(false, pad)
			check(game.ui.notice_text.text.contains("amber relay"), "early route hint preserved")
			for live in [false, true]:
				game.start()
				game.spawn_timer = 99
				await physics_frame
				drive()
				if live:
					for i in 125:
						game._physics_process(1.0/60.0)
				check((game.interceptor_hp > 0) == live and game.relay_stage == 3, "inbound or active")
				scope(true, pad)
				scope(false, pad)
				check(not game.ui.relay_indicator.visible, "no beacon left")
				var hint: String = game.ui.notice_text.text.to_lower()
				check(hint.contains("interceptor") and not hint.contains("amber relay"), "return directs to interceptor")
	print("OBJECTIVE HINT: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)

func drive() -> void:
	for stage in 3:
		var path:PackedVector3Array=game.district.walk_path(game.player.position,game.relay_position())
		for point in path:
			for i in 90:
				var offset:Vector3=point-game.player.position
				if offset.length()<0.44 or game.relay_stage>stage or game.state!="play":
					break
				var axis:=Vector2(offset.x,offset.z).normalized()
				for code in [KEY_W,KEY_A,KEY_S,KEY_D]:
					var down:bool={KEY_W:axis.y < -0.38,KEY_A:axis.x < -0.38,KEY_S:axis.y>0.38,KEY_D:axis.x>0.38}[code]
					if down!=game.walk_keys.has(code): key(code,down)
				game._physics_process(1.0/60.0)
			if game.relay_stage>stage or game.state!="play": break
		for code in [KEY_W,KEY_A,KEY_S,KEY_D]: key(code,false)
		check(game.relay_stage>stage,"real key relay "+str(stage))
		if game.relay_stage<=stage: break

func key(code: Key, down: bool) -> void:
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=down
	root.push_input(event,true)
