extends SceneTree
## Linux only: XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script tests/disk_records_qa.gd
## Exercise real saves. Refuse a non-isolated profile or any existing save.
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not data.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(data + "/") or FileAccess.file_exists(game.RECORD_PATH):
		printerr("Use a fresh XDG_DATA_HOME under /tmp; refusing to touch an existing save.")
		game.free()
		quit(2)
		return
	root.add_child(game)
	game.set_physics_process(false)
	for mode in 3:
		for sector in 4:
			game.main_menu()
			game.set_run_difficulty(mode)
			game.map_index = sector
			game.start()
			_check(game.previous_run_best == 0, "fresh score slot")
			game._spawn_bot()
			var bot: Dictionary = game.bots.front()
			bot.hp = 1
			game.score = 100 * (4 * mode + sector)
			game._hit_bot(bot.body)
			game._damage(1000)
			_check(game.state == "defeat", "terminal state")
			game.record = ConfigFile.new()
			_check(game.record.load(game.RECORD_PATH) == OK, "reload record after defeat")
	for mode in 3:
		for sector in 4:
			var expected := 100 * (4 * mode + sector + 1)
			_check(game.sector_best_score(sector, mode) == expected, "isolated score %d/%d" % [mode, sector])
	game.start()
	game._damage(1000)
	game.record = ConfigFile.new()
	_check(game.record.load(game.RECORD_PATH) == OK and game.sector_best_score(3, 2) == 1200, "lower result preserves best")
	for invalid in [[], {}, true, 42.0, "420", -20, Vector2.ZERO]:
		game.record.set_value("scores", game.MAPS[0].id, invalid)
		_check(game.record.save(game.RECORD_PATH) == OK, "malformed fixture save")
		game.record = ConfigFile.new()
		_check(game.record.load(game.RECORD_PATH) == OK, "malformed fixture reload")
		_check(game.sector_best_score(0, 0) == 0, "reject invalid best %s" % str(invalid))
		_check(game.sector_best_score(0, 1) == 500, "retain valid adjacent mode")
	print("DISK RECORDS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
