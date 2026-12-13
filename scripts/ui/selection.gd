extends Control

const RelayDrill = preload("res://scripts/practice/relay_drill.gd")
const Roster = preload("res://scripts/characters/roster.gd")
const Models = preload("res://scripts/characters/models.gd")
const INK = Color("#151f2b")
const CARD = Color("#192737")
const BORDER = Color("#3d6267")
const SOFT = Color("#b6c7cb")
const CYAN = Color("#62dad2")

var ui: CanvasLayer
var choose_character := false
var entries: Array
var cards: Array[Button] = []
var overview: Label
var name_label: Label
var region_label: Label
var story_label: Label
var arena_badge: TextureRect
var preview: SubViewport
var exhibit: Node3D
var figure: Node3D
var threat_preview: SubViewport
var threat_stage: Node3D
var threat_figure: Node3D
var threat_name: Label
var threat_description: Label
var clock := 0.0
var pending_preview := -1
var format_button: Button
var difficulty_button: Button
var difficulty_hint: Label
var dispatch_hint: Label
var featured: Vector2i
var drill_button: Button

func setup(interface: CanvasLayer, characters: bool) -> void:
	ui = interface
	choose_character = characters
	entries = Roster.CHARACTERS if characters else ui.game.MAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var background := ColorRect.new()
	background.color = Color("#101722")
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 66)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 34 if characters else 24)
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	margin.add_child(layout)

	var header := HBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_END
	layout.add_child(header)
	var brand := TextureRect.new()
	brand.texture = preload("res://viewbreak_logo.svg")
	brand.custom_minimum_size = Vector2(194, 37)
	brand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	brand.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(brand)
	var header_space := Control.new()
	header_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(header_space)
	if characters:
		drill_button = ui._button("Relay drill", _open_drill)
		header.add_child(drill_button)
		header.add_theme_constant_override("separation", 10)
		_drill_caption()
	if not characters:
		header.add_theme_constant_override("separation", 10)
		format_button = ui._button("", _cycle_format)
		format_button.custom_minimum_size.x = 176
		header.add_child(format_button)
		difficulty_button = ui._button("", _cycle_difficulty)
		difficulty_button.custom_minimum_size.x = 228
		header.add_child(difficulty_button)
		difficulty_hint = ui._label("", 15, SOFT)
		difficulty_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		difficulty_hint.size_flags_stretch_ratio = 3.0
		difficulty_hint.custom_minimum_size.x = 292
		header.add_child(difficulty_hint)
		_update_difficulty()
	header.add_child(ui._label("CHARACTER", 14, CYAN if characters else SOFT))
	header.add_child(ui._label(" / ", 14, SOFT))
	header.add_child(ui._label("MAP", 14, SOFT if characters else CYAN))

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 28)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(body)

	var options := VBoxContainer.new()
	options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options.size_flags_stretch_ratio = 1.12
	options.add_theme_constant_override("separation", 8)
	body.add_child(options)
	if characters:
		options.add_child(ui._label("Choose your character", 36))
	else:
		var heading := HBoxContainer.new()
		options.add_child(heading)
		var title: Label = ui._label("Choose your map", 34)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		heading.add_child(title)
		# Bind the displayed route, even if the picker stays open past midnight.
		var today: Dictionary = ui.game.daily_sprint_pair(Time.get_unix_time_from_system())
		var caption := "Daily Sprint  •  30s UTC\n%s  /  %s" % [entries[today.sector].name, "Reverse" if today.reverse else "Forward"]
		var daily: Button = ui._button(caption, _daily_sprint.bind(today))
		daily.name = "DailySprint"
		daily.add_theme_font_size_override("font_size", 16)
		daily.add_theme_color_override("font_color", CYAN)
		heading.add_child(daily)
	overview = ui._label("", 16, SOFT)
	options.add_child(overview)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	options.add_child(grid)
	for index in entries.size():
		var entry: Dictionary = entries[index]
		var caption: String = "%s\n%s" % [entry.name, entry.role if characters else entry.faction]
		var card: Button = ui._button(caption, _choose.bind(index))
		card.custom_minimum_size = Vector2(0, 68 if characters else 104)
		card.alignment = HORIZONTAL_ALIGNMENT_LEFT
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.clip_text = true
		grid.add_child(card)
		cards.append(card)
	if not characters:
		_add_threat_card(options)

	var details := PanelContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_stylebox_override("panel", _panel(INK, BORDER, 1))
	body.add_child(details)

	var briefing := VBoxContainer.new()
	briefing.add_theme_constant_override("separation", 8)
	details.add_child(briefing)
	preview = _viewer(briefing, Vector2(0, 235), true)

	if not characters:
		arena_badge = TextureRect.new()
		arena_badge.custom_minimum_size = Vector2(110, 70)
		arena_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		arena_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		arena_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		briefing.add_child(arena_badge)
	name_label = ui._label("", 27)
	briefing.add_child(name_label)
	if characters:
		region_label = ui._label("", 14, SOFT)
		briefing.add_child(region_label)
	story_label = ui._label("", 17, SOFT)
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.custom_minimum_size.y = 70
	briefing.add_child(story_label)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12 if characters else 8)
	layout.add_child(actions)
	var back: Button = ui._button("Back", _back)
	back.custom_minimum_size.x = 96
	actions.add_child(back)
	# Capture once so the displayed dispatch cannot change under a tap at midnight.
	featured = Roster.daily_pair(floori(Time.get_unix_time_from_system() / 86400.0), ui.game.MAPS.size())
	var shortcut: Button = ui._button("Daily dispatch" if characters else "Practice weakest", _shortcut)
	actions.add_child(shortcut)
	dispatch_hint = ui._label("", 16, CYAN)
	dispatch_hint.clip_text = true
	dispatch_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(dispatch_hint)
	if characters:
		dispatch_hint.text = "%s  /  %s" % [Roster.CHARACTERS[featured.x].name, ui.game.MAPS[featured.y].name]
	else:
		actions.add_child(ui._button("Sprint • 30s", ui.game.deploy.bind(true)))
		actions.add_child(ui._button("Reverse", ui.game.deploy.bind(true, true)))
	var next: Button = ui._button("Choose map" if characters else "Deploy", _next, true)
	next.custom_minimum_size.x = 166 if characters else 142
	actions.add_child(next)

	_choose(ui.game.character_index if characters else ui.game.map_index)

