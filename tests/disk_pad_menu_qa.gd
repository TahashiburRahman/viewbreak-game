extends SceneTree
## Synthetic controller navigation. Run with a fresh Linux XDG_DATA_HOME under /tmp.
var game: Node
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func edge(key: int, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 2
	event.button_index = key
	event.pressed = down
	root.push_input(event, true)

func tap(key: int) -> void:
	edge(key, true)
	edge(key, false)

func select(text: String) -> void:
	for i in 48:
		var item: Control = game.ui.pad_focus
		if item is BaseButton and item.text.contains(text):
			check(item.is_visible_in_tree() and not item.disabled, text + " reachable")
			tap(JOY_BUTTON_A)
			return
		tap(JOY_BUTTON_DPAD_DOWN)
	check(false, "not found: " + text)

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_name() != "Linux" or not profile.begins_with("/tmp/") or not OS.get_user_data_dir().simplify_path().begins_with(profile + "/") or FileAccess.file_exists("user://settings.cfg"):
		printerr("Use fresh /tmp test profile.")
		quit(2)
		return
	root.size = Vector2i(1600,720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	for i in 4:
		await process_frame
	check(game.ui.pad_focus == null, "no pointer focus change")
	tap(JOY_BUTTON_DPAD_DOWN)
	check(game.ui.pad_focus.text == "Play" and game.ui.pad_guidance.text.contains("D-pad"), "focus and help")
	edge(JOY_BUTTON_A, true)
	edge(JOY_BUTTON_A, true)
	edge(JOY_BUTTON_A, false)
	check(game.ui.page == "characters" and not game.ui.menu.find_child("RelayDrill", true, false), "no phantom confirmation")
	select("drill")
	var drill: Node = game.ui.menu.find_child("RelayDrill", true, false)
	check(drill != null and game.ui.pad_focus == drill.course_button, "modal owns focus through route selector")
	tap(JOY_BUTTON_A)
	check(drill != null and drill.course == 1 and game.ui.pad_focus == drill.course_button, "pad cycles practice route without leaving modal")
	tap(JOY_BUTTON_B)
	await process_frame
	check(game.ui.page == "characters" and game.ui.pad_focus.text.contains("drill"), "modal back")
	tap(JOY_BUTTON_DPAD_DOWN)
	tap(JOY_BUTTON_DPAD_RIGHT)
	tap(JOY_BUTTON_A)
	check(game.character_index == 1, "select second survivor")
	select("Choose map")
	check(game.ui.page == "maps", "open maps")
	tap(JOY_BUTTON_B)
	check(game.ui.page == "characters", "back to picker")
	tap(JOY_BUTTON_B)
	select("Recent runs")
	check(game.ui.page == "history", "history")
	tap(JOY_BUTTON_B)
	select("Settings")
	# Settings may have header switches before the camera selector.
	for i in game.ui._pad_controls().size():
		if game.ui.pad_focus is OptionButton and game.ui.pad_focus.get_item_text(0) == "First person":
			break
		tap(JOY_BUTTON_DPAD_DOWN)
	check(game.ui.pad_focus is OptionButton and game.ui.pad_focus.get_item_text(0) == "First person", "camera option reachable")
	tap(JOY_BUTTON_DPAD_RIGHT)
	check(game.combat_view == 1, "camera change")
	tap(JOY_BUTTON_DPAD_DOWN)
	tap(JOY_BUTTON_DPAD_RIGHT)
	check(is_equal_approx(game.look_sensitivity, 1.05), "slider adjusted")
	select("Steady")
	select("Invert Y")
	check(game.invert_y and game.look_response == 1, "radio and checkbox")
	tap(JOY_BUTTON_B)
	var cfg := ConfigFile.new()
	check(game.ui.page == "menu" and cfg.load("user://settings.cfg") == OK and cfg.get_value("camera", "invert_y", false), "settings saved and returned")
	select("Play")
	select("Choose map")
	select("Deploy")
	await create_timer(0.4).timeout
	check(game.state == "play" and game.ui.pad_focus == null and game.dash_left == 0, "no confirm leakage to gameplay")
	tap(JOY_BUTTON_START)
	check(game.state == "pause" and game.ui.pad_focus.text == "Resume", "pause default")
	select("Settings")
	tap(JOY_BUTTON_B)
	check(game.ui.page == "pause", "back from settings to pause")
	edge(JOY_BUTTON_A, true)
	edge(JOY_BUTTON_A, true)
	edge(JOY_BUTTON_A, false)
	check(game.state == "play" and game.dash_left == 0, "held resume does not dash")
	tap(JOY_BUTTON_A)
	check(game.dash_left > 0, "fresh press dashes")
	tap(JOY_BUTTON_START)
	var mouse := InputEventMouseMotion.new()
	mouse.screen_relative = Vector2(8, 4)
	root.push_input(mouse, true)
	check(game.ui.pad_focus == null, "pointer handoff")
	print("PAD MENU QA: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
