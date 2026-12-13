extends "res://tests/disk_history_qa.gd"
## Opt in: run twice on the same empty Linux temporary profile. Append
## -- --verify-cold to the second command; keep any --touch-ui/--wide switches.
const CFG := "user://settings.cfg"
const MARK := "aspect-v24-synthetic"
const KEYS := {
	"touch": ["action_size","action_opacity","left_handed"],
	"audio": ["level","muted","readiness","brief_ready","relay_chime","long_cues"],
	"gamepad": ["speed","zone"],
	"display": ["graphics","resolution","reticle","reticle_ink","larger_text","lower_fx","bold_relay","relay_compass","big_notices","reduce_flash","reduce_motion","fullscreen"],
	"camera": ["combat","response","invert_y"],
	"mouse": ["move","look","dead_zone"],
	"story": ["enabled"]
}

func boot_fixture() -> void:
	if is_instance_valid(game):
		game.queue_free()
		await frames()
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await frames()
	check(game.ui.page == "menu" and game.ui.hud != null, "menu and HUD")

func valid_bounds() -> void:
	var ui: Node = game.ui
	check(ui.action_size in [0,1,2] and ui.action_opacity in range(ui.ACTION_ALPHA.size()),"touch")
	check(ui.reticle_style in [0,1,2] and ui.reticle_ink in [0,1,2], "reticle")
	check(game.sound.level in [0,1,2] and game.combat_view in [0,1], "sound and view")
	check(ui.resolution_index in range(ui.dimensions.size()) and ui.graphics in [0,1],"display")
	check(game.look_response in range(game.LOOK_GAINS.size()),"response")
	check(game.pad_speed in range(game.PAD_SPEEDS.size()) and game.pad_zone in range(game.PAD_ZONES.size()), "gamepad")
	check(game.look_sensitivity >= 0.2 and game.look_sensitivity <= 2.5,"look")
	check(game.move_sensitivity >= 0.4 and game.move_sensitivity <= 2.5,"move")
	check(game.dead_zone >= 0.2 and game.dead_zone <= 2.0,"dead zone")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var cold := args.has("--verify-cold")
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not data.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(data + "/") or FileAccess.file_exists(CFG) != cold:
		quit(2)
		return
	root.size = Vector2i(1600,720) if args.has("--wide") else Vector2i(1280,720)
	if cold:
		var saved := ConfigFile.new()
		if saved.load(CFG) != OK or saved.get_value("future","fixture","") != MARK:
			quit(2)
			return
		var before := FileAccess.get_sha256(CFG)
		await boot_fixture()
		valid_bounds()
		check(game.ui.larger_text and game.ui.lower_fx and game.ui.left_handed,"cold preferences")
		check(FileAccess.get_sha256(CFG)==before, "cold read only")
		game.start()
		await frames()
		check(game.state=="play","play")
		game.pause_game()
		await frames()
		await press("Settings")
		check(game.ui.page=="settings","settings from pause")
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await frames()
		await press("Resume")
		check(game.state=="play" and game.ui.lower_fx and game.ui.larger_text, "back resumes")
	else:
		var values := ["1", "", [], {"enabled":true}, Vector2.ONE, PackedInt32Array([2]), NAN, INF, -INF, 1.9, -1e18, 1e18, -9999999999, 9999999999, 0, 1, true, false]
		for value in values:
			var seed := ConfigFile.new()
			for section in KEYS:
				for key in KEYS[section]:
					seed.set_value(section,key,value)
			seed.set_value("future","fixture",MARK)
			check(seed.save(CFG)==OK,"seed")
			var original := FileAccess.get_sha256(CFG)
			await boot_fixture()
			valid_bounds()
			if not value is int:
				check(game.ui.action_size==1 and game.pad_speed==1 and game.pad_zone==1 and game.combat_view==0,"selector defaults")
			if not value is bool:
				check(not game.ui.lower_fx and not game.ui.larger_text and not game.ui.left_handed and game.sound.relay_chime,"flag defaults")
			await press("Settings")
			check(game.ui.page=="settings","settings opens")
			check(FileAccess.get_sha256(CFG)==original,"no speculative write")
			if value is bool and not value:
				await press("Larger text")
				await press("Lower FX")
				if game.touch_mode:
					await press("Action buttons on left")
				else:
					game.ui.left_handed = true
			await press("Done")
			check(game.ui.page=="menu","saved")
			var saved := ConfigFile.new()
			check(saved.load(CFG)==OK and saved.get_value("future","fixture","")==MARK,"unknown fields retained")
	print("SETTINGS FUZZ cold=",cold," checks=",checks," failures=",failed)
	quit(1 if failed else 0)
