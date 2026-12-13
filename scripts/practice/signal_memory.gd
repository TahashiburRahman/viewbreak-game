extends CenterContainer

# Practice is intentionally independent from dispatch RNG, saves and simulation.
enum Phase { READY, WATCH, RECALL, MISSED, CLEARED }
const MAX_LENGTH := 7
const TAGS := ["NORTH", "EAST", "SOUTH", "WEST"]
const NEUTRAL := Color("#203448")
const AMBER := Color("#ffbc62")
const MINT := Color("#62dad2")
const BEATS := [1.4, 0.9, 0.5]
var pace := 1
var pace_readout: Label
var pace_choices: Array[Button] = []
var phase := Phase.READY
var sequence: Array[int] = []
var cursor := 0
var remaining := 0.0
var rng := RandomNumberGenerator.new()
var pads: Array[Button] = []
var title: Label
var prompt: Label
var status: Label
var replay: Button
var advance: Button
var ui: CanvasLayer
var held_keys := {}

func setup(interface: CanvasLayer) -> void:
	name = "SignalMemory"
	ui = interface
	rng.randomize()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := PanelContainer.new()
	frame.custom_minimum_size.x = 830
	frame.add_theme_stylebox_override("panel", ui._style(ui.INK, MINT, 2))
	add_child(frame)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 18)
	frame.add_child(stack)
	var heading := HBoxContainer.new()
	stack.add_child(heading)
	title = ui._label("Signal memory", 33)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	status = ui._label("", 18, MINT)
	heading.add_child(status)
	prompt = ui._label("", 21)
	stack.add_child(prompt)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	stack.add_child(row)
	for i in 4:
		var pad: Button = ui._button("", _answer.bind(i))
		pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pad.custom_minimum_size = Vector2(160, 145)
		pad.add_theme_font_size_override("font_size", 23)
		pad.add_theme_color_override("font_disabled_color", ui.MUTED)
		row.add_child(pad)
		pads.append(pad)
	var speeds := HBoxContainer.new()
	speeds.add_theme_constant_override("separation", 12)
	stack.add_child(speeds)
	pace_readout = ui._label("", 18, MINT)
	pace_readout.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pace_readout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speeds.add_child(pace_readout)
	var group := ButtonGroup.new()
	for index in BEATS.size():
		var choice: Button = ui._button(["Slow", "Normal", "Fast"][index], _set_pace.bind(index))
		choice.custom_minimum_size.x = 132
		choice.add_theme_color_override("font_hover_pressed_color", ui.INK)
		choice.toggle_mode = true
		choice.button_group = group
		speeds.add_child(choice)
		pace_choices.append(choice)
	_set_pace(pace)
	stack.add_child(ui._label("Practice only   /   Untimed answers, no points or run history", 17, ui.MUTED))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	stack.add_child(actions)
	actions.add_child(ui._button("Back", _leave))
	var gap := ui._label("1–4   Answer       R   Show / replay", 17, ui.MUTED) as Label
	gap.name = "KeyHints"
	gap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(gap)
	replay = ui._button("Show sequence", _replay, true)
	actions.add_child(replay)
	advance = ui._button("Next round", _next, true)
	actions.add_child(advance)
	advance.hide()
	_new_round(3)

# Pace is local to this practice session. A replay can slow down the
# very same pattern without generating new clues or resetting the round.
func _set_pace(index: int) -> void:
	if phase == Phase.WATCH or index < 0 or index >= BEATS.size():
		return
	pace = index
	pace_choices[pace].button_pressed = true
	pace_readout.text = "Clue pace   /   %.1f s each" % BEATS[pace]

func _leave() -> void:
	ui.show_page("controls")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()
		return
	if not event is InputEventKey:
		return
	var key: int = event.keycode if event.keycode != KEY_NONE else event.physical_keycode
	if not event.pressed:
		held_keys.erase(key)
		return
	if event.echo or held_keys.has(key) or focus_lost or suspended or not is_visible_in_tree() or ui.page != "memory":
		return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed or event.shift_pressed:
		return
	var index := -1
	if key >= KEY_1 and key <= KEY_4:
		index = key - KEY_1
	elif key >= KEY_KP_1 and key <= KEY_KP_4:
		index = key - KEY_KP_1
	elif key != KEY_R:
		return
	# Even an ignored key-down during playback needs a release before
	# recall. A held shortcut must never answer the next clue by itself.
	held_keys[key] = true
	get_viewport().set_input_as_handled()
	if key == KEY_R and phase in [Phase.READY, Phase.MISSED, Phase.RECALL]:
		ui.hide_pad_focus()
		_replay()
	elif index >= 0 and phase == Phase.RECALL and not pads[index].disabled:
		ui.hide_pad_focus()
		_answer(index)

