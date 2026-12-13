extends "res://tests/disk_short_settings_qa.gd"
## Opt-in Linux headless --fixed-fps 60, fresh XDG_DATA_HOME=$(mktemp -d).
## Only expected writes: disposable settings.cfg and normal engine logs.
const RECORDS := ["user://recent-runs.json","user://sprint-times-v1.json","user://reverse-sprint-times-v1.json"]

func count_nodes() -> Array:
	return [get_node_count(),root.find_children("*","CollisionObject3D",true,false).size(),int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))]

func progress() -> Array:
	return [game.elapsed,game.player.position,game.health,game.score,game.map_index,game.sprint,game.relay_stage,game.sprint_splits.duplicate(),game.sprint_ghost.live.duplicate(),game.dash_timer,game.shield_timer,game.last_sprint_attempts.duplicate(true)]

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name()!="Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile+"/") or FileAccess.file_exists("user://settings.cfg"):
		quit(2)
		return
	for path in RECORDS:
		if FileAccess.file_exists(path):
			quit(2)
			return
	var initial := count_nodes()
	root.size=Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game=load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await settle()
	game.sprint=true
	game.start()
	await settle()
	game.pad_id=2
	for i in 600:
		var diff: Vector3 = game.relay_position()-game.player.position
		game.pad_move=Vector2(diff.x,diff.z).normalized()
		game._physics_process(1.0/60)
		if game.relay_stage==1:
			break
	check(game.state=="play" and game.sprint_splits.size()==1 and game.sprint_ghost.live.size()>1,"live progress")
	var ui: Node=game.ui
	ui.root.offset_left=100
	ui.root.offset_right=-100
	ui.root.offset_top=100
	ui.root.offset_bottom=-100
	await settle()
	var start := progress()
	var baseline := []
	var body_nodes := []
	for i in 30:
		var unplug := i % 3 == 2
		if unplug:
			game._pad_connection(2,false)
		else:
			game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
			tap(JOY_BUTTON_START)
			game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
			tap(JOY_BUTTON_START)
			game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		check(game.state=="pause" and ui.page=="pause" and game.pad_id==-1 and game.pad_move==Vector2.ZERO,"clean pause "+str(i))
		game._physics_process(31.0)
		if unplug:
			game._pad_connection(2,true)
		select("Settings")
		await settle()
		if ui.page!="settings":
			check(false,"settings inaccessible")
			break
		var body: ScrollContainer=ui.settings_body
		var track := body.get_v_scroll_bar()
		check(track.visible and body.scroll_vertical==0,"fresh scroll")
		await click(track.get_global_rect().end-Vector2(track.size.x/2,24))
		check(body.scroll_vertical>0,"scroll")
		if i==0:
			body_nodes=count_nodes()
		check(count_nodes()==body_nodes,"settings node count")
		var old: bool=ui.lower_fx
		select("Lower FX")
		check(ui.lower_fx!=old,"toggle")
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		tap(JOY_BUTTON_B)
		check(ui.page=="settings","inactive back blocked")
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		game._physics_process(31.0)
		if i%2==0:
			tap(JOY_BUTTON_B)
		else:
			await click(body.get_parent().get_child(-1).get_global_rect().get_center())
		await settle()
		var cfg := ConfigFile.new()
		check(cfg.load("user://settings.cfg")==OK and cfg.get_value("display","lower_fx",old)!=old,"settings persisted")
		check(ui.page=="pause" and game.state=="pause" and progress()==start,"frozen")
		select("Resume")
		await settle()
		check(game.state=="play" and progress()==start and game.pad_id==2,"resume")
		if i==0:
			baseline=count_nodes()
		check(count_nodes()==baseline,"play node count")
		for path in RECORDS:
			check(not FileAccess.file_exists(path) and not FileAccess.file_exists(path+".tmp"),"no records")
	print("split ",game.sprint_splits," samples ",game.sprint_ghost.live.size()," play/settings ",baseline,"/",body_nodes)
	game._physics_process(1.0/60)
	check(is_equal_approx(game.elapsed,start[0]+1.0/60) and game.relay_stage==1,"time resumes once")
	game.queue_free()
	await settle()
	var final := count_nodes()
	check(initial==final,"teardown")
	print("PAUSE SETTINGS SOAK: ",checks," checks ",failures," failures; initial/final ",initial,"/",final)
	quit(1 if failures else 0)
