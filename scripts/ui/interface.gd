extends CanvasLayer

const Selection = preload("res://scripts/ui/selection.gd")
const LoadingScreen = preload("res://scripts/ui/loading_screen.gd")
const INK = Color("#101722")
const PANEL = Color("#192433")
const CYAN = Color("#62dad2")
const LILAC = Color("#ffbc62")
const WHITE = Color("#f2ebd8")
const MUTED = Color("#b6c7cb")
const SAVE_PATH = "user://settings.cfg"

var game: Node
var root: Control
var menu: Control
var hud: Control
var overlay: ColorRect
var pause_button: Button
var extract_hint: Label
var mobile_scope: Button
var mobile_ability: Button
var mobile_action_scoped := false
var mobile_charge: ProgressBar
var chain_frame: Control
var rematch_text: Label
var chain_text: Label
var chain_bar: ProgressBar
var shield_active := false
var touch_guide: Control
var goal_text: Label
var goal_bar: ProgressBar
var relay_indicator: Label
var waypoint_tag: Label
var relay_compass := false
var bold_relay := false
const CARDINALS := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
var ability_frame: Control
var both_timers := false
var timer_strip: Label
var left_handed := false
# Width, view height, ability height. Default preserves the original touch targets.
const ACTION_SIZES := [Vector3(154, 70, 62), Vector3(178, 84, 72), Vector3(222, 106, 90)]
var action_size := 1
const ACTION_ALPHA := [1.0, 0.85, 0.7]
var action_opacity := 0
var reduce_flash := false
var big_notices := false
var larger_text := false
var reduce_motion := false
var reticle_style := 0
var reticle_ink := 0
var story_on := true
var reticle: Control
var health_text: Label
var hp_bar: ProgressBar
var score_text: Label
var status_text: Label
var location_text: Label
var ability_text: Label
var ability_bar: ProgressBar
var notice_text: Label
var page := "menu"
var settings_back := "menu"
var settings_body: ScrollContainer
var settings := ConfigFile.new()
var resolution_index := 1
var graphics := 1
var battery_saver := false
var _original_limit := -1
var lower_fx := false
var full := false
var dimensions := [Vector2i(1024, 576), Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080)]

class PrintLayer extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#101722"))
		for i in range(15):
			var base := size.x * 0.60 + i * 36.0
			draw_line(Vector2(base, 0), Vector2(base - size.y * 0.68, size.y), Color(0.32, 0.64, 0.54, 0.12), 1.0, true)
		for y in range(0, int(size.y), 22):
			draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.14, 0.38, 0.26, 0.13), 1.0)
		draw_line(Vector2(0, 9), Vector2(size.x, 9), Color("#ffbc62"), 6.0)

class TouchGuide extends Control:
	var game: Node
	func _draw() -> void:
		if game.touch_index < 0 or game.scoped:
			return
		var start: Vector2 = get_global_transform().affine_inverse() * Vector2(game.touch_start)
		var drag := Vector2(game.touch_axis) * 66.0
		draw_circle(start, 66.0, Color(0.03, 0.1, 0.07, 0.37))
		draw_arc(start, 66.0, 0, TAU, 48, Color(0.62, 1.0, 0.81, 0.55), 2.0, true)
		draw_circle(start + drag, 24.0, Color(0.62, 1.0, 0.81, 0.69))

class ScopeMarks extends Control:
	var shoulder_on := false
	var shield_on := false
	var has_lock := false
	var hit_on := false
	var aim_screen := Vector2.INF
	var preset := 0
	var preview := false
	var ink := 0

	func pigment(classic: Color) -> Color:
		if ink == 1:
			return Color("#ffbc72") if has_lock else Color("#62faff")
		if ink == 2:
			return Color("#ff98de") if has_lock else Color("#dcff49")
		return classic

	func _draw() -> void:
		var viewport_rect := get_viewport_rect()
		var center := get_global_transform().affine_inverse() * viewport_rect.get_center()
		if preview:
			center = size * 0.5
		var middle := center if not aim_screen.is_finite() else get_global_transform().affine_inverse() * aim_screen
		var tint := pigment(Color("#ffd086") if has_lock else Color("#b7fff5"))
		var keyline := Color.BLACK if ink else Color("#141c28")
		var inner := 7.0 if shoulder_on else 9.0
		var outer := 14.0 if shoulder_on else 19.0
		if preset == 2:
			# A closed ring changes to a double ring on lock, independent of hue.
			var radius := 12.0 if shoulder_on else 15.0
			draw_circle(middle, radius, Color.BLACK, false, 6.0, true)
			draw_circle(middle, radius, pigment(Color.WHITE), false, 2.5, true)
			if has_lock:
				draw_circle(middle, radius + 6.0, Color.BLACK, false, 5.0, true)
				draw_circle(middle, radius + 6.0, pigment(Color.YELLOW), false, 2.0, true)
			draw_circle(middle, 3.5, Color.BLACK)
			draw_circle(middle, 1.8, pigment(Color.WHITE))
		elif preset == 1:
			var bold := pigment(Color.YELLOW if has_lock else Color.WHITE)
			for axis in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				var end: Vector2 = middle + axis * (outer + 4.0)
				draw_line(middle + axis * 5.0, end + axis, Color.BLACK, 8.0, true)
				draw_line(middle + axis * 6.0, end, bold, 4.0, true)
				if has_lock:
					draw_circle(end + axis * 5.0, 3.5, Color.BLACK)
					draw_circle(end + axis * 5.0, 2.0, bold)
			draw_circle(middle, 4.0, Color.BLACK)
			draw_circle(middle, 2.0, pigment(Color.WHITE))
		else:
			# The dark keyline keeps the etched engraving readable on sunlit cement
			# as well as dark territory, without filling the aim point.
			for axis in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				draw_line(middle + axis * inner, middle + axis * outer, keyline, 5.5 if ink else 4.0, true)
				draw_line(middle + axis * inner, middle + axis * outer, tint, 2.5 if ink else 1.5, true)
				if ink and has_lock:
					# Shape feedback remains legible without distinguishing colors.
					draw_circle(middle + axis * (outer + 5.0), 3.0, keyline)
					draw_circle(middle + axis * (outer + 5.0), 1.5, tint)
			draw_circle(middle, 2.25, keyline)
			draw_circle(middle, 1.10, pigment(Color("#fcfefd")))
			if not shoulder_on:
				for segment in range(4):
					var start: float = PI * 0.25 + segment * PI * 0.5 - 0.16
					draw_arc(middle, 25.0, start, start + 0.32, 10, keyline, 3.0, true)
					draw_arc(middle, 25.0, start, start + 0.32, 10, tint, 1.25, true)
		if hit_on:
			for axis in [Vector2(-1,-1), Vector2(1,-1), Vector2(1,1), Vector2(-1,1)]:
				var p: Vector2 = axis.normalized()
				var distance := 24.0 if preset == 2 else 11.0
				draw_line(middle + p * distance, middle + p * (distance + 5.5), keyline, 4.0, true)
				draw_line(middle + p * distance, middle + p * (distance + 5.5), Color("#ffe6af"), 1.5, true)
		if shield_on:
			draw_arc(middle, 32.0, 1.10, 2.04, 14, keyline, 4.0, true)
			draw_arc(middle, 32.0, 1.10, 2.04, 14, Color("#7feaee"), 2.0, true)

func setup(controller: Node) -> void:
	game = controller
	layer = 5
	root = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(_fit_safe_area)
	_fit_safe_area()
	# A truncated file may leave partial values; never apply them on boot.
	if settings.load(SAVE_PATH) != OK:
		settings.clear()
	left_handed = _setting_flag("touch", "left_handed", false)
	action_opacity = _setting_index("touch", "action_opacity", 0, ACTION_ALPHA.size() - 1)
	action_size = _setting_index("touch", "action_size", 1, ACTION_SIZES.size() - 1)
	larger_text = _setting_flag("display", "larger_text", false)
	both_timers = _setting_flag("display", "both_timers", false)
	big_notices = _setting_flag("display", "big_notices", false)
	reduce_flash = _setting_flag("display", "reduce_flash", false)
	reduce_motion = _setting_flag("display", "reduce_motion", false)
	reticle_style = _setting_index("display", "reticle", 0, 2)
	bold_relay = _setting_flag("display", "bold_relay", false)
	relay_compass = _setting_flag("display", "relay_compass", false)
	reticle_ink = _setting_index("display", "reticle_ink", 0, 2)
	lower_fx = _setting_flag("display", "lower_fx", false)
	game.sound.muted = _setting_flag("audio", "muted", false)
	game.sound.level = _setting_index("audio", "level", 1, 2)
	game.sound.brief_ready = _setting_flag("audio", "brief_ready", false)
	game.sound.relay_chime = _setting_flag("audio", "relay_chime", true)
	game.sound.readiness = _setting_flag("audio", "readiness", false)
	game.sound.long_cues = _setting_flag("audio", "long_cues", false)
	story_on = _setting_flag("story", "enabled", true)
	game.combat_view = _setting_index("camera", "combat", 0, 1)
	game.look_response = _setting_index("camera", "response", 0, game.LOOK_GAINS.size() - 1)
	game.invert_y = _setting_flag("camera", "invert_y", false)
	game.look_sensitivity = _setting_scalar("look", 1.0, 0.2, 2.5)
	game.move_sensitivity = _setting_scalar("move", 1.0, 0.4, 2.5)
	game.pad_speed = _setting_index("gamepad", "speed", 1, game.PAD_SPEEDS.size() - 1)
	game.pad_zone = _setting_index("gamepad", "zone", 1, game.PAD_ZONES.size() - 1)
	game.dead_zone = _setting_scalar("dead_zone", 0.7, 0.2, 2.0)
	resolution_index = _setting_index("display", "resolution", 1, dimensions.size() - 1)
	graphics = _setting_index("display", "graphics", 0 if game.touch_mode else 1, 1)
	full = _setting_flag("display", "fullscreen", false)
	battery_saver = _setting_flag("display", "battery_saver", false)
	_apply_presentation_limit()
	_apply_graphics()
	if not game.touch_mode and DisplayServer.get_name() != "headless" and settings.has_section("display"):
		_apply_window()
	_build_hud()
	show_page("menu")

func _setting_flag(section: String, key: String, fallback: bool) -> bool:
	var value: Variant = settings.get_value(section, key, fallback)
	return value if value is bool else fallback

func _setting_index(section: String, key: String, fallback: int, maximum: int) -> int:
	var value: Variant = settings.get_value(section, key, fallback)
	return clampi(value, 0, maximum) if value is int else fallback

