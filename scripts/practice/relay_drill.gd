extends ColorRect

# A no-stakes route board: no arena, spawn timers, or score changes on the picker.
signal finished

const DONE := "user://relay-drill-v1.cfg"
const ROUTE := [Vector2(0.18, 0.64), Vector2(0.48, 0.28), Vector2(0.8, 0.61)]
const AMBER := Color("#ffbc62")
const MINT := Color("#62dad2")
const MUTED := Color("#adc6ce")

var course_button: Button
var course_names: Array[String] = ["Starter board"]
var courses: Array[PackedVector2Array] = [PackedVector2Array(ROUTE)]
var course := 0
var board: Control
var prompt: Label
var progress: Label
var view: Button
var again: Button
var touch := false
var stage := 0
var scoped := false
var cleared := false

static func completed() -> bool:
	var data := ConfigFile.new()
	return data.load(DONE) == OK and is_same(data.get_value("drill", "complete", false), true)

func setup(ui: CanvasLayer) -> void:
	touch = ui.game.touch_mode
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color("#08131e")
	var stack := VBoxContainer.new()
	add_child(stack)
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.offset_left = 80
	stack.offset_right = -80
	stack.offset_top = 54
	stack.offset_bottom = -54
	stack.add_theme_constant_override("separation", 16)
	var heading := HBoxContainer.new()
	stack.add_child(heading)
	var title: Label = ui._label("Relay drill", 36)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	for i in ui.game.MAPS.size():
		course_names.append(ui.game.MAPS[i].name)
		courses.append(_project_course(ui.game.RELAY_ROUTES[i]))
	course_button = ui._button("", _next_course)
	course_button.custom_minimum_size.x = 340
	heading.add_child(course_button)
	heading.add_theme_constant_override("separation", 20)
	progress = ui._label("", 20, MINT)
	heading.add_child(progress)
	prompt = ui._label("", 23)
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.custom_minimum_size.y = 66
	stack.add_child(prompt)
	board = Control.new()
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.draw.connect(_draw_board)
	board.gui_input.connect(_board_input)
	board.resized.connect(board.queue_redraw)
	stack.add_child(board)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	stack.add_child(row)
	row.add_child(ui._button("Back to roster", _leave))
	var note: Label = ui._label("Practice only   /   Next switches routes and resets the drill", 17, MUTED)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(note)
	again = ui._button("Replay drill", _restart, true)
	row.add_child(again)
	view = ui._button("Scope", _toggle, true)
	view.custom_minimum_size.x = 155
	row.add_child(view)
	_refresh()

# Preserve overhead orientation and relative depth; exaggerate lateral bends
# equally across all four sectors so the board is legible on small displays.
func _project_course(points: Array) -> PackedVector2Array:
	var path := PackedVector2Array()
	for point: Vector3 in points:
		var depth := inverse_lerp(points[0].z, points[-1].z, point.z)
		path.append(Vector2(0.5 + point.x * 0.095, lerpf(0.8, 0.2, depth)))
	return path

func _next_course() -> void:
	course = (course + 1) % courses.size()
	_restart()

func _leave() -> void:
	hide()
	finished.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()

func _restart() -> void:
	stage = 0
	scoped = false
	cleared = false
	_refresh()

func _toggle() -> void:
	if stage == 3 and not cleared:
		scoped = not scoped
		_refresh()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and scoped and not cleared:
		scoped = false
		_refresh()

func _refresh() -> void:
	course_button.text = "Route: %s   /   Next ›" % course_names[course]
	progress.text = "RELAYS   %d / 3    •    %s" % [stage, "COMPLETE" if cleared else ("SCOPE" if scoped else "OVERHEAD")]
	view.visible = touch and stage == 3 and not cleared
	view.text = "Overhead" if scoped else "Scope"
	again.visible = cleared
	if cleared:
		prompt.text = "Route cleared. In a live run, link three amber relays, then defeat the interceptor.\nTry Scout difficulty for a gentler first mission."
	elif scoped:
		prompt.text = "Tap the diamond to finish the drill." if touch else "Keep holding right-click and left-click the diamond to finish the drill."
	elif stage == 3:
		prompt.text = "All three linked. Tap Scope to switch views." if touch else "All three linked. Hold right-click on the board to switch views."
	else:
		prompt.text = "Drag across the board to link each amber ring in order." if touch else "Move the cursor through each amber ring in order."
	board.queue_redraw()

func _board_input(event: InputEvent) -> void:
	if cleared:
		return
	# Godot emulates mouse events from touch, as for the picker's buttons.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and not touch:
		if stage == 3 and scoped != event.pressed:
			_toggle()
		return
	if scoped:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if event.position.distance_to(board.size * 0.5) <= 54.0:
				cleared = true
				var data := ConfigFile.new()
				data.set_value("drill", "complete", true)
				data.save(DONE)
				_refresh()
		return
	if stage < 3 and event is InputEventMouseMotion:
		if touch and not event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			return
		# Fast drags can cross a ring between samples. Use only this event's
		# displacement, never a cached point from a previous finger or gesture.
		var target: Vector2 = courses[course][stage] * board.size
		var closest: Vector2 = event.position
		if not event.relative.is_zero_approx():
			closest = Geometry2D.get_closest_point_to_segment(target, event.position - event.relative, event.position)
		if closest.distance_to(target) <= 49.0:
			stage += 1
			_refresh()

func _draw_board() -> void:
	var size_px := board.size
	board.draw_rect(Rect2(Vector2.ZERO, size_px), Color("#102536"))
	for x in range(0, int(size_px.x), 40):
		board.draw_line(Vector2(x, 0), Vector2(x, size_px.y), Color("#1d3444"))
	for y in range(0, int(size_px.y), 40):
		board.draw_line(Vector2(0, y), Vector2(size_px.x, y), Color("#1d3444"))
	if scoped:
		var c := size_px * 0.5
		var tint := MINT if cleared else AMBER
		board.draw_arc(c, 84.0, 0, TAU, 64, MINT, 2.0, true)
		for i in 4:
			var direction := Vector2.RIGHT.rotated(i * PI / 2.0)
			board.draw_line(c + direction * 75.0, c + direction * 100.0, MINT, 4.0, true)
		board.draw_colored_polygon(PackedVector2Array([c + Vector2.UP * 55, c + Vector2.RIGHT * 55, c + Vector2.DOWN * 55, c + Vector2.LEFT * 55]), tint)
		if cleared:
			board.draw_polyline(PackedVector2Array([c + Vector2(-20, 0), c + Vector2(-5, 15), c + Vector2(22, -14)]), Color("#102536"), 7.0, true)
		return
	for i in range(1, 3):
		board.draw_dashed_line(courses[course][i-1] * size_px, courses[course][i] * size_px, MINT if stage > i else MUTED, 3, 10, true, true)
	for i in 3:
		var at: Vector2 = courses[course][i] * size_px
		var tint := MINT if i < stage else (AMBER if i == stage else MUTED)
		board.draw_circle(at, 44, Color("#102536"))
		board.draw_arc(at, 44, 0, TAU, 64, tint, 6.0 if i == stage else 2.0, true)
		if i == stage:
			board.draw_arc(at, 54, 0, TAU, 64, AMBER, 1.5, true)
		if i < stage:
			board.draw_polyline(PackedVector2Array([at + Vector2(-20, 0), at + Vector2(-5, 15), at + Vector2(22, -14)]), MINT, 6.0, true)
		else:
			board.draw_string(ThemeDB.fallback_font, at + Vector2(-35, 11), str(i+1), HORIZONTAL_ALIGNMENT_CENTER, 70, 32, tint)
