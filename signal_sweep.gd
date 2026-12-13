extends CenterContainer

# A self-contained reaction game. No dispatch state, score or save calls.
const DURATION := 20.0
const PRECISION := 3
const ROSE := Color("#ff93ab")
const PACES := [
	{"name":"Steady", "window":2.30, "floor":1.40, "ramp":0.08, "goal":8},
	{"name":"Standard", "window":1.60, "floor":0.78, "ramp":0.09, "goal":12},
	{"name":"Quick", "window":1.05, "floor":0.48, "ramp":0.06, "goal":18},
	{"name":"Precision", "window":1.90, "floor":1.00, "ramp":0.08, "goal":10},
]
var decoy_hits := 0
var pace := 1
var goal := 12
var pace_choices: Array[Button] = []
var pace_readout: Label
const ORDER := [0, 1, 2, 5, 4, 3]
const AMBER := Color("#ffbc62")
const MINT := Color("#62dad2")
const LINE := Color("#3d606e")
var ui: CanvasLayer
var ports: Array[Button] = []
var clock: Label
var coach: Label
var stats: Label
var comparison: Label
# Board lifetime only. Zero catches is a valid baseline, not "unplayed".
var last_catches := {}
var prior := -1
var finished_pace := -1
var meter: ProgressBar
var launch: Button
var running := false
var remaining := DURATION
var beat := 0.0
var position_index := 0
var caught := 0
var misses := 0
var escaped := 0
var streak := 0
var best := 0
var suspended := false
var unfocused := false
var skip_delta := false

func setup(interface: CanvasLayer) -> void:
	name = "SignalSweep"
	ui = interface
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := PanelContainer.new()
	frame.custom_minimum_size.x = 852
	frame.add_theme_stylebox_override("panel", ui._style(ui.INK, LINE, 2))
	add_child(frame)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 14)
	frame.add_child(stack)
	var header := HBoxContainer.new()
	stack.add_child(header)
	var title: Label = ui._label("Signal sweep", 34)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	clock = ui._label("", 25, MINT)
	header.add_child(clock)
	meter = ui._progress(DURATION, MINT)
	meter.step = 0.0
	stack.add_child(meter)
	coach = ui._label("Select the amber port marked LIVE before it moves.", 21)
	stack.add_child(coach)
	var selector := HBoxContainer.new()
	selector.add_theme_constant_override("separation", 12)
	stack.add_child(selector)
	pace_readout = ui._label("", 18, MINT)
	pace_readout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pace_readout.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	selector.add_child(pace_readout)
	var group := ButtonGroup.new()
	for index in PACES.size():
		var choice: Button = ui._button(PACES[index].name, _choose_pace.bind(index))
		choice.custom_minimum_size.x = 120
		if index == PRECISION:
			choice.tooltip_text = "P: select Precision   /   Enter: start   /   1–6: catch LIVE"
		choice.toggle_mode = true
		choice.button_group = group
		choice.add_theme_color_override("font_hover_pressed_color", ui.INK)
		selector.add_child(choice)
		pace_choices.append(choice)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	stack.add_child(grid)
	for i in 6:
		var port: Button = ui._button("", _select.bind(i))
		port.custom_minimum_size = Vector2(200, 102)
		port.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		port.add_theme_font_size_override("font_size", 23)
		port.add_theme_color_override("font_disabled_color", ui.MUTED)
		grid.add_child(port)
		ports.append(port)
	stats = ui._label("", 18, MINT)
	stack.add_child(stats)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	stack.add_child(row)
	row.add_child(ui._button("Back", _leave))
	comparison = ui._label("", 17, ui.MUTED)
	comparison.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comparison.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	comparison.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(comparison)
	launch = ui._button("Start sweep", _start, true)
	row.add_child(launch)
	_choose_pace(1)

func _choose_pace(index: int) -> void:
	if running or suspended or unfocused or index < 0 or index >= PACES.size():
		return
	pace = index
	pace_choices[pace].button_pressed = true
	if remaining > 0.0:
		goal = PACES[pace].goal
		coach.text = _precision_hint() if pace == PRECISION else "Select the amber port marked LIVE before it moves."
	else:
		# Preserve the completed run's denominator when choosing a new goal.
		coach.text = "Last sweep: %s   /   %d of %d caught. Replay to try again." % [PACES[finished_pace].name, caught, goal]
	_paint()

func _precision_hint() -> String:
	var hint := "Catch LIVE. Avoid × DECOY: one miss, streak lost."
	if not ui.game.touch_mode:
		hint += "   /   Keys 1–6" if running else "   /   Enter starts, 1–6 select"
	return hint

func _decoy_port() -> int:
	# Alternate clean and decoy windows on both catches and clock advances.
	if running and pace == PRECISION and position_index % 2 == 1:
		return ORDER[(position_index + 2) % ORDER.size()]
	return -1

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return
	if suspended or unfocused or ui.page != "sweep":
		return
	if not running and event.keycode == KEY_P:
		_choose_pace(PRECISION)
	elif pace == PRECISION and not running and event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		_start()
	elif pace == PRECISION and running and event.keycode >= KEY_1 and event.keycode <= KEY_6:
		_select(event.keycode - KEY_1)
	else:
		return
	get_viewport().set_input_as_handled()

func _window() -> float:
	var profile: Dictionary = PACES[pace]
	return maxf(profile.floor, profile.window - profile.ramp * streak)