func _setting_scalar(key: String, fallback: float, low: float, high: float) -> float:
	var value: Variant = settings.get_value("mouse", key, fallback)
	if not (value is int or value is float) or not is_finite(float(value)):
		return fallback
	return clampf(float(value), low, high)

var _save_warning_active := false

func _fit_safe_area() -> void:
	if not OS.has_feature("android"):
		return
	var window_size := Vector2(get_window().size)
	var safe := DisplayServer.get_display_safe_area()
	var designed := get_viewport().get_visible_rect().size
	if window_size.x < 1 or window_size.y < 1 or safe.size.x < 1 or safe.size.y < 1:
		return
	var scale_factor := designed / window_size
	root.offset_left = clampf(safe.position.x * scale_factor.x, 0, 100)
	root.offset_top = clampf(safe.position.y * scale_factor.y, 0, 100)
	root.offset_right = -clampf((window_size.x - safe.end.x) * scale_factor.x, 0, 100)
	root.offset_bottom = -clampf((window_size.y - safe.end.y) * scale_factor.y, 0, 100)

func _style(color: Color, line: Color, width: int = 1) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = line
	box.set_border_width_all(width)
	box.set_corner_radius_all(6)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	return box

func _label(value: String, px: int, color: Color = WHITE) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", px)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _button(title: String, action: Callable, primary: bool = false) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size.y = 54 if game.touch_mode else 42
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", INK if primary else WHITE)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_pressed_color", INK)
	button.add_theme_stylebox_override("normal", _style(CYAN if primary else PANEL, CYAN if primary else Color("#395767")))
	button.add_theme_stylebox_override("hover", _style(Color("#91f4ff"), CYAN))
	button.add_theme_stylebox_override("pressed", _style(LILAC, LILAC))
	button.pressed.connect(action)
	return button

func _pin(control: Control, anchor: Vector2, rect: Rect2) -> void:
	control.anchor_left = anchor.x
	control.anchor_right = anchor.x
	control.anchor_top = anchor.y
	control.anchor_bottom = anchor.y
	control.offset_left = rect.position.x
	control.offset_top = rect.position.y
	control.offset_right = rect.end.x
	control.offset_bottom = rect.end.y

func _panel(parent: Control, anchor: Vector2, rect: Rect2) -> VBoxContainer:
	var frame := PanelContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", _style(Color(0.027, 0.081, 0.060, 0.92), Color("#395767")))
	parent.add_child(frame)
	_pin(frame, anchor, rect)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(content)
	return content