func _daily_sprint(pair: Dictionary) -> void:
	if ui.page != "maps" or ui.game.state == "loading":
		return
	ui.game.map_index = pair.sector
	ui.game.deploy(true, pair.reverse, pair.date)

func _drill_caption() -> void:
	drill_button.text = "Relay drill" if RelayDrill.completed() else "New here? Try the relay drill"

func _open_drill() -> void:
	if has_node("RelayDrill"):
		return
	var drill := RelayDrill.new()
	drill.name = "RelayDrill"
	add_child(drill)
	drill.setup(ui)
	drill.finished.connect(_drill_caption)

func close_drill() -> bool:
	var drill := get_node_or_null("RelayDrill") as RelayDrill
	if not is_instance_valid(drill):
		return false
	drill._leave()
	return true

func _cycle_format() -> void:
	ui.game.set_run_format(1 - ui.game.run_format)
	_update_difficulty()
	dispatch_hint.text = _record_hint(ui.game.map_index)

func _cycle_difficulty() -> void:
	ui.game.set_run_difficulty((ui.game.run_difficulty + 1) % 3)
	_update_difficulty()
	dispatch_hint.text = _record_hint(ui.game.map_index)

func _update_difficulty() -> void:
	var mode: int = ui.game.run_difficulty
	format_button.text = "Format: " + ["Mission", "Endless"][ui.game.run_format]
	difficulty_button.text = "Difficulty: " + ["Standard", "Scout", "Surge"][mode]
	difficulty_hint.text = [
		"Classic pressure  /  Earn ranks\nTap difficulty to switch modes.",
		"Less damage, fewer arrivals\nSeparate best  /  No ranks",
		"Harder, faster  /  No ranks\nEvery 4th: fast 1 HP Skimmer"
	][mode]
	if ui.game.run_format == 1 and mode == 0:
		difficulty_hint.text = "Classic pressure  /  No ranks\nSeparate Endless best"
	difficulty_hint.add_theme_color_override("font_color", [SOFT, CYAN, Color("#ffbc62")][mode])

func _sector_best(index: int) -> int:
	return ui.game.sector_best_score(index)

func _shortcut() -> void:
	if choose_character:
		ui.game.character_index = featured.x
		ui.game.map_index = featured.y
		ui.show_page("maps")
		return
	# Rotate through ties, preferring unscored sectors before recorded ones.
	var first: int = (ui.game.map_index + 1) % entries.size()
	var weakest := first
	for offset in range(1, entries.size()):
		var index := (first + offset) % entries.size()
		if _sector_best(index) < _sector_best(weakest):
			weakest = index
	_choose(weakest)

