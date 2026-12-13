extends SceneTree
## XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script tests/disk_settings_qa.gd
## Repeat with a new root and -- --touch-ui. Writes only to an empty temporary profile.
const PATH := "user://settings.cfg"
var checks := 0
var failures := 0
var game: Node

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _boot() -> void:
	if is_instance_valid(game):
		game.free()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	_check(is_instance_valid(game.ui.hud) and game.ui.page == "menu", "boot to menu with HUD")

func _run() -> void:
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not data.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(data + "/") or FileAccess.file_exists(PATH):
		printerr("Use a fresh XDG_DATA_HOME under /tmp; refusing to touch an existing save.")
		quit(2)
		return
	_boot()
	_check(not FileAccess.file_exists(PATH), "startup does not write settings")
	var original := ConfigFile.new()
	original.set_value("camera", "combat", [])
	original.set_value("mouse", "look", NAN)
	original.set_value("mouse", "move", INF)
	original.set_value("mouse", "dead_zone", -INF)
	original.set_value("touch", "left_handed", "true")
	original.set_value("story", "enabled", 0)
	original.set_value("display", "graphics", {})
	original.set_value("display", "resolution", 2.0)
	original.set_value("display", "fullscreen", Vector2.ONE)
	original.set_value("display", "reduce_flash", true)
	_check(original.save(PATH) == OK, "write mixed fixture")
	_boot()
	_check(game.combat_view == 0 and game.ui.resolution_index == 1, "invalid selectors use defaults")
	_check(game.ui.graphics == (0 if game.touch_mode else 1), "platform graphics fallback")
	_check(not game.ui.left_handed and not game.ui.full and game.ui.story_on, "malformed flags ignored")
	_check(game.ui.reduce_flash, "valid adjacent field preserved")
	_check(game.look_sensitivity == 1.0 and game.move_sensitivity == 1.0 and is_equal_approx(game.dead_zone, 0.7), "non-finite settings rejected")
	game.ui._save_settings()
	_check(not game.ui._save_warning_active, "normal save succeeded")
	_boot()
	_check(game.ui.reduce_flash and game.combat_view == 0, "corrected values persist")
	original.set_value("camera", "combat", 123)
	original.set_value("mouse", "look", "2.2")
	original.set_value("mouse", "move", -70)
	original.set_value("mouse", "dead_zone", 8.75)
	original.set_value("touch", "left_handed", true)
	original.set_value("story", "enabled", false)
	original.set_value("display", "graphics", 0)
	original.set_value("display", "resolution", -3)
	original.set_value("display", "fullscreen", false)
	_check(original.save(PATH) == OK, "write bounds fixture")
	_boot()
	_check(game.look_sensitivity == 1.0 and game.move_sensitivity == 0.4 and game.dead_zone == 2.0, "reject string, clamp finite numbers")
	_check(game.combat_view == 1 and game.ui.resolution_index == 0 and game.ui.graphics == 0, "clamped list choices")
	game.look_sensitivity = 1.75
	game.ui._save_settings()
	_boot()
	_check(game.ui.left_handed and not game.ui.story_on and game.ui.reduce_flash, "valid flags round-trip")
	_check(game.combat_view == 1 and game.look_sensitivity == 1.75, "valid user camera and sensitivity round-trip")
	game.start()
	_check(game.state == "play" and game.ui.page == "play", "play remains reachable")
	print("DISK SETTINGS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