func _progress(maximum: float, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size.y = 5
	bar.show_percentage = false
	bar.max_value = maximum
	var base := StyleBoxFlat.new()
	base.bg_color = Color("#293d4b")
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("background", base)
	bar.add_theme_stylebox_override("fill", fill)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bar

func _build_hud() -> void:
	hud = Control.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var vital := _panel(hud, Vector2.ZERO, Rect2(42, 15, 200, 85))
	health_text = _label("", 16, CYAN)
	vital.add_child(health_text)
	hp_bar = _progress(100, CYAN)
	vital.add_child(hp_bar)
	score_text = _label("", 22)
	vital.add_child(score_text)
	# Telegraph the next bonus while the chain can still be extended, including
	# during a camera switch. The critical HP/score panel never changes its size.
	var chain := _panel(hud, Vector2.ZERO, Rect2(42, 106, 200, 48))
	chain_frame = chain.get_parent() as Control
	chain_frame.hide()
	chain_text = _label("", 15, LILAC)
	chain.add_child(chain_text)
	chain_bar = _progress(5.5, LILAC)
	chain_bar.step = 0.0
	chain.add_child(chain_bar)
	rematch_text = _label("", 15, LILAC)
	rematch_text.add_theme_stylebox_override("normal", _style(INK, Color("#395767")))
	rematch_text.hide()
	hud.add_child(rematch_text)
	_pin(rematch_text, Vector2.ZERO, Rect2(42, 112, 200, 60))
	var mode := _panel(hud, Vector2(0.5, 0), Rect2(-162, 15, 324, 75))
	location_text = _label("", 13, CYAN)
	location_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode.add_child(location_text)
	status_text = _label("", 16)
	status_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode.add_child(status_text)
	goal_text = _label("", 14, LILAC)
	goal_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode.add_child(goal_text)
	goal_bar = _progress(1, LILAC)
	mode.add_child(goal_bar)
	if larger_text:
		_style_core_text()
	pause_button = _button("Pause", game.pause_game)
	hud.add_child(pause_button)
	_pin(pause_button, Vector2(1, 0), Rect2(-166, 15, 124, 58))
	var abilities := _panel(hud, Vector2(0, 1), Rect2(42, -80, 220, 63))
	ability_frame = abilities.get_parent() as Control
	ability_frame.visible = not game.touch_mode
	ability_text = _label("", 15, LILAC)
	abilities.add_child(ability_text)
	ability_bar = _progress(1, LILAC)
	abilities.add_child(ability_bar)
	notice_text = _label("", 17, Color("#eefcfc"))
	notice_text.add_theme_color_override("font_outline_color", Color("#111c23"))
	notice_text.add_theme_constant_override("outline_size", 5)
	notice_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(notice_text)
	waypoint_tag = _label("", 16, CYAN)
	waypoint_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	waypoint_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	waypoint_tag.add_theme_color_override("font_outline_color", INK)
	waypoint_tag.add_theme_constant_override("outline_size", 5)
	waypoint_tag.hide()
	hud.add_child(waypoint_tag)
	relay_indicator = _label("▼", 30, LILAC)
	relay_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_relay()
	hud.add_child(relay_indicator)
	relay_indicator.size = Vector2(40, 40)
	hud.resized.connect(_layout_notices)
	_style_notices()
	reticle = ScopeMarks.new()
	reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(reticle)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay = ColorRect.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Interactive HUD must render above the full-viewport scope/flash controls.
	hud.move_child(pause_button, -1)
	pause_button.z_index = 4
	extract_hint = _label("Extract ready", 15, CYAN)
	extract_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	extract_hint.add_theme_color_override("font_outline_color", INK)
	extract_hint.add_theme_constant_override("outline_size", 5)
	pause_button.add_child(extract_hint)
	_pin(extract_hint, Vector2(0.5, 1), Rect2(-62, 3, 124, 24))
	extract_hint.hide()
	var guide := TouchGuide.new()
	guide.game = game
	touch_guide = guide
	touch_guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(touch_guide)
	touch_guide.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_button.icon = preload("res://assets/viewbreak/ui/ui_pause.svg")
	pause_button.add_theme_constant_override("icon_max_width", 22)
	mobile_scope = _button("Scope", game.toggle_mobile_scope, true)
	mobile_ability = _button("Dash", game._ability)
	for button in [mobile_scope, mobile_ability]:
		hud.add_child(button)
		button.visible = game.touch_mode
		button.add_theme_font_size_override("font_size", 25)
		button.add_theme_constant_override("icon_max_width", 28)
	# Godot's default disabled theme is translucent and lets bright road stripes
	# bleed through the countdown. Keep this tile opaque even when unavailable.
	mobile_ability.add_theme_stylebox_override("disabled", _style(INK, Color("#547088"), 2))
	mobile_ability.add_theme_color_override("font_disabled_color", WHITE)
	mobile_ability.add_theme_color_override("icon_disabled_color", LILAC)
	mobile_scope.add_theme_color_override("icon_normal_color", INK)
	# Leave space for "Overhead" without growing the hitbox by five pixels.
	for visual_state in ["normal", "hover", "pressed"]:
		var box := mobile_scope.get_theme_stylebox(visual_state) as StyleBoxFlat
		box.content_margin_left = 12
		box.content_margin_right = 12
	mobile_charge = _progress(1, LILAC)
	mobile_charge.step = 0.0
	mobile_ability.add_child(mobile_charge)
	mobile_charge.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	mobile_charge.offset_left = 14
	mobile_charge.offset_right = -14
	mobile_charge.offset_top = -12
	mobile_charge.offset_bottom = -7
	mobile_charge.hide()
	timer_strip = _label("", 15, WHITE)
	timer_strip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_strip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var strip_style := _style(INK, Color("#547088"))
	strip_style.set_content_margin_all(2)
	timer_strip.add_theme_stylebox_override("normal", strip_style)
	hud.add_child(timer_strip)
	timer_strip.hide()
	_layout_touch()

func _style_core_text() -> void:
	# Use the panels' existing padding, not the space reserved for other HUD.
	health_text.add_theme_font_size_override("font_size", 19 if larger_text else 16)
	score_text.add_theme_font_size_override("font_size", 26 if larger_text else 22)
	goal_text.add_theme_font_size_override("font_size", 18 if larger_text else 14)
	for label in [health_text, goal_text]:
		var stack: VBoxContainer = label.get_parent()
		stack.add_theme_constant_override("separation", 2 if larger_text else 4)
		var box := stack.get_parent().get_theme_stylebox("panel") as StyleBoxFlat
		box.content_margin_top = 4 if larger_text else 8
		box.content_margin_bottom = box.content_margin_top
		box.content_margin_left = 8 if larger_text else 16
		box.content_margin_right = box.content_margin_left

func _style_notices() -> void:
	notice_text.add_theme_font_size_override("font_size", 23 if big_notices else 17)
	notice_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if big_notices else VERTICAL_ALIGNMENT_TOP
	if big_notices:
		var plate := _style(Color("#0b1724f5"), Color("#508388"))
		plate.content_margin_top = 3
		plate.content_margin_bottom = 3
		notice_text.add_theme_stylebox_override("normal", plate)
	else:
		notice_text.remove_theme_stylebox_override("normal")
	_layout_notices()

func _layout_notices() -> void:
	if not big_notices:
		_pin(notice_text, Vector2(0.5, 1), Rect2(-295, -61, 590, 48))
		return
	# Leave both mirrored XL control lanes and the bottom of the relay lane clear.
	var width := clampf(hud.size.x - 544, 1, 720)
	_pin(notice_text, Vector2(0.5, 1), Rect2(-width / 2, -78, width, 74))

func _apply_action_alpha() -> void:
	# Only idle backplates fade. Text, borders, press feedback and cooldown stay solid.
	for button in [mobile_scope, mobile_ability]:
		var plate := button.get_theme_stylebox("normal") as StyleBoxFlat
		plate.bg_color.a = ACTION_ALPHA[action_opacity]

func _layout_touch() -> void:
	_apply_action_alpha()
	var side := Vector2(0, 1) if left_handed else Vector2(1, 1)
	var dims: Vector3 = ACTION_SIZES[action_size]
	var start := 42.0 if left_handed else -(42.0 + dims.x)
	for button in [mobile_scope, mobile_ability]:
		button.add_theme_font_size_override("font_size", [19, 25, 30][action_size])
		button.add_theme_constant_override("icon_max_width", [22, 28, 34][action_size])
	_pin(mobile_scope, side, Rect2(start, -22 - dims.y, dims.x, dims.y))
	_pin(mobile_ability, side, Rect2(start, -35 - dims.y - dims.z, dims.x, dims.z))
	if game.touch_mode:
		_pin(timer_strip, side, Rect2(42 if left_handed else -262, -69 - dims.y - dims.z, 220, 28))
	else:
		_pin(timer_strip, Vector2(0, 1), Rect2(42, -114, 220, 28))

func mobile_blocks(point: Vector2) -> bool:
	for button in [pause_button, mobile_scope, mobile_ability]:
		if button.is_visible_in_tree() and button.get_global_rect().grow(4).has_point(point):
			return true
	return false

func blocks_movement() -> bool:
	return pause_button.visible and pause_button.get_global_rect().grow(9).has_point(root.get_global_mouse_position())

func _unlock_text(seconds: float) -> String:
	return "%.1fs" % (ceilf(seconds * 10.0) * 0.1) if seconds > 0 else "OK"

func _refresh_ability() -> void:
	# Show recovery in both views, separately from active Shield duration.
	timer_strip.visible = both_timers
	if both_timers:
		var dash: float = game.dash_timer if game.scoped else maxf(game.dash_timer, game.transition)
		timer_strip.text = "Dash %s   /   Shield %s" % [_unlock_text(dash), _unlock_text(game.shield_timer)]
	# Dash also waits for the overhead transition. Show the later unlock
	# without spending a charge or delaying Shield on entry to combat.
	var cooldown: float = game.shield_timer if game.scoped else maxf(game.dash_timer, game.transition)
	var recovery: float = game.SHIELD_RECOVERY if game.scoped else game.DASH_RECOVERY
	var guarding: bool = game.scoped and game.shield_left > 0
	var remaining: float = game.shield_left if guarding else cooldown
	# Active shield drains; after expiry, recharge fills. Always round up:
	# a disabled button that reads 0.0s looks broken on the last few frames.
	var amount: float = remaining / game.SHIELD_DURATION if guarding else 1.0 - cooldown / recovery
	var time_label := "%.1fs" % (ceilf(remaining * 10.0) * 0.1)
	if shield_active != guarding:
		shield_active = guarding
		var color := CYAN if guarding else LILAC
		mobile_ability.add_theme_color_override("icon_disabled_color", color)
		ability_text.add_theme_color_override("font_color", color)
		for bar: ProgressBar in [ability_bar, mobile_charge]:
			(bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = color
	ability_bar.value = amount
	var action := "Shield" if game.scoped else "Dash"
	var state := "UP " + time_label if guarding else time_label if cooldown > 0 else "READY"
	ability_text.text = action.to_upper() + "   " + state
	if not game.touch_mode:
		return
	mobile_scope.text = "Overhead" if game.scoped else "Scope"
	mobile_scope.icon = preload("res://assets/viewbreak/ui/ui_overhead.svg") if game.scoped else preload("res://assets/viewbreak/ui/ui_scope.svg")
	if mobile_action_scoped != game.scoped:
		# Cancel a held press before the same tile changes from Dash to Shield
		# or back. The cooldown check below immediately enables a fresh tap.
		mobile_ability.disabled = true
		mobile_action_scoped = game.scoped
	mobile_ability.icon = preload("res://assets/viewbreak/ui/ui_shield.svg") if game.scoped else preload("res://assets/viewbreak/ui/ui_dash.svg")
	mobile_ability.text = state if cooldown > 0 else action
	mobile_ability.disabled = cooldown > 0
	mobile_charge.visible = cooldown > 0
	mobile_charge.value = amount
	touch_guide.queue_redraw()

func _refresh_waypoint() -> void:
	waypoint_tag.visible = not game.no_guide and not game.scoped and game.manual_mark.is_finite()
	if not waypoint_tag.visible:
		return
	var local := hud.get_global_transform().affine_inverse()
	var target: Vector2 = local * game.overhead.unproject_position(game.manual_mark)
	var high := 244.0 if rematch_text.visible else 176.0 if chain_frame.visible else 134.0
	var point := target.clamp(Vector2(58, high if target.x < 300 else 134), hud.size - Vector2(58, 104))
	if relay_indicator.visible and Rect2(point - Vector2(52,16), Vector2(104,32)).intersects(relay_indicator.get_rect()):
		point.x += 150 if point.x < hud.size.x / 2 else -150
	if both_timers and point.x < 318:
		point.y = minf(point.y, hud.size.y - 134)
	var drift := target - point
	var glyph := "◆"
	if drift.length() > 2:
		glyph = ["→","↘","↓","↙","←","↖","↑","↗"][posmod(roundi(drift.angle() / (PI / 4.0)), 8)]
	waypoint_tag.text = "%s G %dm" % [glyph, ceili(game.player.position.distance_to(game.manual_mark))]
	waypoint_tag.size = Vector2(100,26)
	waypoint_tag.position = point - Vector2(50,13)

func _style_relay() -> void:
	# Fixed-size, noninteractive arrow. Pure white + black remains legible
	# across faction colors, and does not change the edge-clamping footprint.
	relay_indicator.add_theme_font_size_override("font_size", 27 if bold_relay else 30)
	relay_indicator.add_theme_color_override("font_color", Color.WHITE if bold_relay else LILAC)
	relay_indicator.add_theme_color_override("font_outline_color", Color.BLACK if bold_relay else INK)
	relay_indicator.add_theme_constant_override("outline_size", 6 if bold_relay else 4)
	if bold_relay:
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color.BLACK
		plate.border_color = Color("#ffd065")
		plate.set_border_width_all(2)
		plate.set_corner_radius_all(9)
		for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
			plate.set_content_margin(side, 0)
		relay_indicator.add_theme_stylebox_override("normal", plate)
		relay_indicator.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	else:
		relay_indicator.remove_theme_stylebox_override("normal")
		relay_indicator.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	if bold_relay:
		relay_indicator.size = Vector2(40, 40)
	_style_bearing()

func _style_bearing() -> void:
	var bright: bool = bold_relay and not game.scoped and game.relay_stage < 3
	if goal_text.has_theme_constant_override("outline_size") == bright:
		return
	if bright:
		goal_text.add_theme_color_override("font_outline_color", Color.BLACK)
		goal_text.add_theme_constant_override("outline_size", 3)
		goal_text.add_theme_color_override("font_color", Color.WHITE)
	else:
		goal_text.remove_theme_color_override("font_outline_color")
		goal_text.remove_theme_constant_override("outline_size")
		goal_text.add_theme_color_override("font_color", LILAC)

func _relay_range() -> String:
	var offset: Vector3 = game.relay_position() - game.player.position
	var distance := "%dm" % ceili(offset.length())
	# The overhead camera is fixed north-up (-Z). Use player position, not
	# the easing camera or the edge-clamped arrow, for a stable bearing.
	if not relay_compass or game.scoped or offset.x * offset.x + offset.z * offset.z < 0.0001:
		return distance
	var index := posmod(roundi(atan2(offset.x, -offset.z) / (PI / 4.0)), 8)
	return "%s %s" % [CARDINALS[index], distance]

func _position_relay(rel: Vector2) -> void:
	# Reserve HUD and mirrored action-button lanes; arrows previously slipped
	# behind the top status panel and touch controls for off-screen relays.
	var top := 162.0 if chain_frame.visible and rel.x < 275.0 else 116.0
	if rematch_text.visible and rel.x < rematch_text.get_rect().end.x + 24:
		top = rematch_text.get_rect().end.y + 8
	var bottom := hud.size.y - 82.0
	var dims: Vector3 = ACTION_SIZES[action_size]
	var reserved := dims.x + 70.0
	if game.touch_mode and (rel.x < reserved if left_handed else rel.x > hud.size.x - reserved):
		bottom = hud.size.y - (44.0 + dims.y + dims.z)
	if both_timers and (rel.x > hud.size.x - 288 if game.touch_mode and not left_handed else rel.x < 288):
		bottom = timer_strip.position.y - 8
	var point := Vector2(clampf(rel.x, 64, hud.size.x - 64), clampf(rel.y - 36, top + 20, bottom - 20))
	if both_timers and bottom - top < 40:
		# On the shortest left-handed XL layout the rematch stack meets
		# the action lane. Move the arrow beside the lane, never behind it.
		point = Vector2(294, top + 20)
	var drift := rel - point
	relay_indicator.text = ("▶" if drift.x > 0 else "◀") if absf(drift.x) > absf(drift.y) else ("▼" if drift.y > 0 else "▲")
	relay_indicator.position = point - Vector2(20, 20)

# Give low-health players a static, text-first cue even with flashes disabled.
# Distances are straight-line proximity, not a route through cover.
func _refresh_vitals() -> void:
	var critical: bool = game.health <= 30
	var tint := Color("#ff928a") if critical else CYAN
	if health_text.get_theme_color("font_color") != tint:
		health_text.add_theme_color_override("font_color", tint)
		(hp_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = tint
	hp_bar.value = game.health
	if not critical:
		health_text.text = ("HP   %d / 100" if larger_text else "VITALS   %03d / 100") % game.health
		return
	var nearest := INF
	var delay := INF
	for item in game.pickups:
		if item.delay <= 0:
			nearest = minf(nearest, game.player.position.distance_squared_to(item.point))
		else:
			delay = minf(delay, item.delay)
	var recovery := ""
	if is_finite(nearest):
		recovery = "  •  MED %dm" % ceili(sqrt(nearest))
	elif is_finite(delay):
		recovery = "  •  MED %ds" % ceili(delay)
	health_text.text = "LOW %d" % game.health + (recovery.replace("  ", " ") if larger_text else recovery)

func refresh() -> void:
	if page != "play":
		return
	_refresh_vitals()
	if game.sprint:
		score_text.text = "%.1fs  LEFT" % (ceilf((game.SPRINT_SECONDS - game.elapsed) * 10.0) / 10.0)
	elif larger_text:
		score_text.text = ("%d PTS" % game.score) if game.score < 10000000 else str(game.score)
	else:
		score_text.text = "%06d  SCORE" % game.score
	chain_frame.visible = game.chain_left > 0 and game.chain > 0
	if chain_frame.visible:
		chain_text.text = "CHAIN %d   NEXT +%d" % [game.chain, mini(4, game.chain) * 25]
		chain_bar.value = game.chain_left
	rematch_text.visible = not game.sprint and game.challenge >= 0
	if rematch_text.visible:
		var total: int = game.challenge_progress()
		var met: bool = total >= game.challenge_target
		rematch_text.position.y = 166 if chain_frame.visible else 112
		if game.challenge == game.TIMED_REMATCH:
			var action := "EXTRACT" if game.run_format == game.ENDLESS else "WIN"
			var left := maxf(0.0, game.REMATCH_LIMIT - game.elapsed)
			var timing := "TIME UP" if game.timed_rematch_expired() else "%.1fs LEFT" % (ceilf(left * 10.0) / 10.0)
			rematch_text.text = "GOAL   /   %s\n%s" % [action, timing]
		else:
			var objective: String = ["RELAYS", "TAKEDOWNS", "POINTS"][game.challenge]
			rematch_text.text = "%s   /   %s\n%d / %d" % ["MET" if met else "GOAL", objective, total, game.challenge_target]
		var color := CYAN if met else LILAC
		if rematch_text.get_theme_color("font_color") != color:
			rematch_text.add_theme_color_override("font_color", color)
	if game.sprint:
		location_text.text = "REVERSE SPRINT" if game.reverse_sprint else "RELAY SPRINT"
		if not game.daily_sprint_date.is_empty():
			location_text.text = "DAILY  /  REVERSE" if game.reverse_sprint else "DAILY  /  FORWARD"
		var count: int = game.sprint_splits.size()
		if count > 0:
			location_text.text += "   /   LEG %d  +%.3fs" % [count, game.sprint_leg_ms(count - 1) / 1000.0]
	elif game.run_format == game.ENDLESS:
		location_text.text = "%s   /   CIRCUIT %02d" % [game.active_map.name, game.wave_index]
	if game.no_guide:
		goal_text.text = ("LINK %d/3 • NO GUIDE PRACTICE" if larger_text else "RELAYS %d / 3  •  NO GUIDE PRACTICE") % game.relay_stage
		goal_bar.value = float(game.relay_stage) / 3.0
	elif game.relay_stage < 3:
		var metres := _relay_range()
		var status := "PRACTICE" if game.sprint else "HAZARD %d" % game.heat_level
		goal_text.text = ("LINK %d/3 • %s • %s" if larger_text else "RELAYS %d / 3  •  %s  •  %s") % [game.relay_stage, metres, status]
		goal_bar.value = float(game.relay_stage) / 3.0
	elif game.interceptor_hp > 0:
		goal_text.text = game.pulse_label() if game.pulse_circuit() else game.interceptor_name.to_upper()
		goal_bar.value = float(game.interceptor_hp) / float(game.interceptor_max_hp)
	else:
		goal_text.text = "PULSE INBOUND" if game.pulse_circuit() else "INTERCEPTOR INBOUND"
		goal_bar.value = 0
	_style_bearing()
	relay_indicator.visible = not game.no_guide and not game.scoped and game.relay_stage < 3
	if relay_indicator.visible:
		_position_relay(hud.get_global_transform().affine_inverse() * game.overhead.unproject_position(game.relay_position()))
	_refresh_waypoint()
	var zoom: float = 70.0 / game.scope.fov if game.scoped else 19.0 / game.overhead.size
	if game.scoped:
		status_text.text = game.combat_view_label()
	elif game.pad_id >= 0:
		status_text.text = "OVERHEAD  •  Left stick to move"
	else:
		status_text.text = "OVERHEAD  •  Drag to move" if game.touch_mode else "OVERHEAD   /   %.1f×" % zoom
	_refresh_ability()
	reticle.visible = game.scoped
	reticle.preset = reticle_style
	reticle.ink = reticle_ink
	reticle.shoulder_on = game.shoulder_clear
	reticle.shield_on = game.shield_left > 0
	reticle.has_lock = game.aim_lock
	reticle.hit_on = not reduce_flash and game.hit_feedback > 0
	reticle.aim_screen = Vector2.INF
	if game.scoped and game.shoulder_clear:
		var available := get_viewport().get_visible_rect().grow(-30)
		var projected: Vector2 = game.shoulder.unproject_position(game.aim_point)
		reticle.aim_screen = projected.clamp(available.position, available.end)
	reticle.queue_redraw()
	var pause_caption := "Pause"
	if game.scoped and not game.touch_mode:
		pause_caption = "Release RMB" if game.scope_mouse_held else "LB: return" if game.pad_id >= 0 else "Q: return"
	extract_hint.visible = game.run_format == game.ENDLESS and game.waves_cleared > 0 and pause_caption == "Pause"
	if pause_button.text != pause_caption:
		pause_button.text = pause_caption
	pause_button.disabled = game.scoped and not game.touch_mode
	notice_text.text = game.feedback if game.feedback_time > 0 else ""
	notice_text.visible = not big_notices or not notice_text.text.is_empty()
	# No synchronous GPU readback on RMB transitions.
	var flash: float = clampf(game.transition / 0.07, 0.0, 1.0)
	var damage: float = game.damage_flash / 0.32
	overlay.color = Color(0.82, 0.1, 0.35, damage * 0.24) if damage > flash else Color(0.10, 0.64, 0.44, flash * 0.14)
	if reduce_flash:
		overlay.color.a = 0

# Controller focus is separate from keyboard/GUI focus. Only real button-down
# edges activate a selection; releases cannot trigger the next screen.
var pad_focus: Control
var pad_frame: Panel
var pad_guidance: Label
var pad_help := ""

func hide_pad_focus() -> void:
	if is_instance_valid(pad_frame):
		pad_frame.hide()
		pad_frame.queue_free()
	pad_frame = null
	pad_focus = null
	if is_instance_valid(pad_guidance):
		pad_guidance.text = pad_help

func _pad_controls() -> Array[Control]:
	var items: Array[Control] = []
	if not is_instance_valid(menu) or page == "loading":
		return items
	var surface: Control = menu
	if page == "characters":
		var drill := menu.find_child("RelayDrill", true, false) as Control
		if is_instance_valid(drill) and drill.is_visible_in_tree():
			surface = drill
	for item in surface.find_children("*", "Control", true, false):
		if not item.is_visible_in_tree() or item.is_queued_for_deletion():
			continue
		if (item is BaseButton and not item.disabled) or (item is HSlider and item.editable):
			items.append(item)
	return items

func _pad_mark(item: Control) -> void:
	hide_pad_focus()
	if is_instance_valid(pad_guidance):
		pad_guidance.text = "D-pad: move    A: choose    B: back"
	pad_focus = item
	if page == "settings" and settings_body.is_ancestor_of(item):
		settings_body.ensure_control_visible(item)
	pad_frame = Panel.new()
	pad_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad_frame.z_index = 8
	var outline := _style(Color.TRANSPARENT, Color.WHITE, 3)
	outline.set_content_margin_all(0)
	outline.draw_center = false
	pad_frame.add_theme_stylebox_override("panel", outline)
	item.add_child(pad_frame)
	pad_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Keep the whole outline inside scroll clipping at the first/last row.
	if page == "settings" and settings_body.is_ancestor_of(item):
		return
	pad_frame.offset_left = -3
	pad_frame.offset_top = -3
	pad_frame.offset_right = 3
	pad_frame.offset_bottom = 3

func pad_menu(key: int) -> void:
	var choices := _pad_controls()
	if key == JOY_BUTTON_B:
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		choices = _pad_controls()
		if not choices.is_empty():
			_pad_mark(choices[0])
		return
	if choices.is_empty():
		return
	var index := choices.find(pad_focus) if is_instance_valid(pad_focus) else -1
	if index < 0:
		_pad_mark(choices[0])
		return
	var forward := key == JOY_BUTTON_DPAD_RIGHT or key == JOY_BUTTON_DPAD_DOWN
	var step := 1 if forward else -1
	var horizontal := key == JOY_BUTTON_DPAD_LEFT or key == JOY_BUTTON_DPAD_RIGHT
	if pad_focus is HSlider and horizontal:
		var slider := pad_focus as HSlider
		slider.value += step * slider.step
	elif pad_focus is OptionButton and (horizontal or key == JOY_BUTTON_A):
		var option := pad_focus as OptionButton
		option.select(posmod(option.selected + (1 if key == JOY_BUTTON_A else step), option.item_count))
		option.item_selected.emit(option.selected)
	elif key == JOY_BUTTON_A:
		var button := pad_focus as BaseButton
		if not is_instance_valid(button):
			return
		if button.toggle_mode:
			button.button_pressed = true if button.button_group else not button.button_pressed
		button.pressed.emit()
		choices = _pad_controls()
		if not choices.is_empty() and (not is_instance_valid(pad_focus) or not choices.has(pad_focus)):
			_pad_mark(choices[0])
	else:
		_pad_mark(choices[posmod(index + step, choices.size())])

func _unhandled_key_input(event: InputEvent) -> void:
	if game.state != "pause" or page not in ["pause", "pause_controls"]:
		return
	if game.pad_focus_lost or game.pad_suspended or not event is InputEventKey:
		return
	if not event.pressed or event.echo or event.ctrl_pressed or event.meta_pressed or event.alt_pressed:
		return
	if event.keycode == KEY_H or (page == "pause_controls" and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		show_page("pause_controls" if page == "pause" else "pause")

func show_page(name: String) -> void:
	hide_pad_focus()
	page = name
	hud.visible = name == "play"
	if is_instance_valid(menu):
		root.remove_child(menu)
		menu.queue_free()
		menu = null
	if name == "play":
		location_text.text = game.active_map.name
		location_text.add_theme_color_override("font_color", game.active_map.accent)
		return
	menu = Control.new()
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if name == "loading":
		var loading := LoadingScreen.new()
		menu.add_child(loading)
		var briefing := str(game.story_beat().get("briefing", ""))
		if game.sprint:
			briefing = "Reverse Sprint   /   Link 3, 2, 1 in 30 seconds." if game.reverse_sprint else "Relay Sprint   /   Link all three in 30 seconds. No enemies or scores."
		elif game.run_format == game.ENDLESS:
			briefing = "Endless   /   Clear a circuit, then pause to extract or keep going."
		loading.setup(game.MAPS[game.map_index].name, game.MAPS[game.map_index].id, briefing)
		return
	if name == "history":
		_build_history()
		return
	if name == "menu":
		_build_title()
		return
	if name == "characters" or name == "maps":
		var selection := Selection.new()
		menu.add_child(selection)
		selection.setup(self, name == "characters")
		return
	var scrim := ColorRect.new()
	scrim.color = Color(0.025, 0.03, 0.058, 0.68 if name == "menu" else 0.8)
	menu.add_child(scrim)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if name == "sweep":
		var sweep := preload("res://scripts/practice/signal_sweep.gd").new()
		menu.add_child(sweep)
		sweep.setup(self)
		return
	if name == "memory":
		var exercise := preload("res://scripts/practice/signal_memory.gd").new()
		menu.add_child(exercise)
		exercise.setup(self)
		return
	if name == "defeat" or name == "victory":
		_build_results(name == "victory")
		return
	var width := 840.0 if name == "settings" else 574.0 if name in ["controls", "pause_controls"] else 412.0
	var height := 626.0 if name == "settings" else 560.0 if name in ["controls", "pause_controls"] else 365.0
	if name == "pause" and not game.sprint and game.run_format == game.ENDLESS:
		width = 600.0
		height = 568.0 if game.touch_mode else 478.0
	var content := _panel(menu, Vector2(0.5, 0.5), Rect2(-width / 2, -height / 2, width, height))
	# Preserve touch target sizes when the settings header adds height.
	content.add_theme_constant_override("separation", 5 if name == "settings" and game.touch_mode else 9)
	match name:
		"pause":
			var endless: bool = not game.sprint and game.run_format == game.ENDLESS
			content.add_child(_label("Paused", 35))
			if endless:
				content.add_child(_label("ENDLESS   /   CIRCUIT %02d   /   %d CLEARED" % [game.wave_index, game.waves_cleared], 16, CYAN))
			content.add_child(_button("Resume", game.resume_game, true))
			if endless:
				var extract := _button("Extract", game.extract_run)
				if not game.can_extract():
					extract.disabled = true
					extract.text = "Extract after clearing circuit 1"
					extract.add_theme_color_override("font_disabled_color", MUTED)
					extract.add_theme_stylebox_override("disabled", _style(INK, Color("#395767")))
				content.add_child(extract)
				var charge := _button("Use charge  /  −2s Dash & Shield", game.claim_field_charge)
				charge.name = "FieldCharge"
				if not game.can_claim_charge():
					charge.disabled = true
					charge.add_theme_color_override("font_disabled_color", MUTED)
					charge.add_theme_stylebox_override("disabled", _style(INK, Color("#395767")))
					if game.waves_cleared == 0:
						charge.text = "Field charge after circuit 1"
					elif game.has_field_charge():
						charge.text = "Charge held  /  Both ready"
					else:
						charge.text = "Charge used  /  Clear to refill"
				var summary := "1 CHARGE   /   CHOOSE ONE" if game.has_field_charge() else "NO CHARGE AVAILABLE"
				content.add_child(_label("%s      •      HP %d / 100" % [summary, game.health], 16, CYAN))
				var choices := HBoxContainer.new()
				choices.add_theme_constant_override("separation", 12)
				content.add_child(choices)
				charge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				choices.add_child(charge)
				var gain := mini(game.FIELD_PATCH, 100 - game.health)
				var patch := _button("Patch up  /  +%d HP" % gain, game.patch_field_charge)
				patch.name = "FieldPatch"
				patch.custom_minimum_size.x = 208
				if not game.can_patch_charge():
					patch.disabled = true
					patch.add_theme_color_override("font_disabled_color", MUTED)
					patch.add_theme_stylebox_override("disabled", _style(INK, Color("#395767")))
					patch.text = "Patch  /  Full HP" if game.health >= 100 else "Patch unavailable"
				choices.add_child(patch)
			content.add_child(_button("Restart", game.start))
			var tools := HBoxContainer.new()
			tools.add_theme_constant_override("separation", 12)
			content.add_child(tools)
			var settings_link := _button("Settings", func(): _open_settings("pause"))
			var help_link := _button("Controls" if game.touch_mode else "Controls  [H]", func(): show_page("pause_controls"))
			for link in [settings_link, help_link]:
				link.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				tools.add_child(link)
			content.add_child(_button("Main menu", game.main_menu))
			content.add_child(_button("Exit game", func(): get_tree().quit()))
		"controls", "pause_controls":
			var paused := name == "pause_controls"
			content.add_child(_label("Paused   /   Controls" if paused else "Controls", 34))
			var lines := ["Drag to move or use WASD on a keyboard.", "Tap Scope to enter your selected combat view.", "Swipe to aim; tap the field to fire.", "Tap Overhead to run again.", "Dash on the ground. Shield in the scope.", "Walk across a mint cross to recover health."] if game.touch_mode else ["Move with WASD or the cursor in overhead", "Tap Q to switch views, or hold right-click", "Release right-click to return overhead", "F or left-click to interact or fire", "Scroll to zoom; G marks or clears a waypoint", "Space or middle-click to dash or shield", "Escape or Mouse Back pauses the run"]
			for line in lines:
				content.add_child(_label(line, 18, MUTED))
			content.add_child(_label("GAMEPAD   /   MENU & PLAY", 16, CYAN))
			content.add_child(_label("Left stick: move     Right stick: look     LB: switch view", 17))
			content.add_child(_label("RB: use nearby station or fire     A / South: dash or shield", 17))
			content.add_child(_label("Start: pause or resume    D-pad: move    A: select    B: back", 17))
			if paused:
				content.add_child(_label("B to go back" if game.touch_mode else "Esc, H or B to go back", 16, MUTED))
				content.add_child(_button("Back to pause", func(): show_page("pause"), true))
				return
			var exercises := HBoxContainer.new()
			exercises.add_theme_constant_override("separation", 12)
			content.add_child(exercises)
			for link: Button in [_button("Signal memory", func(): show_page("memory")), _button("Signal sweep", func(): show_page("sweep")), _button("Back", func(): show_page("menu"), true)]:
				link.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				exercises.add_child(link)
		"settings":
			_build_settings(content)

func _results_tile(row: HBoxContainer, title: String, result: String, color: Color, pace := "") -> void:
	var tile := PanelContainer.new()
	tile.add_theme_stylebox_override("panel", _style(PANEL, Color("#395767")))
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(tile)
	var labels := VBoxContainer.new()
	labels.add_theme_constant_override("separation", 1)
	tile.add_child(labels)
	labels.add_child(_label(title, 14, MUTED))
	labels.add_child(_label(result, 25, color))
	if not pace.is_empty():
		labels.add_child(_label(pace, 15, CYAN))

func _build_results(won: bool) -> void:
	if game.sprint:
		var sector: String = game.active_map.id
		var summary := _panel(menu, Vector2(0.5, 0.5), Rect2(-316, -272, 632, 544))
		summary.name = "SprintSummary"
		summary.add_theme_constant_override("separation", 12)
		if game.no_guide:
			summary.add_child(_label("NO GUIDE PRACTICE   /   " + game.active_map.name.to_upper(), 17, CYAN))
			summary.add_child(_label("Finished in %.3fs" % game.elapsed if won else "Time up   /   30.000s", 34))
			summary.add_child(_label("%d / 3 linked   •   No records saved" % game.relay_stage, 19, MUTED))
			summary.add_child(_button("Retry no guide", game.practice_without_guide, true))
			summary.add_child(_button("Sector select", _results_to_maps))
			return
		var times: RefCounted = game.reverse_records if game.reverse_sprint else game.sprint_records
		summary.add_child(_label(("REVERSE SPRINT   /   " if game.reverse_sprint else "RELAY SPRINT   /   ") + game.active_map.name.to_upper(), 17, CYAN))
		summary.add_child(_label(times.medal(times.result) + "   /   " + times.display(times.result) if won else "Time up   /   30.000s", 34))
		summary.add_child(_label("%d / 3 linked    •    %s" % [game.relay_stage, times.feedback], 19, CYAN if won else LILAC))
		var split := HBoxContainer.new()
		split.add_theme_constant_override("separation", 12)
		summary.add_child(split)
		_results_tile(split, "PREVIOUS BEST", times.display(times.previous), WHITE)
		_results_tile(split, "SECTOR BEST", times.display(times.best(sector)), CYAN)
		if not game.sprint_reference.is_empty() and not game.sprint_splits.is_empty():
			summary.add_child(_label("Cumulative times vs last attempt on this route", 15, MUTED))
		var legs := HBoxContainer.new()
		legs.name = "SprintSplits"
		legs.add_theme_constant_override("separation", 10)
		summary.add_child(legs)
		for i in 3:
			var reached: bool = i < game.sprint_splits.size()
			var heading := "RELAY %d" % (3 - i if game.reverse_sprint else i + 1)
			if reached:
				heading += "   +%.3fs" % (game.sprint_leg_ms(i) / 1000.0)
			var stamp: String = times.display(game.sprint_splits[i]) if reached else "Unlinked"
			_results_tile(legs, heading, stamp, WHITE if reached else MUTED, game.sprint_pace(i))
		summary.add_child(_label(times.goal(sector), 20, LILAC))
		var practice := "Practice only. No ranked points or run history."
		if not game.daily_sprint_date.is_empty():
			practice = "Daily Sprint  /  %s UTC  •  Local route best only" % game.daily_sprint_date
		summary.add_child(_label(practice, 16, MUTED))
		var retries := HBoxContainer.new()
		retries.add_theme_constant_override("separation", 12)
		summary.add_child(retries)
		var retry := _button("Retry sprint", game.start, true)
		retry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		retries.add_child(retry)
		if game.can_retry_ghost():
			var ghost := _button("Retry with ghost", game.start.bind(true))
			ghost.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ghost.add_theme_color_override("font_color", Color("#ff94c3"))
			retries.add_child(ghost)
		if game.daily_sprint_date.is_empty():
			var practice_button := _button("No guide • practice", game.practice_without_guide)
			practice_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			retries.add_child(practice_button)
		summary.add_child(_button("Sector select", _results_to_maps))
		return
	# Read the finished run once, not the user's choices for the next deployment.
	var center := CenterContainer.new()
	menu.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := PanelContainer.new()
	frame.name = "Debrief"
	frame.custom_minimum_size.x = 748
	var accent := CYAN if won else LILAC
	var paper := _style(INK, accent)
	paper.border_width_top = 4
	paper.content_margin_top = 20
	paper.content_margin_bottom = 20
	paper.content_margin_left = 24
	paper.content_margin_right = 24
	frame.add_theme_stylebox_override("panel", paper)
	center.add_child(frame)
	var report := VBoxContainer.new()
	report.add_theme_constant_override("separation", 12)
	frame.add_child(report)
	var difficulty: String = game._difficulty_label().to_upper()
	report.add_child(_label("%s   /   %s   /   AFTER ACTION" % [game.active_map.name.to_upper(), difficulty], 16, accent))
	var heading := HBoxContainer.new()
	report.add_child(heading)
	var endless: bool = game.run_format == game.ENDLESS
	var success := "Extracted" if endless else "Dispatch complete"
	var title := _label(success if won else "Signal lost", 35)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_child(_label("%06d  SCORE" % game.score, 28, CYAN))
	var rank: String = ["UNRANKED", "BRONZE", "SILVER", "GOLD"][game.rank_index]
	if endless:
		rank = "ENDLESS   /   CIRCUITS CLEARED  %d" % game.waves_cleared
	elif game.run_difficulty != 0:
		rank = "NO RANKS IN " + difficulty
	var record := "NEW SECTOR BEST" if game.score > game.previous_run_best else "SECTOR BEST"
	report.add_child(_label("%s   /   %s  %06d" % [rank, record, game.best_score], 17, MUTED))
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 10)
	report.add_child(stats)
	var accuracy := "No shots" if game.run_shots == 0 else "%d%%" % roundi(game.run_hits * 100.0 / game.run_shots)
	_results_tile(stats, "TAKEDOWNS", str(game.run_kills), WHITE)
	_results_tile(stats, "ACCURACY", accuracy, WHITE)
	_results_tile(stats, "VIEW SWITCHES", str(game.run_switches), WHITE)
	var seconds := int(game.elapsed)
	# Endless resets the live 0/3 counter after every interceptor. The debrief
	# covers the entire run, including links made in an incomplete final circuit.
	var links := "TOTAL RELAYS  %d" % (game.waves_cleared * 3 + game.relay_stage) if endless else "RELAYS  %d/3" % game.relay_stage
	report.add_child(_label("TIME  %02d:%02d    /    HAZARD  %d    /    %s    /    HITS  %d/%d" % [
		seconds / 60, seconds % 60, game.heat_level, links, game.run_hits, game.run_shots], 16, MUTED))
	var finale: String = str(game.story_beat().get("victory", "")) if won and not endless else ""
	if not finale.is_empty():
		var note := _label(finale, 17, LILAC)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		report.add_child(note)
	_add_rematches(report)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	report.add_child(actions)
	for button: Button in [_button("Restart", game.start, true), _button("Sector select", _results_to_maps), _button("Main menu", game.main_menu), _button("Exit game", func(): get_tree().quit())]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(button)

func _add_rematches(report: VBoxContainer) -> void:
	if game.challenge >= 0:
		var value: int = game.challenge_progress()
		var met: bool = value >= game.challenge_target
		var verdict := "GOAL MET" if met else "GOAL MISSED"
		var result := "Achieved: %d" % value
		if game.challenge == game.TIMED_REMATCH:
			var time := ceilf(maxf(0.0, game.elapsed - 0.000001) * 100.0) / 100.0
			result = "Time: %.2fs" % time
		report.add_child(_label("%s   /   %s   /   %s" % [verdict, game.challenge_goal(), result], 18, CYAN if met else LILAC))
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 10)
	report.add_child(strip)
	strip.add_child(_label("REMATCH", 15, MUTED))
	var offers := ["Link 2 relays", "3 takedowns", "Beat %d points" % game.score, game.timed_rematch_goal()]
	for i in offers.size():
		var button := _button(offers[i], game.take_challenge.bind(i))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		strip.add_child(button)

func _results_to_maps() -> void:
	if page not in ["defeat", "victory"]:
		return
	game.main_menu("maps")

func _history_line(parent: VBoxContainer, fields: Array, tint: Color, header := false) -> void:
	var strip := HBoxContainer.new()
	strip.custom_minimum_size.y = 32 if header else 40
	strip.add_theme_constant_override("separation", 12)
	parent.add_child(strip)
	for i in fields.size():
		var cell := _label(str(fields[i]), 15 if header else 18, MUTED if header else (tint if i == 4 else WHITE))
		cell.custom_minimum_size.x = [190, 210, 110, 116, 120, 118][i]
		cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if i == 5 else HORIZONTAL_ALIGNMENT_LEFT
		strip.add_child(cell)

# Filters operate on the validated local snapshot. Never sort, rewrite or
# reload the save while the player browses. Keep controls alive for pad focus.
func _filter_history(rows: Array, lines: Array[Control], result: Button, sector_filter: Button, note: Label, empty: Label) -> void:
	var outcome := int(result.get_meta("filter", 0))
	var area := int(sector_filter.get_meta("filter", 0))
	result.text = ["All results", "Complete", "Extracted", "Defeat"][outcome]
	sector_filter.text = "All sectors" if area == 0 else game.MAPS[area - 1].name
	var count := 0
	for i in rows.size():
		var row: Dictionary = rows[i]
		var category := (2 if int(row.format) == game.ENDLESS else 1) if row.won else 3
		lines[i].visible = (outcome == 0 or outcome == category) and (area == 0 or row.sector == game.MAPS[area - 1].id)
		if lines[i].visible:
			count += 1
	empty.visible = count == 0
	var source := "Last run not saved. Previous runs" if game.history_error else "On this device  /  Newest first"
	note.text = "%s  /  UTC  /  %d of %d shown" % [source, count, rows.size()]

func _cycle_history(heading: HBoxContainer, index: int, count: int) -> void:
	var control := heading.get_child(index)
	control.set_meta("filter", (int(control.get_meta("filter", 0)) + 1) % count)

# Keep the history snapshot and its filters mounted underneath the times view.
func close_sprint_times() -> void:
	if page != "sprint_times":
		return
	hide_pad_focus()
	page = "history"
	menu.get_node("SprintTimes").hide()
	menu.get_node("Archive").show()

func _open_sprint_times() -> void:
	hide_pad_focus()
	page = "sprint_times"
	menu.get_node("Archive").hide()
	if menu.has_node("SprintTimes"):
		menu.get_node("SprintTimes").show()
		return
	var panel := _panel(menu, Vector2(0.5, 0.5), Rect2(-405, -224, 810, 448))
	panel.get_parent().name = "SprintTimes"
	panel.add_theme_constant_override("separation", 12)
	var heading := HBoxContainer.new()
	panel.add_child(heading)
	var title := _label("Sprint personal bests", 30)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_child(_button("Back", close_sprint_times, true))
	panel.add_child(_label("ON THIS DEVICE    /    Fastest finish in each direction", 16, MUTED))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	panel.add_child(grid)
	for caption in ["SECTOR", "ORIGINAL   1 → 2 → 3", "REVERSE   3 → 2 → 1"]:
		var column := _label(caption, 16, CYAN)
		column.custom_minimum_size.x = 226
		grid.add_child(column)
	for sector: Dictionary in game.MAPS:
		var name_cell := _label(sector.name, 20, sector.accent)
		name_cell.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_cell.custom_minimum_size.y = 48
		grid.add_child(name_cell)
		for times in [game.sprint_records, game.reverse_records]:
			var best: int = times.best(sector.id)
			var result := _label("Not yet set", 18, MUTED)
			if best > 0:
				var medal: String = times.medal(best)
				result.text = "%s   /   %s" % [times.display(best), medal]
				result.add_theme_color_override("font_color", {"Gold": LILAC, "Silver": WHITE, "Bronze": Color("#eba880")}.get(medal, MUTED))
			result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			result.add_theme_stylebox_override("normal", _style(PANEL, Color("#395767")))
			grid.add_child(result)
	panel.add_child(_label("Gold: 8s or less     /     Silver: 14s or less     /     Bronze: under 30s", 17, MUTED))

func _build_history() -> void:
	var panel := _panel(menu, Vector2(0.5, 0.5), Rect2(-496, -285, 992, 570))
	panel.name = "RecentRuns"
	panel.get_parent().name = "Archive"
	panel.add_theme_constant_override("separation", 6)
	var heading := HBoxContainer.new()
	panel.add_child(heading)
	var title := _label("Recent runs", 32)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_theme_constant_override("separation", 10)
	var rows: Array = game.RunHistory.read(game.MAPS)
	var note := _label("Last run not saved." if game.history_error else "On this device  /  UTC", 17, LILAC if game.history_error else MUTED)
	panel.add_child(note)
	var back := _button("Back", func(): show_page("menu"), true)
	var times_button := _button("Sprint times", _open_sprint_times)
	if rows.is_empty():
		heading.add_child(times_button)
		heading.add_child(back)
		panel.add_child(_label("Finish a mission or an Endless run to see it here.", 21, CYAN))
		return
	var lines: Array[Control] = []
	var empty := _label("No runs match these filters. Select Reset to see every run.", 21, CYAN)
	var result := _button("All results", func(): _cycle_history(heading, 1, 4))
	var sector_filter := _button("All sectors", func(): _cycle_history(heading, 2, game.MAPS.size() + 1))
	var apply := _filter_history.bind(rows, lines, result, sector_filter, note, empty)
	result.pressed.connect(apply)
	sector_filter.pressed.connect(apply)
	result.custom_minimum_size.x = 154
	sector_filter.custom_minimum_size.x = 211
	heading.add_child(result)
	heading.add_child(sector_filter)
	heading.add_child(_button("Reset", func():
		result.set_meta("filter", 0)
		sector_filter.set_meta("filter", 0)
		apply.call()))
	heading.add_child(times_button)
	heading.add_child(back)
	_history_line(panel, ["DATE / UTC", "SECTOR", "FORMAT", "DIFFICULTY", "RESULT", "SCORE"], MUTED, true)
	for row: Dictionary in rows:
		var sector := ""
		for arena: Dictionary in game.MAPS:
			if arena.id == row.sector:
				sector = arena.name
				break
		var endless: bool = int(row.format) == game.ENDLESS
		var outcome := ("Extracted" if endless else "Complete") if row.won else "Defeat"
		_history_line(panel, [Time.get_datetime_string_from_unix_time(int(row.time), true).left(16), sector,
			"Endless" if endless else "Mission", game.RUN_PROFILES[int(row.difficulty)].label,
			outcome, "%06d" % int(row.score)], CYAN if row.won else LILAC)
		lines.append(panel.get_child(-1) as Control)
	panel.add_child(empty)
	apply.call()

func _build_title() -> void:
	var print_layer := PrintLayer.new()
	print_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(print_layer)
	print_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	print_layer.resized.connect(print_layer.queue_redraw)
	var title := _panel(menu, Vector2(0.5, 0.5), Rect2(-520, -242, 510, 485))
	title.add_theme_constant_override("separation", 10)
	var mark := TextureRect.new()
	mark.texture = load("res://viewbreak_logo.svg")
	mark.custom_minimum_size = Vector2(0, 145)
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_child(_label("COURIER DISPATCH    /    OFFLINE ARCADE", 16, LILAC))
	title.add_child(mark)
	title.add_child(_label("Find the route from above.", 29, WHITE))
	var device_hint := _label("Drag to run. Tap Scope to fight." if game.touch_mode else "Move to run. Hold right-click to fight.", 19, MUTED)
	pad_guidance = device_hint
	pad_help = device_hint.text
	title.add_child(device_hint)
	title.add_child(_button("Play", func(): show_page("characters"), true))
	var archives := HBoxContainer.new()
	archives.add_theme_constant_override("separation", 10)
	title.add_child(archives)
	for link: Button in [_button("Field controls", func(): show_page("controls")), _button("Recent runs", func(): show_page("history"))]:
		link.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		archives.add_child(link)
	title.add_child(_button("Settings", func(): _open_settings("menu")))
	if not game.touch_mode:
		title.add_child(_button("Exit", func(): get_tree().quit()))
	var briefing := _panel(menu, Vector2(0.5, 0.5), Rect2(16, -242, 504, 485))
	briefing.add_theme_constant_override("separation", 14)
	briefing.add_child(_label("01  /  SURVIVAL PROTOCOL", 17, LILAC))
	briefing.add_child(_label("Fight it at street level.", 31))
	var poster := TextureRect.new()
	poster.texture = load("res://assets/viewbreak/ui/dispatch.webp")
	poster.custom_minimum_size = Vector2(0, 257)
	poster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	poster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	poster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	briefing.add_child(poster)
	briefing.add_child(_label("4 SECTORS   /   10 SURVIVORS", 18, CYAN))
	briefing.add_child(_label("Link three relays. Defeat the interceptor.", 18, MUTED))

func _open_settings(back: String) -> void:
	settings_back = back
	show_page("settings")

func _slider(parent: VBoxContainer, title: String, low: float, high: float, current: float, action: Callable) -> void:
	var label := _label("%s   %.2f" % [title, current], 17, MUTED)
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = 0.05
	slider.value = current
	slider.custom_minimum_size.y = 20
	slider.value_changed.connect(func(value: float):
		label.text = "%s   %.2f" % [title, value]
		action.call(value))
	parent.add_child(slider)

func _select(parent: VBoxContainer, title: String, options: Array, selected: int, action: Callable) -> void:
	parent.add_child(_label(title, 16, MUTED))
	var option := OptionButton.new()
	option.custom_minimum_size.y = 34
	for value in options:
		option.add_item(value)
	option.select(selected)
	option.item_selected.connect(action)
	parent.add_child(option)

func _look_options(content: VBoxContainer) -> void:
	var profiles := HBoxContainer.new()
	content.add_child(profiles)
	var group := ButtonGroup.new()
	var hints := ["Standard on both axes", "40% less vertical turn", "50% more horizontal turn"]
	var caption := _label(hints[game.look_response], 15, CYAN)
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for index in 3:
		var choice := _button(["Direct", "Steady", "Sweep"][index], func():
			game.look_response = index
			caption.text = hints[index])
		choice.toggle_mode = true
		choice.button_group = group
		choice.button_pressed = game.look_response == index
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		profiles.add_child(choice)
	var row := HBoxContainer.new()
	content.add_child(row)
	row.add_child(caption)
	var invert := CheckButton.new()
	invert.text = "Invert Y"
	invert.custom_minimum_size = Vector2(126, 46 if game.touch_mode else 32)
	invert.button_pressed = game.invert_y
	invert.toggled.connect(func(enabled): game.invert_y = enabled)
	row.add_child(invert)

func _fit_settings() -> void:
	if page != "settings" or not is_instance_valid(settings_body):
		return
	var panel: Control = settings_body.get_parent().get_parent()
	# Preserve the normal 720p layout including the expanded touch stack.
	var natural := 654.0 if game.touch_mode else 626.0
	var compact := root.size.y < natural + 16.0
	var height := minf(natural, root.size.y - 16.0)
	var width := 880.0 if compact else 840.0
	var top := -313.0 if root.size.y >= 700.0 else -height * 0.5
	_pin(panel, Vector2(0.5, 0.5), Rect2(-width * 0.5, top, width, height))
	if compact:
		for item in _pad_controls():
			item.focus_mode = Control.FOCUS_ALL
	if is_instance_valid(pad_focus) and settings_body.is_ancestor_of(pad_focus):
		settings_body.call_deferred("ensure_control_visible", pad_focus)

func _build_settings(frame: VBoxContainer) -> void:
	var heading := HBoxContainer.new()
	frame.add_child(heading)
	var title := _label("Settings", 32)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var hint := _label("Fewer sparks", 16, MUTED)
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_child(hint)
	var fx := CheckButton.new()
	fx.text = "Lower FX"
	fx.custom_minimum_size.y = 48 if game.touch_mode else 38
	fx.button_pressed = lower_fx
	fx.toggled.connect(func(enabled): lower_fx = enabled)
	heading.add_child(fx)
	if game.touch_mode:
		var saver := CheckButton.new()
		saver.text = "Battery saver: 30 FPS"
		saver.tooltip_text = "Limit display frames only. Physics and timers stay unchanged."
		saver.custom_minimum_size.y = 48
		saver.button_pressed = battery_saver
		saver.toggled.connect(func(enabled):
			battery_saver = enabled
			_apply_presentation_limit())
		heading.add_child(saver)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 32)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_body = ScrollContainer.new()
	settings_body.name = "SettingsBody"
	settings_body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	settings_body.follow_focus = true
	settings_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_body.get_v_scroll_bar().custom_minimum_size.x = 32 if game.touch_mode else 20
	frame.add_child(settings_body)
	settings_body.add_child(columns)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 6)
	columns.add_child(content)
	var access := VBoxContainer.new()
	access.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	access.add_theme_constant_override("separation", 4)
	columns.add_child(access)
	_select(content, "Combat camera", ["First person", "Third person"], game.combat_view, func(index):
		game.set_combat_view(index))
	_slider(content, "Aim sensitivity", 0.2, 2.5, game.look_sensitivity, func(value): game.look_sensitivity = value)
	_look_options(content)
	_slider(content, "Movement sensitivity", 0.4, 2.5, game.move_sensitivity, func(value): game.move_sensitivity = value)
	if not game.touch_mode:
		_slider(content, "Movement dead zone", 0.2, 2.0, game.dead_zone, func(value): game.dead_zone = value)
	var devices := HBoxContainer.new()
	devices.add_theme_constant_override("separation", 6)
	content.add_child(devices)
	var quality := VBoxContainer.new()
	var pad := VBoxContainer.new()
	var speed := VBoxContainer.new()
	for column in [quality, pad, speed]:
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation", 6)
		devices.add_child(column)
	_select(pad, "Pad dead zone", ["Tight   14%", "Default   22%", "Wide   32%"], game.pad_zone, func(index):
		game.pad_zone = index
		game.pad_pending.clear())
	_select(speed, "Pad look", ["Gentle", "Default", "Fast"], game.pad_speed, func(index): game.pad_speed = index)
	_select(quality, "Graphics", ["Performance", "Quality"], graphics, func(index):
		graphics = index
		_apply_graphics())
	var actions := HBoxContainer.new()
	var timers := CheckButton.new()
	timers.text = "Both timers"
	timers.tooltip_text = "Show Dash and Shield recovery times together"
	timers.button_pressed = both_timers
	timers.toggled.connect(func(enabled): both_timers = enabled)
	if game.touch_mode:
		var left := CheckButton.new()
		left.text = "Action buttons on left"
		left.button_pressed = left_handed
		left.toggled.connect(func(enabled):
			left_handed = enabled
			_layout_touch())
		content.add_child(actions)
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(left)
		content.add_child(_label("Action button size", 16, MUTED))
		var sizes := HBoxContainer.new()
		var sizes_group := ButtonGroup.new()
		content.add_child(sizes)
		for i in ACTION_SIZES.size():
			var preset := _button(["Compact", "Default", "Large"][i], func():
				action_size = i
				_layout_touch())
			preset.focus_mode = Control.FOCUS_ALL
			preset.toggle_mode = true
			preset.button_group = sizes_group
			preset.button_pressed = i == action_size
			preset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			preset.custom_minimum_size.y = 46
			sizes.add_child(preset)
		var opacity_row := HBoxContainer.new()
		content.add_child(opacity_row)
		var cycle_alpha := _button("", func():
			action_opacity = (action_opacity + 1) % ACTION_ALPHA.size()
			_apply_action_alpha()
			(opacity_row.get_child(0) as Button).text = "Button opacity: %d%%" % roundi(ACTION_ALPHA[action_opacity] * 100))
		cycle_alpha.focus_mode = Control.FOCUS_ALL
		cycle_alpha.text = "Button opacity: %d%%" % roundi(ACTION_ALPHA[action_opacity] * 100)
		cycle_alpha.custom_minimum_size.y = 46
		cycle_alpha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		opacity_row.add_child(cycle_alpha)
		# A light swatch behind the actual idle style previews bright terrain.
		var terrain := ColorRect.new()
		terrain.color = Color("#b5c4b8")
		terrain.custom_minimum_size.x = 112
		opacity_row.add_child(terrain)
		var sample := _label("Dash", 18)
		sample.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sample.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sample.add_theme_stylebox_override("normal", mobile_ability.get_theme_stylebox("normal"))
		terrain.add_child(sample)
		sample.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		_select(content, "Window resolution", ["1024 × 576", "1280 × 720", "1600 × 900", "1920 × 1080"], resolution_index, func(index):
			resolution_index = index
			_apply_window())
		var fullscreen := CheckButton.new()
		fullscreen.text = "Fullscreen"
		fullscreen.button_pressed = full
		fullscreen.toggled.connect(func(enabled):
			full = enabled
			_apply_window())
		content.add_child(actions)
		fullscreen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(fullscreen)
	actions.add_child(timers)
	access.add_child(_label("VISIBILITY   /   RETICLE", 16, CYAN))
	var samples := HBoxContainer.new()
	samples.add_theme_constant_override("separation", 2)
	access.add_child(samples)
	var marks: Array[ScopeMarks] = []
	for locked in [false, true]:
		var swatch := ColorRect.new()
		swatch.color = Color("#162338") if not locked else Color("#a9b6b0")
		swatch.custom_minimum_size.y = 68
		swatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		samples.add_child(swatch)
		var mark := ScopeMarks.new()
		mark.preview = true
		mark.preset = reticle_style
		mark.ink = reticle_ink
		mark.has_lock = locked
		swatch.add_child(mark)
		mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		marks.append(mark)
	var options := HBoxContainer.new()
	var group := ButtonGroup.new()
	access.add_child(options)
	for index in 3:
		var choice := _button(["Etched", "Bold", "Ring"][index], func():
			reticle_style = index
			for mark in marks:
				mark.preset = index
				mark.queue_redraw())
		choice.toggle_mode = true
		choice.button_group = group
		choice.button_pressed = index == reticle_style
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		options.add_child(choice)
	var palette := HBoxContainer.new()
	access.add_child(palette)
	var ink_names := ["Classic", "Aqua", "Lime"]
	var caption := _label("Clear / Locked", 15, MUTED)
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	palette.add_child(caption)
	var cycle := _button("Ink: " + ink_names[reticle_ink], func():
		reticle_ink = (reticle_ink + 1) % ink_names.size()
		(palette.get_child(1) as Button).text = "Ink: " + ink_names[reticle_ink]
		for mark in marks:
			mark.ink = reticle_ink
			mark.queue_redraw())
	cycle.custom_minimum_size = Vector2(130, 46 if game.touch_mode else 38)
	palette.add_child(cycle)
	var contrast := CheckButton.new()
	contrast.text = "Bold relay"
	contrast.tooltip_text = "White direction arrow on black with an amber border"
	contrast.custom_minimum_size.y = cycle.custom_minimum_size.y
	contrast.button_pressed = bold_relay
	contrast.toggled.connect(func(enabled):
		bold_relay = enabled
		_style_relay())
	palette.add_child(contrast)
	var motion := CheckButton.new()
	motion.text = "Reduce motion"
	motion.custom_minimum_size.y = 48 if game.touch_mode else 38
	motion.button_pressed = reduce_motion
	motion.toggled.connect(func(enabled): reduce_motion = enabled)
	var visibility_row := HBoxContainer.new()
	access.add_child(visibility_row)
	motion.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	visibility_row.add_child(motion)
	var compass := CheckButton.new()
	compass.text = "Relay compass"
	compass.custom_minimum_size.y = motion.custom_minimum_size.y
	compass.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	compass.button_pressed = relay_compass
	compass.toggled.connect(func(enabled): relay_compass = enabled)
	visibility_row.add_child(compass)
	motion.tooltip_text = "Still previews, markers and first-person gear"
	var flash := CheckButton.new()
	flash.text = "Reduce screen flashes"
	flash.button_pressed = reduce_flash
	flash.toggled.connect(func(enabled): reduce_flash = enabled)
	flash.custom_minimum_size.y = motion.custom_minimum_size.y
	var notices := CheckButton.new()
	notices.text = "Large notices"
	notices.custom_minimum_size.y = motion.custom_minimum_size.y
	notices.button_pressed = big_notices
	notices.toggled.connect(func(enabled):
		big_notices = enabled
		_style_notices())
	var feedback_row := HBoxContainer.new()
	access.add_child(feedback_row)
	flash.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feedback_row.add_child(flash)
	feedback_row.add_child(notices)
	var dispatch := CheckButton.new()
	dispatch.text = "Dispatch story"
	dispatch.button_pressed = story_on
	dispatch.toggled.connect(func(enabled): story_on = enabled)
	dispatch.custom_minimum_size.y = motion.custom_minimum_size.y
	var info := HBoxContainer.new()
	access.add_child(info)
	dispatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(dispatch)
	var larger := CheckButton.new()
	larger.text = "Larger text"
	larger.tooltip_text = "Enlarge HP, score, Sprint timer and objective"
	larger.custom_minimum_size.y = motion.custom_minimum_size.y
	larger.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	larger.button_pressed = larger_text
	larger.toggled.connect(func(enabled):
		larger_text = enabled
		_style_core_text())
	info.add_child(larger)
	var toggles := HBoxContainer.new()
	access.add_child(toggles)
	var chime := CheckButton.new()
	chime.text = "Relay chime"
	chime.tooltip_text = "Play a sound when you link a relay"
	chime.button_pressed = game.sound.relay_chime
	chime.toggled.connect(func(enabled): game.sound.relay_chime = enabled)
	chime.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chime.custom_minimum_size.y = motion.custom_minimum_size.y
	toggles.add_child(chime)
	var mute := CheckButton.new()
	mute.text = "Mute sound cues"
	mute.custom_minimum_size.y = motion.custom_minimum_size.y
	mute.button_pressed = game.sound.muted
	mute.toggled.connect(func(enabled):
		game.sound.muted = enabled
		if not enabled:
			game.sound.cue(&"relay"))
	mute.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggles.add_child(mute)
	var readiness := CheckButton.new()
	readiness.text = "Dash and Shield ready sounds"
	readiness.custom_minimum_size.y = motion.custom_minimum_size.y
	readiness.button_pressed = game.sound.readiness
	readiness.toggled.connect(func(enabled): game.sound.readiness = enabled)
	var ready_row := HBoxContainer.new()
	access.add_child(ready_row)
	readiness.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ready_row.add_child(readiness)
	var brief := CheckButton.new()
	brief.text = "Brief"
	brief.tooltip_text = "Halve only the Dash and Shield ready sounds"
	brief.custom_minimum_size.y = motion.custom_minimum_size.y
	brief.button_pressed = game.sound.brief_ready
	brief.toggled.connect(func(enabled): game.sound.brief_ready = enabled)
	ready_row.add_child(brief)
	var cues := HBoxContainer.new()
	access.add_child(cues)
	var levels := ["Soft", "Normal", "Strong"]
	var volume := _button("Volume: " + levels[game.sound.level], func():
		game.sound.level = (game.sound.level + 1) % levels.size()
		(cues.get_child(0) as Button).text = "Volume: " + levels[game.sound.level]
		game.sound.cue(&"relay"))
	var duration := _button("Cues: Long" if game.sound.long_cues else "Cues: Short", func():
		game.sound.long_cues = not game.sound.long_cues
		(cues.get_child(1) as Button).text = "Cues: Long" if game.sound.long_cues else "Cues: Short"
		game.sound.cue(&"relay"))
	for option in [volume, duration]:
		option.custom_minimum_size.y = motion.custom_minimum_size.y
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cues.add_child(option)
	frame.add_child(_button("Done", func():
		_save_settings()
		show_page(settings_back), true))
	menu.resized.connect(_fit_settings, CONNECT_DEFERRED)
	_fit_settings()