func _record_hint(index: int) -> String:
	var best := _sector_best(index)
	if ui.game.run_format == 1:
		return "Endless best %06d  /  3 relays + boss per wave\nWaves get harder. Pause after a win to extract." % best
	if ui.game.run_difficulty != 0:
		return "%s best %06d" % ["Scout" if ui.game.run_difficulty == 1 else "Surge", best]
	var ranks := ["Bronze", "Silver", "Gold"]
	for i in ui.game.ROUTE_TARGETS.size():
		var target: int = ui.game.ROUTE_TARGETS[i]
		if best < target:
			return "Best %06d   /   %d to %s" % [best, target - best, ranks[i]]
	return "Best %06d   /   Gold" % best

func _viewer(parent: Container, minimum: Vector2, expand := false) -> SubViewport:
	var viewer := SubViewportContainer.new()
	viewer.stretch = true
	viewer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	viewer.custom_minimum_size = minimum
	if expand:
		viewer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(viewer)
	var display := SubViewport.new()
	display.own_world_3d = true
	display.gui_disable_input = true
	display.render_target_update_mode = SubViewport.UPDATE_DISABLED
	viewer.add_child(display)
	return display

func _add_threat_card(parent: VBoxContainer) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel(INK, BORDER, 1))
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)
	threat_preview = _viewer(row, Vector2(156, 136))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(text)
	text.add_child(ui._label("ENEMY", 13, SOFT))
	threat_name = ui._label("", 21)
	text.add_child(threat_name)
	threat_description = ui._label("", 16, SOFT)
	threat_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(threat_description)

func _panel(fill: Color, line: Color, edge: int) -> StyleBoxFlat:
	var frame: StyleBoxFlat = ui._style(fill, line)
	frame.border_width_left = edge
	frame.content_margin_bottom = 12
	frame.content_margin_top = 12
	frame.set_corner_radius_all(4)
	return frame

func _choose(index: int) -> void:
	if choose_character:
		ui.game.character_index = index
	else:
		ui.game.map_index = index

	var entry: Dictionary = entries[index]
	var accent: Color = entry.accent
	for i in cards.size():
		var card := cards[i]
		var tint: Color = entries[i].accent
		var selected := i == index
		card.add_theme_stylebox_override("normal", _panel(tint.darkened(0.81) if selected else CARD, tint if selected else BORDER, 4 if selected else 1))
		card.add_theme_stylebox_override("hover", _panel(tint.darkened(0.72), tint, 4))
		card.add_theme_stylebox_override("pressed", _panel(tint.darkened(0.62), tint, 4))
		card.add_theme_color_override("font_hover_color", Color.WHITE)
		card.add_theme_color_override("font_pressed_color", Color.WHITE)

	name_label.text = entry.name
	name_label.add_theme_color_override("font_color", accent)
	if choose_character:
		region_label.text = entry.region
	var beat: Dictionary = {} if choose_character else ui.game.story_beat(index)
	story_label.text = entry.story if choose_character else str(beat.get("briefing", entry.description))
	overview.text = "Pick a survivor. All share the same combat toolkit." if choose_character else "Deploying as %s" % Roster.CHARACTERS[ui.game.character_index].name
	if not choose_character:
		var pb: int = ui.game.sprint_records.best(entry.id)
		overview.text += "    /    Sprint: " + (ui.game.sprint_records.display(pb) + "  " + ui.game.sprint_records.medal(pb) if pb > 0 else "3 relays in 30s")
		var reverse_pb: int = ui.game.reverse_records.best(entry.id)
		overview.text += "    /    Reverse: " + (ui.game.reverse_records.display(reverse_pb) if reverse_pb > 0 else "3–2–1")
		dispatch_hint.text = _record_hint(index)
		arena_badge.texture = load("res://assets/viewbreak/ui/arena_%s.svg" % entry.id)
		threat_name.text = entry.faction
		threat_name.add_theme_color_override("font_color", accent)
		threat_description.text = entry.threat
	if DisplayServer.get_name() != "headless":
		# Rebuilding several 3D previews in one tick wastes allocations, and
		# tearing them down before their first draw can leak GLES textures.
		pending_preview = index