func _leave() -> void:
	ui.show_page("controls")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT: unfocused = true
		NOTIFICATION_APPLICATION_FOCUS_IN: unfocused = false
		NOTIFICATION_APPLICATION_PAUSED: suspended = true
		NOTIFICATION_APPLICATION_RESUMED: suspended = false
		_: return
	skip_delta = true

func _start() -> void:
	if running or suspended or unfocused:
		return
	prior = last_catches.get(pace, -1)
	running = true
	remaining = DURATION
	position_index = 0
	caught = 0
	misses = 0
	decoy_hits = 0
	escaped = 0
	streak = 0
	best = 0
	goal = PACES[pace].goal
	beat = _window()
	launch.hide()
	coach.text = _precision_hint() if pace == PRECISION else "Follow the LIVE port clockwise. A catch moves the signal immediately."
	_paint()

func _advance() -> void:
	position_index = (position_index + 1) % ORDER.size()
	beat += _window()

func _select(index: int) -> void:
	if not running or suspended or unfocused:
		return
	if ORDER[position_index] == index:
		caught += 1
		streak += 1
		best = maxi(best, streak)
		beat = 0.0
		_advance()
		coach.text = "Goal reached. Keep your streak going!" if caught >= goal else "Caught! Follow the signal clockwise."
	else:
		misses += 1
		streak = 0
		if index == _decoy_port():
			decoy_hits += 1
			coach.text = "Decoy! Streak reset. Catch the amber LIVE port."
		else:
			coach.text = "Watch for LIVE on port %02d. The signal stays there until it moves." % (ORDER[position_index] + 1)
	_paint()

func _process(delta: float) -> void:
	if not running or suspended or unfocused:
		return
	if skip_delta:
		skip_delta = false
		return
	remaining = maxf(0, remaining - delta)
	if remaining <= 0.000001:
		remaining = 0
		running = false
		finished_pace = pace
		last_catches[pace] = caught
		coach.text = "Goal reached! Try to beat your best streak." if caught >= goal else "Try again for %d. Follow the top row right, then the bottom row left." % goal
		launch.text = "Replay sweep"
		launch.show()
		_paint()
		# The timer disables all ports outside pad_menu's focus repair.
		# Leave Back and pointer-only sessions alone.
		if ports.has(ui.pad_focus):
			ui._pad_mark(launch)
		return
	beat -= delta
	if beat <= 0:
		while beat <= 0:
			escaped += 1
			streak = 0
			_advance()
		coach.text = "The signal moved. Select LIVE on port %02d." % (ORDER[position_index] + 1)
		_paint()
	else:
		_clock()

func _clock() -> void:
	clock.text = "%.1fs" % (ceilf(remaining * 10.0) / 10.0)
	meter.value = remaining

func _compare() -> void:
	var title: String = PACES[pace].name
	var showing_round := running or pace == finished_pace
	var previous: int = prior if showing_round else last_catches.get(pace, -1)
	if previous < 0:
		comparison.text = "%s   /   First round this session" % title if showing_round else "Practice only   /   No %s round yet" % title
	elif not showing_round:
		comparison.text = "%s   /   Last round: %d catches" % [title, previous]
	else:
		var change := caught - previous
		var delta_text := "Tied" if change == 0 else "%+d" % change
		comparison.text = "%s   /   Previous: %d   /   %s" % [title, previous, delta_text]
	comparison.add_theme_color_override("font_color", MINT if previous >= 0 else ui.MUTED)

func _paint() -> void:
	_compare()
	_clock()
	for choice in pace_choices:
		choice.disabled = running
	var profile: Dictionary = PACES[pace]
	var label: String = "Next" if remaining == 0.0 else profile.name
	pace_readout.text = "%s: %d   /   %.2f s %s" % [label, profile.goal, _window() if running else profile.window, "next" if running else "to start"]
	var rate := "%d%%" % roundi(100.0 * caught / (caught + misses)) if caught + misses > 0 else "—"
	stats.text = "Caught %d / %d      •      Accuracy %s      •      Best streak %d      •      Slipped past %d" % [caught, goal, rate, best, escaped]
	if (finished_pace if remaining == 0 else pace) == PRECISION:
		stats.text = "Caught %d / %d    •    Accuracy %s    •    Streak best %d    •    Decoys hit %d    •    Slipped %d" % [caught, goal, rate, best, decoy_hits, escaped]
	var decoy := _decoy_port()
	for i in ports.size():
		var pad := ports[i]
		var active: bool = running and ORDER[position_index] == i
		pad.disabled = not running
		pad.text = "%02d   /   LIVE" % (i + 1) if active else "%02d" % (i + 1)
		if i == decoy:
			pad.text = "%02d   ×   DECOY" % (i + 1)
		var face: Color = ROSE if i == decoy else (AMBER if active else ui.PANEL)
		var ink: Color = ui.INK if active or i == decoy else ui.WHITE
		pad.add_theme_color_override("font_color", ink)
		pad.add_theme_color_override("font_hover_color", ink)
		pad.add_theme_color_override("font_pressed_color", ink)
		pad.add_theme_stylebox_override("normal", ui._style(face, face if active or i == decoy else LINE, 2))
		pad.add_theme_stylebox_override("hover", ui._style(face, ui.WHITE, 3))
		pad.add_theme_stylebox_override("pressed", ui._style(face, MINT, 3))
		pad.add_theme_stylebox_override("disabled", ui._style(ui.PANEL, LINE))