func _apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var window := get_window()
	window.mode = Window.MODE_FULLSCREEN if full else Window.MODE_WINDOWED
	if not full:
		var area := DisplayServer.screen_get_usable_rect()
		window.size = dimensions[resolution_index].min(area.size)
		window.position = area.position + (area.size - window.size) / 2

static func _presentation_limit(original: int, enabled: bool) -> int:
	return 30 if enabled and original == 0 else original

func _apply_presentation_limit() -> void:
	if not game.touch_mode or DisplayServer.get_name() == "headless" or "--smoke-test" in OS.get_cmdline_user_args():
		return
	# Godot can strip engine flags from get_cmdline_args. Preserve every
	# existing cap and leave scripted runs alone unless explicitly probed.
	if "--script" in OS.get_cmdline_args() and "--validate-render-cap" not in OS.get_cmdline_user_args():
		return
	for arg in OS.get_cmdline_args():
		if arg.get_slice("=", 0) in ["--fixed-fps", "--max-fps"]:
			return
	if not battery_saver:
		_restore_presentation_limit()
		return
	if _original_limit < 0:
		var target := _presentation_limit(Engine.max_fps, true)
		if target != Engine.max_fps:
			_original_limit = Engine.max_fps
			Engine.max_fps = target

func _restore_presentation_limit() -> void:
	if _original_limit >= 0 and Engine.max_fps == 30:
		Engine.max_fps = _original_limit
	_original_limit = -1