func _show_preview(index: int, accent: Color) -> void:
	if is_instance_valid(exhibit):
		preview.remove_child(exhibit)
		exhibit.queue_free()
	figure = null
	exhibit = Node3D.new()
	preview.add_child(exhibit)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	exhibit.add_child(camera)
	if choose_character:
		_add_studio(exhibit, accent)
		preview.msaa_3d = Viewport.MSAA_2X if ui.graphics == 1 else Viewport.MSAA_DISABLED
		camera.size = 2.45
		camera.position = Vector3(0.83, 1.53, -5.0)
		camera.look_at(Vector3(0.0, 0.98, 0.0))
		figure = Roster.character(index)
		exhibit.add_child(figure)
		preview.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	else:
		var map: Node3D = ui.game.create_map(index)
		exhibit.add_child(map)
		camera.size = 62.0
		camera.position = Vector3(24, 53, 37)
		camera.look_at(Vector3(0, 0, 0))
		preview.render_target_update_mode = SubViewport.UPDATE_ONCE
	camera.make_current()
	clock = 0.0

func _show_threat(kind: String, accent: Color) -> void:
	if is_instance_valid(threat_stage):
		threat_preview.remove_child(threat_stage)
		threat_stage.queue_free()
	threat_stage = Node3D.new()
	threat_preview.add_child(threat_stage)
	_add_studio(threat_stage, accent)
	var view := Camera3D.new()
	view.projection = Camera3D.PROJECTION_ORTHOGONAL
	view.size = 2.65
	threat_stage.add_child(view)
	view.position = Vector3(0.7, 1.55, -5)
	view.look_at(Vector3(0, 0.98, 0))
	view.make_current()
	threat_figure = Roster.enemy(kind)
	threat_stage.add_child(threat_figure)
	threat_preview.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE

func _add_studio(stage: Node3D, accent: Color) -> void:
	var atmosphere := WorldEnvironment.new()
	var lighting := Environment.new()
	lighting.background_mode = Environment.BG_COLOR
	lighting.background_color = Color("#273035") if choose_character else Color("#101d30").lerp(accent.darkened(0.9), 0.25)
	lighting.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lighting.ambient_light_color = Color("#e2dbca") if choose_character else Color("#ccdfff")
	lighting.ambient_light_energy = 0.72
	atmosphere.environment = lighting
	stage.add_child(atmosphere)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-36, 152, 0)
	key.light_energy = 1.25
	if choose_character:
		key.light_color = Color("#fff0da")
	stage.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-25, -31, 0)
	rim.light_energy = 0.76 if choose_character else 0.95
	rim.light_color = Color("#acbecb") if choose_character else accent
	stage.add_child(rim)

	var platform := CylinderMesh.new()
	platform.top_radius = 0.69 if choose_character else 1.03
	platform.bottom_radius = 0.73 if choose_character else 1.09
	platform.height = 0.11 if choose_character else 0.18
	platform.radial_segments = 48
	_stage_mesh(stage, platform, Vector3(0, -platform.height * 0.5, 0), Color("#434441") if choose_character else Color("#273b58"))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.60 if choose_character else 0.99
	ring.outer_radius = 0.65 if choose_character else 1.02
	_stage_mesh(stage, ring, Vector3(0, 0.005, 0), accent, true)

func _stage_mesh(stage: Node3D, shape: Mesh, at: Vector3, tint: Color, glow := false) -> void:
	var mesh := MeshInstance3D.new()
	var finish := StandardMaterial3D.new()
	finish.albedo_color = tint
	finish.emission_enabled = glow
	finish.emission = tint
	mesh.mesh = shape
	mesh.material_override = finish
	mesh.position = at
	stage.add_child(mesh)

func _process(delta: float) -> void:
	if pending_preview >= 0:
		var index := pending_preview
		pending_preview = -1
		var entry: Dictionary = entries[index]
		_show_preview(index, entry.accent)
		if not choose_character:
			_show_threat(entry.kind, entry.accent)
	var model := figure if choose_character else threat_figure
	if not is_instance_valid(model):
		return
	if ui.reduce_motion:
		model.rotation.y = -0.13 if choose_character else 0.0
		return
	clock += delta
	model.rotation.y = sin(clock * 0.75) * (0.54 if choose_character else 0.35) - (0.13 if choose_character else 0.0)
	Models.animate(model, "idle", clock, 0.0, delta)

func _back() -> void:
	ui.show_page("menu" if choose_character else "characters")

func _next() -> void:
	if choose_character:
		ui.show_page("maps")
	else:
		ui.game.deploy()
