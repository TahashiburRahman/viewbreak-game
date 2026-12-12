extends CenterContainer

# A self-contained reaction game. No dispatch state, score or save calls.
const DURATION := 20.0
const ORDER := [0, 1, 2, 5, 4, 3]
const AMBER := Color("#ffbc62")
const MINT := Color("#62dad2")
const LINE := Color("#3d606e")
var ui: CanvasLayer
var ports: Array[Button] = []
var clock: Label
var coach: Label
var stats: Label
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
	coach = ui._label("Select the amber port marked LIVE before it moves. Try to catch 12.", 21)
	stack.add_child(coach)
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
	var hint: Label = ui._label("Practice only   /   Results stay on this screen.", 16, ui.MUTED)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(hint)
	launch = ui._button("Start sweep", _start, true)
	row.add_child(launch)
	_paint()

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
	if running:
		return
	running = true
	remaining = DURATION
	position_index = 0
	caught = 0
	misses = 0
	escaped = 0
	streak = 0
	best = 0
	beat = 1.6
	launch.hide()
	coach.text = "Follow the LIVE port clockwise. A catch moves the signal immediately."
	_paint()

func _advance() -> void:
	position_index = (position_index + 1) % ORDER.size()
	beat += maxf(0.78, 1.6 - 0.09 * streak)

func _select(index: int) -> void:
	if not running or suspended or unfocused:
		return
	if ORDER[position_index] == index:
		caught += 1
		streak += 1
		best = maxi(best, streak)
		beat = 0.0
		_advance()
		coach.text = "Goal reached. Keep your streak going!" if caught >= 12 else "Caught! Follow the signal clockwise."
	else:
		misses += 1
		streak = 0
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
		coach.text = "Goal reached! Try to beat your best streak." if caught >= 12 else "Try again for 12. Follow the top row right, then the bottom row left."
		launch.text = "Replay sweep"
		launch.show()
		_paint()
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

func _paint() -> void:
	_clock()
	var rate := "%d%%" % roundi(100.0 * caught / (caught + misses)) if caught + misses > 0 else "—"
	stats.text = "Caught %d / 12      •      Accuracy %s      •      Best streak %d      •      Slipped past %d" % [caught, rate, best, escaped]
	for i in ports.size():
		var pad := ports[i]
		var active: bool = running and ORDER[position_index] == i
		pad.disabled = not running
		pad.text = "%02d   /   LIVE" % (i + 1) if active else "%02d" % (i + 1)
		var ink: Color = ui.INK if active else ui.WHITE
		pad.add_theme_color_override("font_color", ink)
		pad.add_theme_color_override("font_hover_color", ink)
		pad.add_theme_color_override("font_pressed_color", ink)
		pad.add_theme_stylebox_override("normal", ui._style(AMBER if active else ui.PANEL, AMBER if active else LINE, 2))
		pad.add_theme_stylebox_override("hover", ui._style(AMBER if active else ui.PANEL, ui.WHITE, 3))
		pad.add_theme_stylebox_override("pressed", ui._style(AMBER if active else ui.PANEL, MINT, 3))
		pad.add_theme_stylebox_override("disabled", ui._style(ui.PANEL, LINE))
