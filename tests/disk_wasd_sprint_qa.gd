extends SceneTree
## Drive actual key events along map-provided waypoints. No teleport or human timing.
## Run only on a clean temporary XDG_DATA_HOME under /tmp (Linux).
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
	for i in 5:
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

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	if OS.get_name() != "Linux" or not data.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(data + "/") or FileAccess.file_exists(PATH) or FileAccess.file_exists(PATH + ".tmp") or FileAccess.file_exists(game.RECORD_PATH) or FileAccess.file_exists("user://settings.cfg") or FileAccess.file_exists("user://sprint-times-v1.json") or FileAccess.file_exists("user://sprint-times-v1.json.tmp"):
		printerr("Use a fresh /tmp profile.")
		game.free()
		quit(2)
		return
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	await press("Settings")
	await press("Ring")
	await press("Ink: Classic")
	await press("Ink: Aqua")
	await press("Done")
	check(game.ui.reticle_ink==2,"saved lime")
	var saved:Dictionary={}
	for sector in 4:
		game.main_menu()
		game.map_index=sector
		await frames()
		await press("Play")
		await press("Choose map")
		await press("Sprint • 30s")
		check(game.sprint and game.state=="play","entered sprint")
		await physics_frame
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
		print("WASD ",game.active_map.id," ",game.elapsed," ",game.relay_stage," ",game.state)
		if game.state!="victory":
			check(false, "Sprint did not complete")
			continue
		var id:String=game.active_map.id
		saved[id]=game.sprint_records.best(id)
		check(saved[id]>0 and saved[id]<30000,"PB")
		await frames()
		await press("Sector select")
		await press("Deploy")
		game._physics_process(0.1)
		check(not game.sprint and game.run_format==game.MISSION,"ordinary mission")
		if game.touch_mode: await hud(game.ui.mobile_scope)
		else: game._test_mouse(MOUSE_BUTTON_RIGHT,true)
		check(game.scoped and game.ui.reticle.ink==2 and game.ui.reticle.preset==2,"live ring lime")
		if game.touch_mode: await hud(game.ui.mobile_scope)
		else: game._test_mouse(MOUSE_BUTTON_RIGHT,false)
		check(game.transition>0 and not game.ui.ability_text.text.contains("READY"),"not yet")
		game._physics_process(0.071)
		check(game.ui.ability_text.text.contains("READY"),"unlocked")
		if game.touch_mode: await hud(game.ui.mobile_ability)
		else: game._test_mouse(MOUSE_BUTTON_MIDDLE,true)
		check(game.dash_left>0,"dash activated")
	game.free()
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	check(game.ui.reticle_ink==2 and game.ui.reticle_style==2,"persisted ink")
	for id in saved: check(game.sprint_records.best(id)==saved[id],"PB reloaded")
	check(not FileAccess.file_exists(PATH) and not FileAccess.file_exists(game.RECORD_PATH),"clean")
	print("V11 MIX ",checks," checks ",failed," failures")
	quit(1 if failed else 0)

func key(code:Key,down:bool):
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=down
	root.push_input(event,true)

func hud(button:Button):
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=button.get_global_rect().get_center()
		e.pressed=down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await process_frame
	await frames()
