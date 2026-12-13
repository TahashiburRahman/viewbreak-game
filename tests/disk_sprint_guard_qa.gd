extends "res://tests/disk_sprint_qa.gd"
## Never run against an existing profile. Use independent temporary Linux data roots.
func _run() -> void:
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	var reverse_path := "user://reverse-sprint-times-v1.json"
	if OS.get_name() != "Linux" or not data.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(data + "/"):
		quit(2)
		return
	for path in [PATH, reverse_path, PATH + ".tmp", reverse_path + ".tmp"]:
		if FileAccess.file_exists(path):
			quit(2)
			return
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	for reverse in [false, true]:
		var pb: RefCounted = game.reverse_records if reverse else game.sprint_records
		var other: String = PATH if reverse else reverse_path
		var path: String = pb.save_path
		var prior := FileAccess.get_sha256(other) if FileAccess.file_exists(other) else ""
		for broken in ['{"orbit":8000,"digital":', '[{"orbit":8000}]', '{"orbit":8000}' + " ".repeat(4096)]:
			var file := FileAccess.open(path, FileAccess.WRITE)
			file.store_string(broken)
			file.close()
			var digest := FileAccess.get_sha256(path)
			pb.load_times(game.MAPS)
			check(pb.times.is_empty(), "no speculative parsing")
			game.reverse_sprint = reverse
			run_time(7.125)
			check(FileAccess.get_sha256(path) == digest, "preserve unreadable PB file")
			check(pb.best("digital") == 0 and pb.feedback.contains("not saved"), "no false saved claim")
			check(not FileAccess.file_exists(path + ".tmp"), "no staging on blocked save")
		var repaired := FileAccess.open(path, FileAccess.WRITE)
		repaired.store_string('{"orbit":8000,"quarantine":"bad"}')
		repaired.close()
		pb.load_times(game.MAPS)
		run_time(6.5)
		pb.load_times(game.MAPS)
		check(pb.best("digital") == 6500 and pb.best("orbit") == 8000 and pb.best("quarantine") == 0, "valid neighbor and recording restored")
		check((FileAccess.get_sha256(other) if FileAccess.file_exists(other) else "") == prior, "other direction untouched")
	print("SPRINT GUARD: %d checks, %d failures" % [checks, failed])
	quit(1 if failed else 0)