func _exit_tree() -> void:
	_restore_presentation_limit()

func _apply_graphics() -> void:
	get_viewport().msaa_3d = Viewport.MSAA_2X if graphics == 1 else Viewport.MSAA_DISABLED
	get_viewport().scaling_3d_scale = 0.78 if game.touch_mode and graphics == 0 else 1.0
	for light in get_tree().get_nodes_in_group("district_shadows"):
		light.shadow_enabled = graphics == 1

func _save_settings() -> void:
	settings.set_value("camera", "response", game.look_response)
	settings.set_value("camera", "invert_y", game.invert_y)
	settings.set_value("mouse", "look", game.look_sensitivity)
	settings.set_value("mouse", "move", game.move_sensitivity)
	settings.set_value("mouse", "dead_zone", game.dead_zone)
	settings.set_value("gamepad", "zone", game.pad_zone)
	settings.set_value("gamepad", "speed", game.pad_speed)
	settings.set_value("display", "battery_saver", battery_saver)
	settings.set_value("display", "graphics", graphics)
	settings.set_value("display", "resolution", resolution_index)
	settings.set_value("display", "fullscreen", full)
	settings.set_value("display", "big_notices", big_notices)
	settings.set_value("display", "both_timers", both_timers)
	settings.set_value("display", "larger_text", larger_text)
	settings.set_value("display", "reduce_flash", reduce_flash)
	settings.set_value("display", "reduce_motion", reduce_motion)
	settings.set_value("display", "reticle", reticle_style)
	settings.set_value("display", "reticle_ink", reticle_ink)
	settings.set_value("display", "relay_compass", relay_compass)
	settings.set_value("display", "bold_relay", bold_relay)
	settings.set_value("display", "lower_fx", lower_fx)
	settings.set_value("touch", "left_handed", left_handed)
	settings.set_value("touch", "action_size", action_size)
	settings.set_value("touch", "action_opacity", action_opacity)
	settings.set_value("audio", "muted", game.sound.muted)
	settings.set_value("audio", "level", game.sound.level)
	settings.set_value("audio", "brief_ready", game.sound.brief_ready)
	settings.set_value("audio", "relay_chime", game.sound.relay_chime)
	settings.set_value("audio", "readiness", game.sound.readiness)
	settings.set_value("audio", "long_cues", game.sound.long_cues)
	settings.set_value("story", "enabled", story_on)
	settings.set_value("camera", "combat", game.combat_view)
	var result := settings.save(SAVE_PATH)
	if result != OK and not _save_warning_active:
		push_warning("Settings apply this session but could not be saved: " + error_string(result))
	_save_warning_active = result != OK