func _new_round(count: int) -> void:
	sequence.clear()
	for i in count:
		# Avoid consecutive identical anchors so every change is unambiguous.
		var pad: int = rng.randi_range(0, 3) if i == 0 else (sequence.back() + rng.randi_range(1, 3)) % 4
		sequence.append(pad)
	phase = Phase.READY
	cursor = 0
	advance.hide()
	replay.show()
	replay.text = "Show sequence"
	prompt.text = "Watch the numbered anchors, then select them in the same order."
	_paint()

func _next() -> void:
	if phase == Phase.CLEARED:
		_new_round(3 if sequence.size() == MAX_LENGTH else sequence.size() + 1)

func _replay() -> void:
	if phase == Phase.WATCH or phase == Phase.CLEARED:
		return
	phase = Phase.WATCH
	cursor = 0
	remaining = BEATS[pace]
	replay.hide()
	_paint()

# Desktop focus and mobile suspension can overlap and resume in either order.
var focus_lost := false
var suspended := false
var skip_return_delta := false

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT: focus_lost = true
		NOTIFICATION_APPLICATION_FOCUS_IN: focus_lost = false
		NOTIFICATION_APPLICATION_PAUSED: suspended = true
		NOTIFICATION_APPLICATION_RESUMED: suspended = false
		_: return
	if focus_lost or suspended:
		held_keys.clear()
	if phase == Phase.WATCH and (focus_lost or suspended):
		skip_return_delta = true

func _process(delta: float) -> void:
	if phase != Phase.WATCH or focus_lost or suspended:
		return
	if skip_return_delta:
		# The first frame after a sleep can contain the whole time away.
		skip_return_delta = false
		return
	remaining -= delta
	if remaining > 0:
		return
	cursor += 1
	if cursor == sequence.size():
		phase = Phase.RECALL
		cursor = 0
		prompt.text = "Your turn. Repeat the sequence from the start."
		replay.text = "Replay sequence"
		replay.show()
	else:
		remaining = BEATS[pace]
	_paint()
	# Back was the only controller target during playback. On recall,
	# always begin at 01, independent of the answer. B still exits.
	if phase == Phase.RECALL and is_instance_valid(ui.pad_focus) and is_ancestor_of(ui.pad_focus):
		ui._pad_mark(pads[0])

func _answer(index: int) -> void:
	if phase != Phase.RECALL:
		return
	if sequence[cursor] != index:
		phase = Phase.MISSED
		prompt.text = "Step %d was %d / %s. Replay this round to try again." % [cursor + 1, sequence[cursor] + 1, TAGS[sequence[cursor]]]
	else:
		cursor += 1
		if cursor == sequence.size():
			phase = Phase.CLEARED
			var complete := sequence.size() == MAX_LENGTH
			prompt.text = "All five rounds cleared. Every signal received." if complete else "Sequence matched. The next round adds one more signal."
			replay.hide()
			advance.text = "Play again" if complete else "Next round"
			advance.show()
		else:
			prompt.text = "Correct. Select anchor %d of %d." % [cursor + 1, sequence.size()]
	_paint()

func _paint() -> void:
	for choice in pace_choices:
		choice.disabled = phase == Phase.WATCH
	status.text = "ROUND %d / 5     •     %d ANCHORS" % [sequence.size() - 2, sequence.size()]
	if phase == Phase.WATCH:
		prompt.text = "Watch %d / %d      •      %d / %s" % [cursor + 1, sequence.size(), sequence[cursor] + 1, TAGS[sequence[cursor]]]
	for i in pads.size():
		var pad := pads[i]
		var lit := phase == Phase.WATCH and sequence[cursor] == i
		pad.disabled = phase != Phase.RECALL
		pad.text = "%02d\n%s" % [i + 1, TAGS[i]]
		pad.add_theme_color_override("font_disabled_color", AMBER if lit else ui.MUTED)
		pad.add_theme_stylebox_override("disabled", ui._style(NEUTRAL, AMBER if lit else NEUTRAL, 4 if lit else 1))
