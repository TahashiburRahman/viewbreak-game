extends SceneTree
## Use only a fresh XDG_DATA_HOME under /tmp on Linux.
const PATH := "user://sprint-times-v1.json"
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

func run_time(seconds: float) -> void:
	game.sprint = true
	game.start()
	game.elapsed = seconds
	if seconds >= 30.0:
		game._physics_process(0.01)
	else:
		for i in 3:
			game.player.position = game.relay_position()
			game._update_dispatch(0.016)
	check(game.state == ("victory" if seconds < 30 else "defeat"), "outcome")

func _run() -> void:
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not data.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(data + "/") or FileAccess.file_exists(PATH) or FileAccess.file_exists(PATH + ".tmp"):
		printerr("Use a fresh /tmp profile.")
		quit(2)
		return
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	var times: RefCounted = game.sprint_records
	for sector in 4:
		game.map_index = sector
		var id: String = game.MAPS[sector].id
		check(times.best(id) == 0, "new sector")
		run_time(30.0)
		check(times.best(id) == 0, "timeout never sets record")
		run_time(14.001)
		check(times.best(id) == 14001 and times.previous == 0 and times.medal(times.result) == "Bronze", "first")
		run_time(14.0)
		check(times.previous == 14001 and times.medal(times.result) == "Silver" and times.feedback.contains("0.001s faster"), "silver boundary")
		run_time(8.001)
		check(times.medal(times.result) == "Silver" and times.goal(id).contains("8s"), "silver goal")
		run_time(8.0)
		check(times.medal(times.result) == "Gold" and times.best(id) == 8000, "gold boundary")
		run_time(7.999 - sector * 0.1)
		await frames()
		var frame := game.ui.menu.find_child("SprintSummary",true,false) as Control
		check(frame != null and game.ui.root.get_global_rect().encloses(frame.get_global_rect()), "safe summary")
		if sector == 0 and "--capture-medals" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://medals.png")
		var pb := 7999 - sector * 100
		var digest := FileAccess.get_sha256(PATH)
		run_time(pb / 1000.0)
		check(times.feedback.contains("Tied"), "tie")
		run_time(18.0)
		check(times.feedback.contains("behind"), "slower")
		run_time(30.0)
		check(times.previous == pb and times.best(id) == pb, "timeout after best")
		game.simulate = true
		run_time(3.0)
		game.simulate = false
		check(FileAccess.get_sha256(PATH) == digest and times.best(id) == pb, "no unnecessary writes")
		game.main_menu("maps")
		await frames()
		check(game.ui.menu.get_child(0).overview.text.contains(times.display(pb)), "map readback")
		game.main_menu()
		await frames()
	times.load_times(game.MAPS)
	for sector in 4:
		check(times.best(game.MAPS[sector].id) == 7999 - sector * 100, "independent persisted values")
	check(not FileAccess.file_exists(game.RECORD_PATH) and not FileAccess.file_exists("user://recent-runs.json"), "no cross writes")
	for content in ["{", "[]", " ".repeat(4097), '{"digital":-1,"rift":30000,"orbit":2.5,"quarantine":true}', '{"digital":8901,"rift":[],"unknown":8}']:
		var f := FileAccess.open(PATH, FileAccess.WRITE)
		f.store_string(content)
		f.close()
		times.load_times(game.MAPS)
		check(times.times.size() == (1 if content.contains("8901") else 0), "corrupt data")
	print("SPRINT PB QA: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
