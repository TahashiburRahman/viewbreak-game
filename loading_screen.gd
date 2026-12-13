extends Control

const ART := "res://assets/viewbreak/ui/dispatch.webp"
const TEXT := Color("#f2ebd8")
const MUTED := Color("#e1ded3")
const AMBER := Color("#ffbc62")


class Activity extends Control:
	var phase := 0.22


	func _process(delta: float) -> void:
		phase = fmod(phase + delta * 0.95, 1.0)
		queue_redraw()


	func _draw() -> void:
		var y := size.y * 0.5
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.75, 0.7, 0.62, 0.32), 3.0)
		var length := size.x * 0.24
		var x := phase * (size.x + length) - length
		draw_line(Vector2(maxf(x, 0), y), Vector2(minf(x + length, size.x), y),
			Color("#ffbc62"), 4.0)


func setup(map_name: String, sector: String = "digital", briefing: String = "") -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("#0e1113")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sector_art := "res://assets/viewbreak/ui/sector_%s.webp" % sector
	if not ResourceLoader.exists(sector_art):
		sector_art = ART
	if ResourceLoader.exists(sector_art):
		var image := TextureRect.new()
		image.texture = load(sector_art)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(image)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		var logo := TextureRect.new()
		logo.texture = load("res://viewbreak_logo.svg")
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(logo)
		logo.position = Vector2(54, 64)
		logo.size = Vector2(370, 88)
	_add_scrim()
	var status := VBoxContainer.new()
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status.add_theme_constant_override("separation", 5)
	add_child(status)
	status.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	# Grow upward if the briefing wraps, never below the safe bottom edge.
	status.grow_vertical = Control.GROW_DIRECTION_BEGIN
	status.alignment = BoxContainer.ALIGNMENT_END
	status.offset_left = 44.0
	status.offset_top = -216.0
	status.offset_right = 758.0
	status.offset_bottom = -32.0
	status.add_child(_label("VIEWBREAK   /   DEPLOYING", 19, AMBER))
	status.add_child(_label(map_name, 40, TEXT))
	var message := _label(briefing if not briefing.is_empty() else "Preparing the sector.", 21, MUTED)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_child(message)
	var activity := Activity.new()
	activity.custom_minimum_size = Vector2(236, 12)
	activity.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	activity.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status.add_child(activity)


func _add_scrim() -> void:
	var fade := Gradient.new()
	# A vertical fade keeps the last words as legible as the first on light art.
	fade.set_color(0, Color(0.02, 0.045, 0.06, 0.98))
	fade.add_point(0.50, Color(0.02, 0.045, 0.06, 0.84))
	fade.set_color(2, Color(0.03, 0.035, 0.04, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = fade
	texture.fill_from = Vector2(0, 1)
	texture.fill_to = Vector2.ZERO
	var scrim := TextureRect.new()
	scrim.texture = texture
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	scrim.offset_top = -382


func _label(value: String, pixels: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_constant_override("shadow_outline_size", 2)
	return label
