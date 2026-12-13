extends Node3D

const RunHistory = preload("res://run_history.gd")
var history_error := false
const Models = preload("res://models.gd")
const District = preload("res://district.gd")
const Arenas = preload("res://viewbreak_arenas.gd")
const Roster = preload("res://roster.gd")
const Interface = preload("res://interface.gd")
const CYAN = Color("#00e5ff")
const PURPLE = Color("#a78bfa")
const PLAYER_RADIUS = 0.37
const DASH_RECOVERY = 2.8
const SHIELD_RECOVERY = 7.0
const SHIELD_DURATION := 2.1
const FIRE_RECOVERY := 0.2
const WEAPON_REST := Vector3(0.38, -0.32, -0.64)
const SCOPE_SWITCH_TIME = 0.07
const CLOSE_CAMERA_ENTRY := 2.45
const CLOSE_CAMERA_RELEASE := 2.90
const CLOSE_CAMERA_SETTLE := 0.14
const SCOPE_GRACE = 0.4
const SCOPE_GRACE_COOLDOWN = 3.0
const SCOPE_ASSIST_RANGE = 16.0
const BOT_REACTION = 0.7
const PULSE_TELL := 0.95
const PULSE_SHORT := 1.35
const PULSE_LONG := 2.45
const ENEMY_VOLLEY_GAP = 0.55
const HURTBOX_LAYER := 8
# Body volumes track visible cores without making thin decorative extremities hittable.
# Ground movement retains its own narrow capsule so the new silhouettes can navigate.
const ENEMY_HITS := {
	"robot": {"aim": 0.95, "emitter": 0.99, "zones": [
		[Vector3(0, 0.86, 0.04), Vector3(0.67, 0.60, 0.68)],
		[Vector3(0, 1.00, -0.32), Vector3(0.47, 0.31, 0.43)] ]},
	"alien": {"aim": 1.12, "emitter": 1.26, "zones": [
		[Vector3(0, 1.01, 0.03), Vector3(0.43, 0.63, 0.31)],
		[Vector3(0, 1.51, -0.08), Vector3(0.38, 0.43, 0.38)],
		[Vector3(0, 0.40, 0.05), Vector3(0.36, 0.74, 0.30)] ]},
	"zombie": {"aim": 0.97, "emitter": 1.24, "zones": [
		[Vector3(0, 0.99, 0.04), Vector3(0.61, 0.80, 0.49)],
		[Vector3(0, 1.23, -0.23), Vector3(0.36, 0.39, 0.36)],
		[Vector3(0, 0.34, 0), Vector3(0.43, 0.67, 0.31)] ]},
	"monster": {"aim": 1.07, "emitter": 1.27, "zones": [
		[Vector3(0, 1.03, 0.02), Vector3(0.74, 0.68, 0.49)],
		[Vector3(0, 1.37, -0.14), Vector3(0.44, 0.37, 0.36)],
		[Vector3(0, 0.37, -0.02), Vector3(0.47, 0.72, 0.38)] ]},
}
const STORY_FILE := "res://assets/viewbreak/dispatch_story.json"
const ROUTE_TARGETS := [500, 1200, 2400]
const SPRINT_SECONDS := 30.0
const MISSION := 0
const ENDLESS := 1
const WAVE_RECOVERY := 8
const RUN_PROFILES := [
	{"label": "Standard", "records": "scores", "damage": 1.0, "interval": 1.0, "crowd": 0},
	{"label": "Scout", "records": "scores_scout", "damage": 0.72, "interval": 1.35, "crowd": -2},
	{"label": "Surge", "records": "scores_surge", "damage": 1.25, "interval": 0.79, "crowd": 2},
]
const RELAY_ROUTES := [
	[Vector3(0, 0, 12.0), Vector3(1.5, 0, -5.0), Vector3(-2, 0, -19.0)],
	[Vector3(1.5, 0, 12.0), Vector3(-3, 0, 2.5), Vector3(0, 0, -14.0)],
	[Vector3(0, 0, 13.0), Vector3(-1, 0, -8.0), Vector3(1, 0, -21.5)],
	[Vector3(0, 0, 13.0), Vector3(3.3, 0, -5.0), Vector3(0, 0, -17.0)],
]
const INTERCEPTORS := [
	{"name":"Signal Warden","hp":7}, {"name":"Kepler Interceptor","hp":8},
	{"name":"Cordon Breaker","hp":6}, {"name":"Vault Colossus","hp":9},
]
const RECORD_PATH := "user://cursor-records.cfg"
const TOUCH_RADIUS := 114.0

const MAPS := [
	{"id": "digital", "name": "Floodline", "faction": "Security robots", "kind": "robot", "accent": Color("#54e6ff"),
		"description": "Flood channels, divided viaduct lanes, and container cover at the old transit perimeter.",
		"threat": "They hold the floodway with energy bolts. Break line of sight behind the viaduct barriers.",
		"hp": 2, "speed": 2.5, "reach": 6.1, "projectile": 10.0, "damage": 12, "spawn_scale": 1.0},
	{"id": "orbit", "name": "Falling Signal", "faction": "Alien raiders", "kind": "alien", "accent": Color("#b4fd8a"),
		"description": "An antenna array above exposed crossings and long maintenance lanes.",
		"threat": "They keep their distance and fire plasma faster than the district robots. Cross between cover.",
		"hp": 2, "speed": 2.85, "reach": 8.4, "projectile": 13.0, "damage": 12, "spawn_scale": 1.05},
	{"id": "quarantine", "name": "Cinder Clinic", "faction": "Zombies", "kind": "zombie", "accent": Color("#ffc26c"),
		"description": "A split emergency complex with heated cordons and narrow triage lanes.",
		"threat": "They close quickly and gather in crowds. A single hit drops one, but leave room to dash.",
		"hp": 1, "speed": 3.55, "reach": 1.23, "projectile": 0.0, "damage": 10, "spawn_scale": 0.74},
	{"id": "rift", "name": "Signal Fault", "faction": "Rift monsters", "kind": "monster", "accent": Color("#f6a6ff"),
		"description": "Resonance chambers split the surface into dark vault lanes around a crystal fault.",
		"threat": "They take more hits and have a longer melee reach. Back out early if they get close.",
		"hp": 3, "speed": 3.05, "reach": 1.65, "projectile": 0.0, "damage": 18, "spawn_scale": 1.22},
]

var district: Node3D
var character_index := 0
var map_index := 0
var loaded_map_index := 0
var active_map: Dictionary = MAPS[0]
var ui: CanvasLayer
var sound := preload("res://audio.gd").new()
var arena: Node3D
var player: CharacterBody3D
var avatar: Node3D
var shield: MeshInstance3D
var overhead: Camera3D
var scope: Camera3D
var shoulder: Camera3D
var combat_view := 0
var shoulder_clear := false
var shoulder_wall_cover := false
var close_camera_latched := false
var close_camera_clear_time := 0.0
var aim_point := Vector3.ZERO
var contact_mesh: PlaneMesh
var _cue_meshes: Dictionary = {}
var camera_probe := SphereShape3D.new()
var camera_query := PhysicsShapeQueryParameters3D.new()
var weapon: Node3D
var bots: Array[Dictionary] = []
var bolts: Array[Dictionary] = []
var pickups: Array[Dictionary] = []
const LOW_FX_LIMIT := 24
var sparks: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

var state := "menu"
var scoped := false
var scope_key_down := false
var action_keys: Dictionary = {}
var scope_mouse_held := false
var transition := 0.0
var motion_lock := false
var lock_origin := Vector2.ZERO
var yaw := 0.0
var pitch := 0.0
var map_size := 19.0
var manual_mark := Vector3.INF
var scope_fov := 70.0
var health := 100
var score := 0
var elapsed := 0.0
var spawn_timer := 0.0
var surge_arrivals := 0
var fire_timer := 0.0
var dash_timer := 0.0
var dash_left := 0.0
var dash_direction := Vector3.ZERO
var shield_timer := 0.0
var shield_left := 0.0
var grace_left := 0.0
var grace_cooldown := 0.0
var volley_timer := 0.0
var feedback := ""
var feedback_time := 0.0
var damage_flash := 0.0
var defeat_time := 0.0
const LOOK_GAINS := [Vector2.ONE, Vector2(1.0, 0.6), Vector2(1.5, 1.0)]
var look_response := 0
var invert_y := false
var look_sensitivity := 1.0
var move_sensitivity := 1.0
var dead_zone := 0.7
var simulate := false
var smoke_failed := false
var touch_mode := false
var first_scope_hint := true
var touch_index := -1
var touch_start := Vector2.ZERO
var touch_at := Vector2.ZERO
var touch_travel := 0.0
var touch_axis := Vector2.ZERO
var pad_id := -1
var pad_focus_lost := false
var pad_suspended := false
var pad_held: Dictionary = {}
var walk_keys: Dictionary = {}
var pad_move := Vector2.ZERO
var pad_look := Vector2.ZERO
const PAD_ZONES := [0.14, 0.22, 0.32]
var pad_zone := 1
const PAD_SPEEDS := [0.65, 1.0, 1.4]
var pad_speed := 1
var pad_pending: Dictionary = {}
var record := ConfigFile.new()
var chain := 0
var chain_left := 0.0
var rank_index := 0
var best_score := 0
var previous_run_best := 0
var run_difficulty := 0
var run_format := MISSION
var sprint := false
var no_guide := false
var reverse_sprint := false
var daily_sprint_date := ""
var reverse_records := preload("res://sprint_records.gd").new(true)
var sprint_splits: Array[int] = []
# Session only: one completed or timed-out attempt for each sector/direction.
var last_sprint_attempts := {}
var sprint_reference: Array[int] = []
var sprint_ghost := preload("res://sprint_ghost.gd").new()
var sprint_records := preload("res://sprint_records.gd").new()
var wave_index := 1
var waves_cleared := 0
# Only the most recent clear can be redeemed. Unused charges never stack.
const FIELD_PATCH := 8
var charge_spent_at := 0
const FIELD_RECOVERY := 2.0
var run_shots := 0
var run_hits := 0
var run_kills := 0
var run_switches := 0

# One-run side goals observe normal play. They never award points or change difficulty.
const TIMED_REMATCH := 3
const REMATCH_LIMIT := 120
var challenge := -1
var challenge_target := 0
var challenge_announced := false

func take_challenge(index: int) -> void:
	if sprint or state not in ["victory", "defeat"] or index < 0 or index > TIMED_REMATCH:
		return
	var previous := score
	start()
	challenge = index
	challenge_target = [2, 3, previous + 1, 1][index]
	_notice("REMATCH   /   " + challenge_goal(), 4.5)

func timed_rematch_goal() -> String:
	return ("Extract" if run_format == ENDLESS else "Win") + " within %ds" % REMATCH_LIMIT

func timed_rematch_expired() -> bool:
	# Ignore sub-microsecond drift from 60 Hz accumulation at the inclusive limit.
	return elapsed > REMATCH_LIMIT + 0.000001

func challenge_goal() -> String:
	match challenge:
		0: return "Link 2 relays"
		1: return "Get 3 takedowns"
		2: return "Beat %d points" % (challenge_target - 1)
		TIMED_REMATCH: return timed_rematch_goal()
	return ""

func challenge_progress() -> int:
	match challenge:
		0: return waves_cleared * 3 + relay_stage
		1: return run_kills
		2: return score
		TIMED_REMATCH:
			# A circuit clear alone is not an extraction. The ordinary run
			# continues after expiry, with its own score and result untouched.
			return int(state == "victory" and not timed_rematch_expired() and (run_format != ENDLESS or waves_cleared > 0))
	return 0

func _check_challenge() -> void:
	if challenge < 0 or challenge_announced or challenge_progress() < challenge_target:
		return
	# Don't replace a live circuit, extraction, or other important notification.
	if feedback_time <= 0.0:
		challenge_announced = true
		_notice("GOAL MET   /   " + challenge_goal(), 2.6)


func set_run_difficulty(index: int) -> void:
	if state == "menu":
		run_difficulty = clampi(index, 0, RUN_PROFILES.size() - 1)

func set_run_format(index: int) -> void:
	if state == "menu":
		run_format = clampi(index, MISSION, ENDLESS)

func has_field_charge() -> bool:
	return not sprint and run_format == ENDLESS and waves_cleared > charge_spent_at

func can_claim_charge() -> bool:
	return state == "pause" and ui.page == "pause" and has_field_charge() and (dash_timer > 0.0 or shield_timer > 0.0)

func claim_field_charge() -> void:
	if not can_claim_charge():
		return
	charge_spent_at = waves_cleared
	dash_timer = maxf(0.0, dash_timer - FIELD_RECOVERY)
	shield_timer = maxf(0.0, shield_timer - FIELD_RECOVERY)
	_notice("FIELD CHARGE USED   /   Dash %.1fs   •   Shield %.1fs" % [ceilf(dash_timer * 10.0) / 10.0, ceilf(shield_timer * 10.0) / 10.0], 2.4)
	ui.show_page("pause")

# Patch and cooldown recovery share the same non-stacking circuit reward.
# Ordinary wave recovery is separate; this option is never auto-claimed.
func can_patch_charge() -> bool:
	return state == "pause" and ui.page == "pause" and has_field_charge() and health > 0 and health < 100

func patch_field_charge() -> void:
	if not can_patch_charge():
		return
	var restored := mini(FIELD_PATCH, 100 - health)
	charge_spent_at = waves_cleared
	health += restored
	sound.cue(&"heal")
	_notice("FIELD PATCH   /   +%d HP   •   %d / 100" % [restored, health], 2.4)
	ui.show_page("pause")

func can_extract() -> bool:
	return state == "pause" and run_format == ENDLESS and waves_cleared > 0

func extract_run() -> void:
	if can_extract():
		_finish_run()

func _difficulty_label() -> String:
	return str(RUN_PROFILES[run_difficulty].label)

func _record_group(difficulty: int, format: int) -> String:
	var profile: Dictionary = RUN_PROFILES[clampi(difficulty, 0, RUN_PROFILES.size() - 1)]
	var base := str(profile.records)
	return base + "_endless" if format == ENDLESS else base

func sector_best_score(index: int, difficulty: int = -1, format: int = -1) -> int:
	if index < 0 or index >= MAPS.size():
		return 0
	var group := _record_group(run_difficulty if difficulty < 0 else difficulty, run_format if format < 0 else format)
	var value: Variant = record.get_value(group, str(MAPS[index].id), 0)
	return maxi(0, int(value)) if value is int else 0

func _enemy_attack_damage() -> int:
	return maxi(1, roundi(float(active_map.damage) * float(RUN_PROFILES[run_difficulty].damage)))
var aim_lock := false
var heat_level := 1
var hit_feedback := 0.0
var relay_stage := 0
var relay_requires_clear := false
var relay_beacon: Node3D
var operator_ring: Node3D
var interceptor_hp := 0
var interceptor_max_hp := 0
var interceptor_name := ""
var interceptor_wait := 0.0
var dispatch_story: Dictionary = {}

func relay_position() -> Vector3:
	var index := clampi(relay_stage, 0, 2)
	if (sprint and reverse_sprint) or (not sprint and run_format == ENDLESS and wave_index % 2 == 0):
		index = 2 - index
	return RELAY_ROUTES[map_index][index]

func story_beat(index: int = -1) -> Dictionary:
	if sprint or run_format == ENDLESS or not ui or not ui.story_on:
		return {}
	var selection := map_index if index < 0 else index
	var story: Variant = dispatch_story.get("sectors", {})
	if not story is Dictionary:
		return {}
	var beat: Variant = story.get(MAPS[selection].id, {})
	return beat if beat is Dictionary else {}

func _ready() -> void:
	Input.joy_connection_changed.connect(_pad_connection)
	touch_mode = OS.has_feature("android") or "--touch-ui" in OS.get_cmdline_user_args()
	record.load(RECORD_PATH)
	sprint_records.load_times(MAPS)
	reverse_records.load_times(MAPS)
	if FileAccess.file_exists(STORY_FILE):
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(STORY_FILE))
		if raw is Dictionary:
			dispatch_story = raw
	district = create_map(0)
	add_child(district)
	overhead = Camera3D.new()
	overhead.projection = Camera3D.PROJECTION_ORTHOGONAL
	overhead.rotation_degrees.x = -90
	overhead.size = map_size
	overhead.position = Vector3(0, 32, 8)
	add_child(overhead)
	overhead.make_current()
	scope = Camera3D.new()
	scope.near = 0.065
	add_child(scope)
	shoulder = Camera3D.new()
	shoulder.near = 0.11
	camera_probe.radius = 0.23
	camera_query.shape = camera_probe
	camera_query.collision_mask = 1
	camera_query.margin = 0.045
	add_child(shoulder)
	var cursor := load("res://cursor.svg") as Texture2D
	Input.set_custom_mouse_cursor(cursor, Input.CURSOR_ARROW, Vector2(4, 3))
	add_child(sound)
	ui = Interface.new()
	add_child(ui)
	ui.setup(self)
	simulate = "--smoke-test" in OS.get_cmdline_user_args()
	if simulate:
		call_deferred("_smoke_test")

func _exit_tree() -> void:
	Input.set_custom_mouse_cursor(null)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func create_map(index: int) -> Node3D:
	return Arenas.new(MAPS[index].id)

# A focus or lifecycle interruption can arrive between the loading frame
# and start(). Finish the transition on Pause, never into unattended play.
var pause_on_deploy := false

# Eight UTC days cover all four routes both ways. No seeded gameplay RNG.
func daily_sprint_pair(unix_seconds: float) -> Dictionary:
	var day := floori(unix_seconds / 86400.0)
	var slot := posmod(day, MAPS.size() * 2)
	return {
		"date": Time.get_date_string_from_unix_time(day * 86400),
		"sector": slot % MAPS.size(),
		"reverse": (slot % 2 == 1) != (slot >= MAPS.size())
	}

func deploy(as_sprint: bool = false, reverse_route: bool = false, daily_date: String = "") -> void:
	if ui.page != "maps" or state == "loading":
		return
	no_guide = false
	sprint = as_sprint
	reverse_sprint = as_sprint and reverse_route
	daily_sprint_date = daily_date if as_sprint else ""
	pause_on_deploy = false
	state = "loading"
	ui.show_page("loading")
	var tree := get_tree()
	if DisplayServer.get_name() != "headless":
		var visible_until := Time.get_ticks_msec() + 240
		await RenderingServer.frame_post_draw
		var remaining := visible_until - Time.get_ticks_msec()
		if remaining > 0:
			await tree.create_timer(remaining / 1000.0).timeout
	await tree.process_frame
	if state == "loading":
		start()
		if pause_on_deploy:
			pause_on_deploy = false
			pause_game()

func practice_without_guide() -> void:
	if not sprint or state not in ["victory", "defeat"] or not daily_sprint_date.is_empty():
		return
	no_guide = true
	start()

func can_retry_ghost() -> bool:
	return sprint and not no_guide and state in ["victory", "defeat"] and sprint_ghost.available(_sprint_route_key())

func start(with_ghost := false) -> void:
	var replay := with_ghost and can_retry_ghost()
	sprint_ghost.reset()
	manual_mark = Vector3.INF
	challenge = -1
	challenge_target = 0
	challenge_announced = false
	if is_instance_valid(arena):
		remove_child(arena)
		arena.queue_free()
	bots.clear()
	bolts.clear()
	pickups.clear()
	sparks.clear()
	if loaded_map_index != map_index:
		remove_child(district)
		district.queue_free()
		district = create_map(map_index)
		add_child(district)
		loaded_map_index = map_index
		ui._apply_graphics()
	active_map = MAPS[map_index]
	arena = Node3D.new()
	add_child(arena)
	player = _body(2, 1 | 4, PLAYER_RADIUS, 1.65)
	player.position = Vector3(0, 0, 8)
	avatar = Roster.character(character_index)
	player.add_child(avatar)
	operator_ring = _ring(Color("#62dad2"), 0.6)
	player.add_child(operator_ring)
	operator_ring.position.y = 0.06
	relay_beacon = _ring(Color("#ffbc62"), 1.07)
	arena.add_child(relay_beacon)
	# Night-dark backing preserves the amber relay cue on pale concrete and sunlit lanes.
	var relay_backing_mesh := CylinderMesh.new()
	relay_backing_mesh.top_radius = 0.87
	relay_backing_mesh.bottom_radius = 0.87
	relay_backing_mesh.height = 0.035
	relay_backing_mesh.radial_segments = 24
	var relay_backing := _mesh(relay_backing_mesh, Color("#242225"))
	relay_backing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(relay_backing.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	relay_backing.position.y = -0.025
	relay_beacon.add_child(relay_backing)
	var relay_light := _mesh(CylinderMesh.new(), Color("#ffbc62"))
	relay_light.scale = Vector3(0.10, 1.05, 0.10)
	relay_light.position.y = 0.65
	relay_beacon.add_child(relay_light)
	if is_instance_valid(weapon):
		scope.remove_child(weapon)
		weapon.queue_free()
	weapon = Roster.viewmodel(character_index)
	weapon.position = WEAPON_REST
	scope.add_child(weapon)
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	shield = _mesh(sphere, CYAN)
	var material := shield.material_override as StandardMaterial3D
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color.a = 0.22
	shield.position.y = 0.86
	shield.scale.y = 1.12
	shield.hide()
	player.add_child(shield)
	health = 100
	score = 0
	run_shots = 0
	run_hits = 0
	run_kills = 0
	run_switches = 0
	wave_index = 1
	waves_cleared = 0
	charge_spent_at = 0
	chain = 0
	chain_left = 0
	rank_index = 0
	heat_level = 1
	hit_feedback = 0
	relay_stage = 0
	sprint_splits.clear()
	sprint_reference.clear()
	if sprint and not no_guide:
		sprint_ghost.begin(arena, player.position, _sprint_route_key(), replay)
		sprint_reference.assign(last_sprint_attempts.get(_sprint_route_key(), []))
	relay_requires_clear = sprint and reverse_sprint and player.position.distance_to(relay_position()) <= 0.92
	first_scope_hint = true
	interceptor_hp = 0
	interceptor_max_hp = 0
	interceptor_name = str(INTERCEPTORS[map_index].name)
	interceptor_wait = 0.0
	relay_beacon.position = relay_position() + Vector3.UP * 0.11
	best_score = sector_best_score(map_index)
	previous_run_best = best_score
	_clear_touch()
	elapsed = 0
	surge_arrivals = 0
	spawn_timer = 2.8 * float(RUN_PROFILES[run_difficulty].interval)
	fire_timer = 0
	dash_timer = 0
	dash_left = 0
	shield_timer = 0
	shield_left = 0
	grace_left = 0
	grace_cooldown = 0
	volley_timer = 0
	damage_flash = 0
	map_size = 19.0
	scope_fov = 70.0
	overhead.size = map_size
	scope.fov = scope_fov
	shoulder.fov = scope_fov
	overhead.position = player.position + Vector3.UP * 32.0
	state = "play"
	_set_scope(false, false)
	transition = 0.0
	motion_lock = true
	lock_origin = get_viewport().get_mouse_position()
	for point in district.pickup_points:
		var item := _mesh(BoxMesh.new(), CYAN)
		item.scale = Vector3.ONE * 0.36
		var cross := _mesh(BoxMesh.new(), Color.WHITE)
		cross.scale = Vector3(0.43, 1.35, 0.44)
		item.add_child(cross)
		var arm := _mesh(BoxMesh.new(), Color.WHITE)
		arm.scale = Vector3(1.35, 0.43, 0.44)
		item.add_child(arm)
		arena.add_child(item)
		item.position = point + Vector3.UP * 0.65
		pickups.append({"node": item, "point": point, "delay": 0.0})
		district.bind_station(point, item)
	ui.show_page("play")
	if no_guide:
		_notice("NO GUIDE   /   30s practice  •  No time saved", 3.2)
		ui.refresh()
	elif sprint:
		_notice("REVERSE SPRINT   /   Link 3, 2, 1 in 30 seconds." if reverse_sprint else "RELAY SPRINT   /   Link 3 in 30 seconds. Dash to save time.", 3.2)
		if replay:
			_notice("Pink diamond  /  Your last sprint  •  Link three in 30s", 3.2)
		ui.refresh()
	else:
		_notice("Touch: drag to the amber relay" if touch_mode else "Follow the amber relay in overhead", 4.0)

func pause_game() -> void:
	if state != "play":
		return
	# Clear held input and release the camera, but an already paid-for dash
	# is a timed action. Freeze its remaining travel and protection like Shield.
	var remaining := dash_left
	var momentum: Vector3 = player.velocity
	_set_scope(false, false)
	if remaining > 0.0:
		dash_left = remaining
		player.velocity = momentum
	state = "pause"
	sound.cancel_gameplay_alerts()
	ui.show_page("pause")

func resume_game() -> void:
	state = "play"
	motion_lock = true
	lock_origin = get_viewport().get_mouse_position()
	ui.show_page("play")

func main_menu(target_page: String = "menu") -> void:
	sprint_ghost.reset()
	manual_mark = Vector3.INF
	no_guide = false
	sprint = false
	reverse_sprint = false
	daily_sprint_date = ""
	sprint_splits.clear()
	sprint_reference.clear()
	_set_scope(false, false)
	state = "menu"
	sound.cancel_gameplay_alerts()
	ui.show_page("maps" if target_page == "maps" else "menu")

func _notification(what: int) -> void:
	# Desktop focus and mobile app suspension can return in either order.
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT: pad_focus_lost = true
		NOTIFICATION_APPLICATION_FOCUS_IN: pad_focus_lost = false
		NOTIFICATION_APPLICATION_PAUSED: pad_suspended = true
		NOTIFICATION_APPLICATION_RESUMED: pad_suspended = false
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(ui):
		if ui.page == "characters" and is_instance_valid(ui.menu) and ui.menu.get_child_count() > 0:
			var picker: Node = ui.menu.get_child(0)
			if picker.has_method("close_drill") and picker.close_drill():
				return
		match ui.page:
			"play": pause_game()
			"pause": resume_game()
			"pause_controls": ui.show_page("pause")
			"settings":
				ui._save_settings()
				ui.show_page(ui.settings_back)
			"memory", "sweep": ui.show_page("controls")
			"maps": ui.show_page("characters")
			"sprint_times": ui.close_sprint_times()
			"history", "controls", "characters", "defeat", "victory": main_menu()
		return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED] and not simulate:
		pad_pending.clear()
		pad_held.clear()
		action_keys.clear()
		scope_key_down = false
		if state == "loading":
			pause_on_deploy = true
		elif state == "play":
			pause_game()

func _clear_touch() -> void:
	touch_index = -1
	touch_axis = Vector2.ZERO
	touch_travel = 0.0

func toggle_mobile_scope() -> void:
	if state == "play":
		_set_scope(not scoped)

func _look_delta(movement: Vector2, unit: float) -> void:
	# Axis gains, not event-size thresholds: coalescing a swipe preserves its turn.
	var gain: Vector2 = LOOK_GAINS[look_response]
	yaw -= movement.x * unit * look_sensitivity * gain.x
	var tilt := movement.y * unit * look_sensitivity * gain.y
	pitch = clampf(pitch + tilt if invert_y else pitch - tilt, -1.22, 1.22)

func _mobile_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if touch_index >= 0 or ui.mobile_blocks(event.position):
				return
			touch_index = event.index
			touch_start = event.position
			touch_at = event.position
			touch_travel = 0.0
		elif event.index == touch_index:
			var tap: bool = not event.canceled and maxf(touch_travel, touch_start.distance_to(event.position)) <= 20
			_clear_touch()
			if tap and scoped and transition <= 0:
				_fire()
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == touch_index:
		touch_travel = maxf(touch_travel, event.position.distance_to(touch_start))
		if scoped:
			var movement: Vector2 = event.position - touch_at
			_look_delta(movement, 0.004)
		else:
			var offset: Vector2 = event.position - touch_start
			touch_axis = offset.normalized() * clampf((offset.length() - 12.0) / (TOUCH_RADIUS - 12.0), 0.0, 1.0)
		touch_at = event.position
		get_viewport().set_input_as_handled()

func _clear_pad() -> void:
	pad_pending.clear()
	pad_id = -1
	pad_move = Vector2.ZERO
	pad_look = Vector2.ZERO

func _pad_connection(device: int, connected: bool) -> void:
	if not connected:
		pad_pending.erase(device)
		pad_held.erase(device)
		ui.hide_pad_focus()
	if not connected and device == pad_id:
		_clear_pad()
		if state == "play":
			pause_game()

func _stick(value: Vector2) -> Vector2:
	var radius: float = PAD_ZONES[pad_zone]
	var amount := clampf((value.length() - radius) / (1.0 - radius), 0.0, 1.0)
	return value.normalized() * amount

func _pad_input(event: InputEvent) -> void:
	# A background controller must not navigate menus or undo auto-pause.
	if state != "play" and (pad_focus_lost or pad_suspended):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
		var mask: int = 1 << event.button_index
		var held := int(pad_held.get(event.device, 0))
		if not event.pressed:
			pad_held[event.device] = held & ~mask
			return
		if held & mask:
			return
		pad_held[event.device] = held | mask
		if state != "play" and event.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_UP, JOY_BUTTON_A, JOY_BUTTON_B]:
			ui.pad_menu(event.button_index)
			# Any direct menu-to-play transition (resume, retry, rematch)
			# needs disconnect protection before the first stick event.
			if state == "play":
				pad_id = event.device
				ui.refresh()
			return
	elif state != "play":
		get_viewport().set_input_as_handled()
		return
	if state == "pause" and ui.page == "pause" and event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START:
		pad_id = event.device
		resume_game()
		get_viewport().set_input_as_handled()
		return
	if state != "play" or (pad_id >= 0 and event.device != pad_id):
		return
	if event is InputEventJoypadMotion:
		if event.axis not in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
			return
		if pad_id < 0 and touch_index >= 0:
			pad_pending.clear()
			return
		# Axis events arrive separately. Test a radial pair from one device and
		# one stick, without letting drift steal pointer or keyboard control.
		var looking: bool = event.axis in [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]
		var axes := pad_look if looking else pad_move
		var pending: Array = []
		if pad_id < 0:
			pending = pad_pending.get(event.device, [Vector2.ZERO, Vector2.ZERO])
			axes = pending[int(looking)]
		if event.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_RIGHT_X]:
			axes.x = event.axis_value
		else:
			axes.y = event.axis_value
		if pad_id < 0:
			if axes.length() <= PAD_ZONES[pad_zone]:
				pending[int(looking)] = axes
				pad_pending[event.device] = pending
				return
			pad_pending.clear()
		walk_keys.clear()
		pad_id = event.device
		if looking:
			pad_look = axes
		else:
			pad_move = axes
	elif event is InputEventJoypadButton:
		if not event.pressed or event.button_index not in [JOY_BUTTON_A, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_START, JOY_BUTTON_B]:
			return
		walk_keys.clear()
		pad_pending.clear()
		pad_id = event.device
		_clear_touch()
		match event.button_index:
			JOY_BUTTON_START, JOY_BUTTON_B:
				pause_game()
				ui.pad_menu(JOY_BUTTON_DPAD_DOWN)
			JOY_BUTTON_LEFT_SHOULDER: _set_scope(not scoped)
			JOY_BUTTON_A: _ability()
			JOY_BUTTON_RIGHT_SHOULDER:
				if scoped:
					_fire()
				else:
					_interact(true)
	get_viewport().set_input_as_handled()

func _walk_key(event: InputEventKey) -> bool:
	# Physical keys preserve the WASD cluster on non-QWERTY layouts.
	var key := event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
	if key not in [KEY_W, KEY_A, KEY_S, KEY_D]:
		return false
	if not event.pressed:
		if walk_keys.erase(key) and walk_keys.is_empty():
			# A parked cursor should not immediately drag the player back.
			motion_lock = true
			lock_origin = get_viewport().get_mouse_position()
		return true
	if event.echo or scoped or event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return true
	_clear_touch()
	_clear_pad()
	walk_keys[key] = true
	return true

func _move_axis() -> Vector2:
	if not walk_keys.is_empty():
		return Vector2(int(walk_keys.has(KEY_D)) - int(walk_keys.has(KEY_A)),
			int(walk_keys.has(KEY_S)) - int(walk_keys.has(KEY_W))).normalized()
	return _stick(pad_move) if pad_id >= 0 else touch_axis

func _scope_key(event: InputEventKey) -> bool:
	var key := event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
	if key != KEY_Q:
		return false
	if not event.pressed:
		scope_key_down = false
		return state == "play"
	if state != "play" or event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return false
	if not scope_key_down and not event.echo:
		scope_key_down = true
		# Do not strand the player in scope after a held mouse button is released.
		if not scope_mouse_held:
			_clear_pad()
			_set_scope(not scoped)
	return true

func _action_key(event: InputEventKey) -> bool:
	var key := event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
	if key not in [KEY_F, KEY_SPACE, KEY_G]:
		return false
	# Keep the edge latch through camera and input changes; release even in menus.
	if not event.pressed:
		var held := action_keys.erase(key)
		return held or state == "play"
	if event.echo or action_keys.has(key):
		return state == "play" or action_keys.has(key)
	if state != "play" or event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return false
	action_keys[key] = true
	if key == KEY_G:
		if not scoped:
			_toggle_waypoint()
		return true
	_clear_pad()
	if key == KEY_SPACE:
		_ability()
	elif scoped:
		_fire()
	else:
		_interact(true)
	return true

func _input(event: InputEvent) -> void:
	if not touch_mode and event is InputEventKey and (_scope_key(event) or _action_key(event)):
		get_viewport().set_input_as_handled()
		return
	if state == "play" and event is InputEventKey and _walk_key(event):
		get_viewport().set_input_as_handled()
		return
	if touch_mode and event is InputEventScreenTouch and event.pressed:
		pad_pending.clear()
		walk_keys.clear()
	if event is InputEventJoypadMotion or event is InputEventJoypadButton:
		_pad_input(event)
		return
	if state != "play" and (event is InputEventScreenTouch or event is InputEventMouseButton or (event is InputEventMouseMotion and event.screen_relative.length() > 2)):
		ui.hide_pad_focus()
	if pad_id >= 0 and state == "play":
		if touch_mode and event is InputEventScreenTouch and event.pressed:
			_clear_pad()
		elif not touch_mode and event is InputEventMouseButton and event.pressed:
			_clear_pad()
		elif not touch_mode and event is InputEventMouseMotion and not scoped and event.screen_relative.length() > 2.0:
			_clear_pad()
			motion_lock = false
	if event.is_action_pressed("ui_cancel") and state == "play" and not simulate:
		pause_game()
		get_viewport().set_input_as_handled()
		return
	if state != "play":
		return
	if touch_mode:
		_mobile_input(event)
		return
	if event is InputEventMouseMotion and scoped:
		_look_delta(event.screen_relative, 0.0024)
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				scope_mouse_held = true
				if not scoped:
					_set_scope(true)
				else:
					# Transfer a latched view to hold-to-look without realigning it.
					ui.refresh()
			elif scope_mouse_held:
				_set_scope(false)
			get_viewport().set_input_as_handled()
		elif scoped and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_fire()
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_XBUTTON1 and event.pressed:
			pause_game()
			get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if touch_mode or state != "play" or not event is InputEventMouseButton or not event.pressed:
		return
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			var step := 1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1.0
			if scoped:
				scope_fov = clampf(scope_fov - step * 7, 28, 70)
			else:
				map_size = clampf(map_size + step * 2.5, 11, 29)
		MOUSE_BUTTON_MIDDLE:
			_ability()
		MOUSE_BUTTON_LEFT:
			_interact()

func set_combat_view(index: int) -> void:
	combat_view = clampi(index, 0, 1)
	_reset_close_camera()
	_clear_touch()
	if scoped and is_instance_valid(player):
		_update_aim_camera()
		ui.refresh()

func combat_view_label() -> String:
	if combat_view == 0:
		return "FIRST PERSON"
	if shoulder_clear:
		return "THIRD PERSON"
	return "COVER  /  FIRST PERSON" if shoulder_wall_cover else "CLOSE VIEW  /  FIRST PERSON"

func _update_aim_camera(delta := 0.0) -> void:
	var aim_basis := Basis.from_euler(Vector3(pitch, yaw, 0))
	var eye := player.position + Vector3.UP * 1.54
	scope.position = eye
	scope.basis = aim_basis
	var hit := _ray(eye, eye - aim_basis.z * 26.0, 1 | HURTBOX_LAYER)
	aim_lock = not hit.is_empty() and hit.collider is Area3D
	aim_point = Vector3(hit.position) if not hit.is_empty() else eye - aim_basis.z * 26.0
	shoulder_clear = false
	shoulder_wall_cover = false
	if combat_view == 1:
		# Sweep a sphere from the eye to the shoulder rig, never through cover.
		# The gameplay ray and projectile still originate at the eye, not the rig.
		var offset := aim_basis.z * 3.55 + aim_basis.x * 2.02 + Vector3.UP * 0.31
		camera_query.transform.origin = eye
		camera_query.motion = offset
		var space := get_world_3d().direct_space_state
		var sweep := space.cast_motion(camera_query)
		var safe_fraction := sweep[0] if not sweep.is_empty() else 0.0
		if not space.intersect_shape(camera_query, 1).is_empty():
			safe_fraction = 0.0
		shoulder_wall_cover = safe_fraction < 0.76
		shoulder_clear = not shoulder_wall_cover
		shoulder.position = eye + offset * maxf(0.0, safe_fraction - 0.035)
		shoulder.basis = aim_basis
		shoulder.fov = scope.fov
		if shoulder_clear:
			var distance := eye.distance_to(aim_point)
			var blocked := distance < CLOSE_CAMERA_RELEASE and _shoulder_avatar_covers_aim()
			_update_close_camera(distance, blocked, delta)
			shoulder_clear = not close_camera_latched
	if shoulder_clear:
		shoulder.make_current()
	else:
		scope.make_current()
	avatar.visible = shoulder_clear
	weapon.visible = not shoulder_clear

func _reset_close_camera() -> void:
	close_camera_latched = false
	close_camera_clear_time = 0.0
	shoulder_wall_cover = false

func _update_close_camera(distance: float, blocked: bool, delta: float) -> void:
	if not close_camera_latched:
		if blocked and distance < CLOSE_CAMERA_ENTRY:
			close_camera_latched = true
			close_camera_clear_time = 0.0
		return
	# Stay put when an enemy rocks at the cutoff. Cover still falls back immediately.
	if blocked:
		close_camera_clear_time = 0.0
	else:
		close_camera_clear_time += delta
		if close_camera_clear_time >= CLOSE_CAMERA_SETTLE:
			_reset_close_camera()

# A small conservative envelope avoids putting the body between the player
# and a point-blank target. The renderer changes, not the underlying aim ray.
func _shoulder_avatar_covers_aim() -> bool:
	var aim_screen := shoulder.unproject_position(aim_point)
	var minimum := Vector2(INF, INF)
	var maximum := Vector2(-INF, -INF)
	for x in [-0.49, 0.49]:
		for y in [0.04, 1.95]:
			for z in [-0.46, 0.33]:
				var point := shoulder.unproject_position(avatar.to_global(Vector3(x, y, z)))
				minimum = minimum.min(point)
				maximum = maximum.max(point)
	var guard := get_viewport().get_visible_rect().size.y * (24.0 / 720.0)
	return Rect2(minimum, maximum - minimum).grow(guard).has_point(aim_screen)

func _set_scope(enabled: bool, deliberate := true) -> void:
	if not enabled:
		scope_mouse_held = false
	walk_keys.clear()
	if not deliberate:
		_clear_pad()
	if not is_instance_valid(player):
		return
	_clear_touch()
	if enabled:
		yaw = player.rotation.y
		pitch = 0
		_face_nearest_bot()
		player.rotation.y = yaw
		_update_aim_camera()
		if not touch_mode:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		overhead.make_current()
		shoulder_clear = false
		_reset_close_camera()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if scoped and pad_id < 0 and not touch_mode and DisplayServer.get_name() != "headless":
			lock_origin = get_viewport().get_visible_rect().size * 0.5
			get_viewport().warp_mouse(lock_origin)
		else:
			lock_origin = get_viewport().get_mouse_position()
		motion_lock = true
	if scoped != enabled:
		sound.cancel_readiness()
		if deliberate and state == "play":
			run_switches += 1
		transition = SCOPE_SWITCH_TIME
		if enabled and grace_cooldown <= 0:
			grace_left = SCOPE_GRACE
			grace_cooldown = SCOPE_GRACE_COOLDOWN
	scoped = enabled
	for bot in bots:
		if bot.get("overhead_rim") != null:
			bot.overhead_rim.visible = not enabled
	weapon.visible = enabled and not shoulder_clear
	if no_guide:
		first_scope_hint = false
	elif enabled and first_scope_hint and pad_id >= 0:
		first_scope_hint = false
		_notice("Right stick to look  •  RB to fire  •  LB to return", 2.9)
	elif enabled and first_scope_hint:
		first_scope_hint = false
		_notice("Swipe to aim  •  Tap to fire" if touch_mode else "Aim with the mouse  •  Left-click to fire", 2.9)
	elif not enabled and (feedback.begins_with("Swipe to aim") or feedback.begins_with("Aim with the mouse") or feedback.begins_with("Right stick to look")):
		if relay_stage >= 3:
			_notice("All relays linked  •  Defeat the interceptor", 1.6)
		else:
			_notice("Drag towards the amber relay" if touch_mode else "Follow the amber relay in overhead", 1.6)
	ui.refresh()
	avatar.visible = not enabled or shoulder_clear
	operator_ring.visible = not enabled
	player.velocity = Vector3.ZERO
	dash_left = 0

func _face_nearest_bot() -> void:
	var eye := player.position + Vector3.UP * 1.54
	var best := SCOPE_ASSIST_RANGE
	for bot in bots:
		var aim: Vector3 = bot.body.position + Vector3.UP * float(bot.aim_height) - eye
		var d := aim.length()
		if d > 0.1 and d < best and _ray(eye, eye + aim, 1).is_empty():
			best = d
			yaw = atan2(-aim.x, -aim.z)
			pitch = clampf(asin(aim.y / d), -1.22, 1.22)

func _physics_process(delta: float) -> void:
	transition = maxf(0, transition - delta)
	if state != "play":
		if state == "defeat":
			defeat_time += delta
			Models.animate(avatar, "defeat", elapsed + defeat_time, minf(defeat_time / 0.46, 1.0), delta)
		ui.refresh()
		return
	elapsed += delta
	if sprint and elapsed >= SPRINT_SECONDS - 0.000001:
		elapsed = SPRINT_SECONDS
		_end_sprint(false)
		return
	var heat := mini(5, 1 + int(elapsed / 28.0))
	if not sprint and heat != heat_level:
		heat_level = heat
		_notice("THREAT LEVEL  %d" % heat_level, 2.0)
	hit_feedback = maxf(0, hit_feedback - delta)
	chain_left = maxf(0, chain_left - delta)
	if chain_left == 0:
		chain = 0
	fire_timer = maxf(0, fire_timer - delta)
	# Only a real cooldown crossing on the visible ability. No replay on
	# switching, resuming or spending a field charge in the pause screen.
	var cooling := shield_timer > 0.0 if scoped else dash_timer > 0.0
	dash_timer = maxf(0, dash_timer - delta)
	shield_timer = maxf(0, shield_timer - delta)
	if cooling and ui.page == "play" and (shield_timer == 0.0 if scoped else dash_timer == 0.0 and transition == 0.0):
		sound.ready_signal(scoped)
	shield_left = maxf(0, shield_left - delta)
	grace_left = maxf(0, grace_left - delta)
	grace_cooldown = maxf(0, grace_cooldown - delta)
	volley_timer = maxf(0, volley_timer - delta)
	feedback_time = maxf(0, feedback_time - delta)
	damage_flash = maxf(0, damage_flash - delta)
	shield.visible = shield_left > 0 and (not scoped or shoulder_clear)
	_move_player(delta)
	if sprint and not no_guide:
		sprint_ghost.tick(elapsed, player.position, scoped)
	_update_waypoint()
	_update_dispatch(delta)
	if state != "play":
		return
	district.update_roofs(player.position)
	overhead.position = overhead.position.lerp(player.position + Vector3.UP * 32.0, 1.0 - exp(-10 * delta))
	overhead.size = lerpf(overhead.size, map_size, 1.0 - exp(-11 * delta))
	scope.fov = lerpf(scope.fov, scope_fov, 1.0 - exp(-13 * delta))
	if scoped:
		_update_aim_camera(delta)
	else:
		aim_lock = false
	_pose_viewmodel()
	spawn_timer -= delta
	var profile: Dictionary = RUN_PROFILES[run_difficulty]
	var wave_pressure := mini(4, waves_cleared) if run_format == ENDLESS else 0
	if not sprint and spawn_timer <= 0 and relay_stage < 3 and bots.size() < (6 + heat_level + int(profile.crowd) + wave_pressure):
		_spawn_bot()
		spawn_timer = maxf(1.8, 5.5 - float(heat_level - 1) * 0.78 - wave_pressure * 0.13) * active_map.spawn_scale * float(profile.interval)
	_update_bots(delta)
	_update_bolts(delta)
	if state != "play":
		return
	_update_sparks(delta)
	_update_pickups(delta)
	if touch_mode and not scoped and health < 100:
		_interact(true)
	_check_challenge()
	ui.refresh()

func _recoil_weight() -> float:
	return pow(clampf(fire_timer / FIRE_RECOVERY, 0.0, 1.0), 2.15)

func _brace_weight() -> float:
	if not scoped or shield_left <= 0.0:
		return 0.0
	return smoothstep(0.0, 1.0, minf((SHIELD_DURATION - shield_left) / 0.10, shield_left / 0.16))

func _pose_viewmodel() -> void:
	var brace := 0.0 if ui.reduce_motion else _brace_weight()
	var kick := 0.0 if ui.reduce_motion else _recoil_weight()
	# Mesh only: the active camera basis and shot ray are never animated.
	weapon.position = WEAPON_REST + Vector3(-0.14 * brace, -0.08 * brace + 0.03 * kick, 0.034 * brace + 0.112 * kick)
	weapon.rotation = Vector3(0.14 * kick - 0.13 * brace, 0.06 * brace, -0.09 * brace - 0.015 * kick)
	var shield_paint := shield.material_override as StandardMaterial3D
	var tint := shield_paint.albedo_color
	tint.a = (0.11 if ui.reduce_flash else 0.22)
	shield_paint.albedo_color = tint

func _toggle_waypoint() -> void:
	if no_guide:
		return
	if manual_mark.is_finite():
		manual_mark = Vector3.INF
	else:
		var point := player.position + _cursor_offset()
		var limit := District.EDGE - 0.25 - PLAYER_RADIUS
		manual_mark = Vector3(clampf(point.x, -limit, limit), 0, clampf(point.z, -limit, limit))
	_update_waypoint()
	ui.refresh()

func _update_waypoint() -> void:
	if manual_mark.is_finite() and player.position.distance_squared_to(manual_mark) <= 0.9 * 0.9:
		manual_mark = Vector3.INF

func _cursor_offset() -> Vector3:
	var mouse := get_viewport().get_mouse_position()
	var target := overhead.project_position(mouse, overhead.position.y)
	return Vector3(target.x - player.position.x, 0, target.z - player.position.z)

func _move_player(delta: float) -> void:
	var desired := Vector3.ZERO
	var animation := "idle"
	if scoped:
		if pad_id >= 0:
			_look_delta(_stick(pad_look), 2.75 * delta * PAD_SPEEDS[pad_speed])
		player.rotation.y = yaw
		animation = "aim"
	elif transition <= 0:
		if motion_lock and get_viewport().get_mouse_position().distance_to(lock_origin) > 12:
			motion_lock = false
		if dash_left > 0:
			dash_left -= delta
			desired = dash_direction * 17.0
			animation = "dash"
		elif not walk_keys.is_empty() or touch_mode or pad_id >= 0:
			var axis := _move_axis()
			desired = (Vector3(axis.x, 0, axis.y) * move_sensitivity).limit_length() * 7.0
			animation = "run" if desired.length() > 4.8 else "walk" if desired.length() > 0.45 else "idle"
		elif not motion_lock and not ui.blocks_movement():
			var offset := _cursor_offset()
			var speed := clampf((offset.length() - dead_zone) * 1.8 * move_sensitivity, 0, 7.0)
			desired = offset.normalized() * speed
			animation = "run" if speed > 4.8 else "walk" if speed > 0.45 else "idle"
		if desired.length_squared() > 0.06:
			var angle := atan2(-desired.x, -desired.z)
			if animation == "walk" and absf(angle_difference(player.rotation.y, angle)) > 0.9:
				animation = "turn"
			player.rotation.y = lerp_angle(player.rotation.y, angle, 1.0 - exp(-14 * delta))
	player.velocity = player.velocity.lerp(desired, 1.0 - exp(-21 * delta))
	player.move_and_slide()
	var strength := minf(1.0, player.velocity.length() / 4.0)
	if scoped and fire_timer > 0:
		animation = "fire"
		strength = _recoil_weight()
	elif scoped and shield_left > 0:
		animation = "shield"
		strength = _brace_weight()
	Models.animate(avatar, animation, elapsed, strength, delta)

func _actor_contact_mesh() -> PlaneMesh:
	if contact_mesh == null:
		var paint := Shader.new()
		paint.code = """
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_draw_never;
void fragment() {
	float r = length((UV - vec2(0.5)) * 2.0);
	ALBEDO = vec3(0.027, 0.039, 0.075);
	ALPHA = (1.0 - smoothstep(0.23, 0.96, r)) * 0.44;
}
"""
		var material := ShaderMaterial.new()
		material.shader = paint
		contact_mesh = PlaneMesh.new()
		contact_mesh.size = Vector2(1.54, 1.07)
		contact_mesh.material = material
	return contact_mesh

func _body(layer: int, mask: int, radius: float, height: float) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	body.collision_layer = layer
	body.collision_mask = mask
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = radius
	capsule.height = height
	shape.shape = capsule
	shape.position.y = height * 0.5 + 0.02
	body.add_child(shape)
	# A small shared projected contact cue reads even with mobile shadows off.
	var contact := MeshInstance3D.new()
	contact.mesh = _actor_contact_mesh()
	contact.position.y = 0.072 if str(active_map.id) == "quarantine" else 0.032
	contact.scale = Vector3.ONE * (radius / 0.42)
	contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(contact)
	arena.add_child(body)
	return body

func _mesh(shape: Mesh, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = shape
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.7
	node.material_override = material
	return node

func _ability() -> void:
	if transition > 0 and not scoped:
		return
	if scoped and shield_timer <= 0:
		shield_timer = SHIELD_RECOVERY
		shield_left = SHIELD_DURATION
		_notice("SHIELD ACTIVE", 1.4)
	elif not scoped and dash_timer <= 0:
		if not walk_keys.is_empty() or touch_mode or pad_id >= 0:
			# Touch and pad axes have already passed their own dead zones.
			var axis := _move_axis()
			dash_direction = -player.basis.z if axis.is_zero_approx() else Vector3(axis.x, 0, axis.y).normalized()
		else:
			var offset := _cursor_offset()
			dash_direction = offset.normalized() if offset.length() > dead_zone else -player.basis.z
		dash_timer = DASH_RECOVERY
		dash_left = 0.19
		_burst(player.position + Vector3.UP * 0.3, CYAN, 8)

func _fire() -> void:
	if state != "play" or fire_timer > 0:
		return
	run_shots += 1
	fire_timer = FIRE_RECOVERY
	var direction := -Basis.from_euler(Vector3(pitch, yaw, 0)).z
	var origin := player.position + Vector3.UP * 1.54
	_bolt(origin, direction, true)
	if not ui.reduce_flash:
		_burst(origin + direction * 0.75 if shoulder_clear else scope.to_global(Vector3(0.38, -0.29, -1.0)), CYAN, 4)

func _bolt(origin: Vector3, direction: Vector3, friendly: bool) -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 0.095 if friendly else 0.15
	sphere.height = sphere.radius * 2
	var node := _mesh(sphere, CYAN if friendly else _enemy_tint())
	arena.add_child(node)
	node.position = origin
	node.look_at(origin + direction)
	node.scale.z = 3.5 if friendly else 1.6
	bolts.append({"node": node, "velocity": direction * (55.0 if friendly else active_map.projectile), "friendly": friendly, "life": 2.1})

func _ray(from: Vector3, to: Vector3, mask: int) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to, mask)
	query.collide_with_areas = (mask & HURTBOX_LAYER) != 0
	return get_world_3d().direct_space_state.intersect_ray(query)

func _ring(tint: Color, size: float) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.inner_radius = size * 0.86
	torus.outer_radius = size
	torus.rings = 24
	torus.ring_segments = 6
	var ring := _mesh(torus, tint)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(ring.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return ring

func _update_dispatch(delta: float) -> void:
	if relay_stage >= 3:
		if interceptor_wait > 0.0:
			interceptor_wait -= delta
			if interceptor_wait <= 0:
				_spawn_bot(true)
		return
	relay_beacon.visible = not scoped
	relay_beacon.scale = Vector3.ONE if ui.reduce_motion else Vector3.ONE * (1.0 + sin(elapsed * 5.4) * 0.075)
	var near := player.position.distance_to(relay_position()) <= 0.92
	if not near:
		relay_requires_clear = false
	if scoped or not near or relay_requires_clear:
		return
	relay_stage += 1
	if sprint:
		# Round cumulative timestamps first. Displayed legs sum to the saved PB.
		sprint_splits.append(clampi(roundi(elapsed * 1000.0), 1, 29999))
	if sound.relay_chime:
		sound.cue(&"relay")
	if relay_stage == 3:
		relay_beacon.hide()
		if sprint:
			_end_sprint(true)
			return
		interceptor_wait = 2.0
		if pulse_circuit():
			_notice("PULSE  •  Short then long beats. Move on violet!", 2.8)
			return
		var lines: Array = story_beat().get("relays", [])
		_notice(str(lines[2]) if lines.size() > 2 else "ALL SIGNALS LINKED  •  INTERCEPTOR INBOUND", 2.8)
	else:
		relay_beacon.position = relay_position() + Vector3.UP * 0.11
		if sprint:
			var report := "RELAY %d   /   %.3fs total" % [4 - relay_stage if reverse_sprint else relay_stage, sprint_splits.back() / 1000.0]
			var pace := sprint_pace(relay_stage - 1)
			if not pace.is_empty():
				report += "   •   " + pace + " vs last"
			_notice(report, 1.8)
			return
		var lines: Array = story_beat().get("relays", [])
		_notice(str(lines[relay_stage - 1]) if lines.size() >= relay_stage else "RELAY %d LINKED  •  KEEP MOVING" % relay_stage, 1.8)

func _attach_hit_zones(body: CharacterBody3D, profile: Dictionary, scale_factor: Vector3) -> void:
	var hurtbox := Area3D.new()
	hurtbox.name = "CombatHitZones"
	hurtbox.monitoring = false
	hurtbox.monitorable = false
	hurtbox.collision_layer = HURTBOX_LAYER
	hurtbox.collision_mask = 0
	body.add_child(hurtbox)
	for zone in profile.zones:
		var box := BoxShape3D.new()
		box.size = Vector3(zone[1]) * scale_factor
		var shape := CollisionShape3D.new()
		shape.shape = box
		shape.position = Vector3(zone[0]) * scale_factor
		hurtbox.add_child(shape)

func pulse_circuit() -> bool:
	return not sprint and run_format == ENDLESS and wave_index % 3 == 0

func pulse_label() -> String:
	for bot in bots:
		if bot.get("pulse", false):
			if bot.marker.visible:
				return "PULSE  /  MOVE NOW"
			return "PULSE  /  SHORT BEAT" if bot.short_beat else "PULSE  /  LONG BEAT"
	return "PULSE INBOUND"

func _spawn_bot(boss: bool = false) -> void:
	var points: Array = district.spawn_points.duplicate()
	# Keep arrivals reproducible under the run seed, not the global UI RNG.
	for i in range(points.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: Vector3 = points[i]
		points[i] = points[j]
		points[j] = swap
	var chosen: Vector3 = points[0]
	var farthest := -1.0
	for point in points:
		var distance := player.position.distance_to(point)
		if distance > 11.0 and not boss:
			# Keep a free corner if another actor is waiting at this one.
			# If all four are busy, use the original farthest-point fallback.
			var free_corner := true
			for bot in bots:
				if Vector3(point).distance_squared_to(bot.body.position) < 1.0:
					free_corner = false
					break
			if free_corner:
				chosen = point
				break
		if boss:
			for bot in bots:
				distance -= maxf(0.0, 4.0 - Vector3(point).distance_to(bot.body.position)) * 5.0
		if distance > farthest:
			chosen = point
			farthest = distance
	var body := _body(4, 1 | 2 | 4, 0.42, 1.69)
	body.position = chosen
	var model := Roster.enemy(active_map.kind)
	body.add_child(model)
	var enemy_hp: int = active_map.hp
	var skimmer := false
	if run_difficulty == 2 and not sprint and not boss:
		surge_arrivals += 1
		skimmer = surge_arrivals % 4 == 0
		if skimmer:
			enemy_hp = 1
			var rim := _enemy_cue("skimmer", 0.78, 0.90, 24, Color("#c1ff43"), true)
			rim.name = "Skimmer"
			rim.position.y = 0.09
			body.add_child(rim)
			var tag := Label3D.new()
			tag.text = "SKIMMER"
			tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tag.font_size = 36
			tag.pixel_size = 0.007
			tag.outline_size = 9
			tag.modulate = Color("#c1ff43")
			tag.position.y = 2.05
			body.add_child(tag)
	var dimensions := Vector3(1.47, 1.18, 1.47) if boss else Vector3.ONE
	var profile: Dictionary = ENEMY_HITS[active_map.kind]
	_attach_hit_zones(body, profile, dimensions)
	var pulse := boss and pulse_circuit()
	if boss:
		model.scale = dimensions
		interceptor_max_hp = int(INTERCEPTORS[map_index].hp)
		if run_format == ENDLESS:
			interceptor_max_hp += mini(12, 2 * waves_cleared)
		interceptor_hp = interceptor_max_hp
		enemy_hp = interceptor_max_hp
		var nameplate := Label3D.new()
		nameplate.text = "PULSE" if pulse else interceptor_name.to_upper()
		nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		nameplate.font_size = 40
		nameplate.pixel_size = 0.008
		nameplate.outline_size = 8
		nameplate.modulate = Color("#df9cff") if pulse else Color("#ffbc62")
		nameplate.position.y = 2.5
		body.add_child(nameplate)
	var marker := _enemy_cue("pulse", 0.72, 0.91, 24, Color("#df9cff"), true) if pulse else _enemy_cue("warning", 0.54, 0.60, 24, Color("#ffc56b"), false)
	marker.position.y = 0.055
	marker.hide()
	body.add_child(marker)
	var overhead_rim: Node3D
	if active_map.kind == "monster":
		overhead_rim = _guardian_overhead_rim(body, dimensions.x)
	bots.append({"overhead_rim": overhead_rim, "body": body, "model": model, "marker": marker, "hp": enemy_hp, "boss": boss, "aim_height": float(profile.aim) * dimensions.y, "emitter_height": float(profile.emitter) * dimensions.y, "attack": rng.randf_range(0.6, 1.4), "route_time": 0.0, "route": PackedVector3Array(), "seen": false})

	if skimmer:
		bots.back()["skimmer"] = true
	if pulse:
		var leader := bots.back() as Dictionary
		leader.pulse = true
		leader.short_beat = true
		leader.attack = PULSE_SHORT

# Immutable mesh/material pairs shared across encounters.
# Keep live visibility and pulse transforms on independent MeshInstances.
func _enemy_cue(key: String, inner: float, outer: float, rings: int, tint: Color, clear_fog: bool) -> MeshInstance3D:
	var node: MeshInstance3D
	if not _cue_meshes.has(key):
		var arc := TorusMesh.new()
		arc.inner_radius = inner
		arc.outer_radius = outer
		arc.rings = rings
		arc.ring_segments = 6
		node = _mesh(arc, tint)
		var mat := node.material_override as StandardMaterial3D
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.disable_fog = clear_fog
		_cue_meshes[key] = [arc, mat]
	else:
		node = MeshInstance3D.new()
		node.mesh = _cue_meshes[key][0]
		node.material_override = _cue_meshes[key][1]
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

# Signal Fault's dark guardian blends into the purple floor at overhead distance.
# A cool, quiet ring denotes its silhouette, distinct from the orange danger cue.
func _guardian_overhead_rim(body: Node3D, weight: float) -> Node3D:
	var root := Node3D.new()
	root.name = "OverheadGuardianContrast"
	body.add_child(root)
	root.position.y = 0.09
	root.scale = Vector3.ONE * weight
	root.visible = not scoped
	for coat in [0, 1]:
		var piece := _enemy_cue("outline", 0.55, 0.73, 18, Color("#221439"), true) if coat == 0 else _enemy_cue("inlay", 0.59, 0.69, 18, Color("#c7dbff"), true)
		piece.scale.y = 0.10
		piece.position.y = float(coat) * 0.018
		root.add_child(piece)
	return root

func _update_bots(delta: float) -> void:
	var ranged: bool = active_map.projectile > 0.0
	for bot in bots:
		var body: CharacterBody3D = bot.body
		var offset := player.position - body.position
		var dist := offset.length()
		var eye := body.position + Vector3.UP * float(bot.emitter_height)
		var sees := dist < 19 and _ray(eye, player.position + Vector3.UP * 1.08, 1).is_empty()
		if sees and not bot.seen:
			bot.attack = maxf(bot.attack, BOT_REACTION)
		bot.seen = sees
		var step := offset
		if not sees:
			bot.route_time -= delta
			if bot.route_time <= 0:
				bot.route = district.walk_path(body.position, player.position)
				bot.route_index = 0
				bot.route_time = rng.randf_range(0.27, 0.48)
			var route: PackedVector3Array = bot.route
			var waypoint := int(bot.get("route_index", 0))
			while waypoint < route.size():
				var to_waypoint := route[waypoint] - body.position
				to_waypoint.y = 0
				if to_waypoint.length_squared() > 0.36:
					step = to_waypoint
					break
				waypoint += 1
			bot.route_index = waypoint
		var moving := (not sees or dist > float(active_map.reach)) and step.length_squared() > 0.03
		var skimmer: bool = bot.get("skimmer", false)
		var speed := float(active_map.speed) + elapsed * 0.009
		speed = minf(4.5, speed + 0.55) if skimmer else minf(4.1, speed)
		body.velocity = step.normalized() * speed if moving else Vector3.ZERO
		body.move_and_slide()
		if step.length_squared() > 0.01:
			body.rotation.y = lerp_angle(body.rotation.y, atan2(-step.x, -step.z), 1.0 - exp(-10 * delta))
		var in_range: bool = sees and dist <= (15.0 if ranged else float(active_map.reach))
		var pulse: bool = bot.get("pulse", false)
		var tell := PULSE_TELL if pulse else (0.85 if skimmer else 0.58)
		if in_range and not bot.get("in_range", false):
			bot.attack = maxf(float(bot.attack), tell if pulse or skimmer else BOT_REACTION)
		bot.in_range = in_range
		bot.attack -= delta
		var marker: MeshInstance3D = bot.marker
		var was_warning := marker.visible
		marker.visible = in_range and bot.attack <= tell
		if marker.visible:
			marker.scale = Vector3.ONE * lerpf(1.80 if skimmer else 1.05, 2.30 if skimmer else 1.54, clampf(1.0 - maxf(0.0, bot.attack) / tell, 0, 1))
		if in_range and bot.attack <= 0:
			if volley_timer > 0:
				bot.attack = volley_timer if pulse else rng.randf_range(0.1, 0.4)
			else:
				volley_timer = ENEMY_VOLLEY_GAP
				# One ordinary attack per beat. Only advance on an actual release.
				if pulse:
					bot.short_beat = not bot.short_beat
					bot.attack = PULSE_SHORT if bot.short_beat else PULSE_LONG
					marker.hide()
				else:
					bot.attack = rng.randf_range(1.25, 2.25)
				if ranged:
					_bolt(eye, (player.position + Vector3.UP * 1.08 - eye).normalized(), false)
				else:
					_burst(player.position + Vector3.UP * 0.9, active_map.accent, 5)
					_damage(_enemy_attack_damage())
					if state != "play":
						return
		# Follow only visible rising edges after release/volley arbitration.
		if pulse and not was_warning and marker.visible and state == "play":
			sound.cue(&"pulse")
		Models.animate(bot.model, "walk" if moving else "idle", elapsed, 0.7, delta)

func _update_bolts(delta: float) -> void:
	for i in range(bolts.size() - 1, -1, -1):
		var bolt := bolts[i]
		var node: Node3D = bolt.node
		var next: Vector3 = node.position + bolt.velocity * delta
		var hit := _ray(node.position, next, 1 | (HURTBOX_LAYER if bolt.friendly else 2))
		bolt.life -= delta
		if not hit.is_empty():
			_burst(hit.position, CYAN if bolt.friendly else _enemy_tint(), 7)
			if bolt.friendly and hit.collider is Area3D:
				_hit_bot(hit.collider.get_parent())
			elif hit.collider == player and state == "play":
				_damage(_enemy_attack_damage())
		if bolt.life <= 0 or not hit.is_empty():
			node.queue_free()
			bolts.remove_at(i)
		else:
			node.position = next

func _hit_bot(body: Object) -> void:
	if state != "play":
		return
	for i in range(bots.size()):
		var bot := bots[i]
		if bot.body != body:
			continue
		bot.hp -= 1
		run_hits += 1
		if bot.boss:
			interceptor_hp = maxi(0, bot.hp)
		hit_feedback = 0.14
		if bot.hp <= 0:
			run_kills += 1
			chain += 1
			chain_left = 5.5
			score += (1600 if bot.boss else 100) + mini(chain - 1, 4) * 25
			best_score = maxi(best_score, score)
			if run_format == MISSION and run_difficulty == 0 and rank_index < ROUTE_TARGETS.size() and score >= ROUTE_TARGETS[rank_index]:
				while rank_index < ROUTE_TARGETS.size() and score >= ROUTE_TARGETS[rank_index]:
					rank_index += 1
				_notice(["BRONZE SIGNAL", "SILVER SIGNAL", "GOLD SIGNAL"][rank_index - 1], 2.4)
			elif chain > 1:
				_notice("%d HIT CHAIN" % chain, 1.1)
			_burst(bot.body.position + Vector3.UP * 0.8, _enemy_tint(), 23)
			bot.body.queue_free()
			bots.remove_at(i)
			if bot.boss:
				if run_format == ENDLESS:
					_advance_wave()
				else:
					_finish_run()
		return

func _advance_wave() -> void:
	sound.cue(&"clear")
	waves_cleared += 1
	wave_index += 1
	health = mini(100, health + WAVE_RECOVERY)
	relay_stage = 0
	interceptor_hp = 0
	interceptor_max_hp = 0
	interceptor_wait = 0.0
	spawn_timer = maxf(2.0, spawn_timer)
	relay_beacon.position = relay_position() + Vector3.UP * 0.11
	relay_beacon.visible = not scoped
	relay_requires_clear = player.position.distance_to(relay_position()) <= 0.92
	_notice("CIRCUIT %d CLEARED  •  PAUSE FOR CHARGE OR EXTRACTION" % waves_cleared, 3.7)

func _sprint_route_key() -> Vector2i:
	return Vector2i(map_index, int(reverse_sprint))

func sprint_pace(index: int) -> String:
	if not sprint or index < 0 or index >= mini(sprint_splits.size(), sprint_reference.size()):
		return ""
	var difference := sprint_splits[index] - sprint_reference[index]
	if difference == 0:
		return "Level"
	return "%.3fs %s" % [absi(difference) / 1000.0, "ahead" if difference < 0 else "behind"]

func sprint_leg_ms(index: int) -> int:
	if index < 0 or index >= sprint_splits.size():
		return 0
	return sprint_splits[index] - (sprint_splits[index - 1] if index > 0 else 0)

# Practice ends without visiting normal dispatch score/history writers.
func _end_sprint(won: bool) -> void:
	if not sprint or state != "play":
		return
	if not no_guide:
		sprint_ghost.finish(_sprint_route_key(), elapsed, player.position)
		last_sprint_attempts[_sprint_route_key()] = sprint_splits.duplicate()
		var times := reverse_records if reverse_sprint else sprint_records
		times.finish(active_map.id, elapsed, won, simulate)
	if won:
		sound.cue(&"clear")
	_set_scope(false, false)
	defeat_time = 0.0
	manual_mark = Vector3.INF
	state = "victory" if won else "defeat"
	ui.show_page(state)

func _finish_run() -> void:
	if sprint or state not in ["play", "pause"]:
		return
	sound.cue(&"clear")
	history_error = RunHistory.record(self, true) != OK
	_save_run_record()
	_set_scope(false, false)
	manual_mark = Vector3.INF
	state = "victory"
	ui.show_page("victory")

func _enemy_tint() -> Color:
	return PURPLE if active_map.kind == "robot" else active_map.accent

func _save_run_record() -> void:
	if best_score > previous_run_best and not simulate:
		record.set_value(_record_group(run_difficulty, run_format), str(active_map.id), best_score)
		record.save(RECORD_PATH)

func _damage(amount: int = 12) -> void:
	if sprint or state != "play" or shield_left > 0 or dash_left > 0 or grace_left > 0:
		return
	health = maxi(0, health - amount)
	sound.cue(&"damage")
	damage_flash = 0.32
	if health == 0:
		history_error = RunHistory.record(self, false) != OK
		_save_run_record()
		_set_scope(false, false)
		defeat_time = 0.0
		manual_mark = Vector3.INF
		state = "defeat"
		ui.show_page("defeat")

func _interact(automatic: bool = false) -> void:
	var point := player.position if automatic else _cursor_offset() + player.position
	var nearest := INF
	var candidate: Dictionary = {}
	for item in pickups:
		var location: Vector3 = item.point
		var distance := location.distance_to(point)
		if item.delay <= 0 and distance < (0.88 if automatic else 1.5) and distance < nearest:
			nearest = distance
			candidate = item
	if candidate.is_empty():
		return
	if player.position.distance_to(candidate.point) > 3.1:
		_notice("MOVE CLOSER TO THE MED STATION", 1.8)
	elif not _ray(player.position + Vector3.UP, Vector3(candidate.point) + Vector3.UP, 1).is_empty():
		_notice("FIND A CLEAR PATH TO THE STATION", 1.8)
	elif health >= 100:
		_notice("HEALTH FULL", 1.2)
	else:
		health = mini(100, health + 36)
		sound.cue(&"heal")
		candidate.delay = 14.0
		candidate.node.hide()
		_burst(candidate.node.position, CYAN, 15)
		_notice("HEALTH RESTORED", 1.5)

func _update_pickups(delta: float) -> void:
	for item in pickups:
		var node: Node3D = item.node
		item.delay = maxf(0, item.delay - delta)
		node.visible = item.delay <= 0
		node.rotation.y = 0.0 if ui.reduce_motion else elapsed * 1.7
		node.position.y = 0.71 if ui.reduce_motion else 0.71 + sin(elapsed * 2.8) * 0.11

func _burst(at: Vector3, color: Color, count: int) -> void:
	var visible_count := count
	if ui.lower_fx:
		visible_count = mini(ceili(count / 3.0), maxi(0, LOW_FX_LIMIT - sparks.size()))
	var shape: BoxMesh
	if visible_count > 0:
		shape = BoxMesh.new()
		shape.size = Vector3.ONE * 0.075
	for i in range(count):
		# Simulation shares this generator. Consume every original draw even
		# at the cap, but allocate only the visible subset of meshes.
		var velocity := Vector3(rng.randf_range(-3, 3), rng.randf_range(0, 3), rng.randf_range(-3, 3))
		var life := rng.randf_range(0.16, 0.46)
		if i >= visible_count:
			continue
		var node := _mesh(shape, color)
		arena.add_child(node)
		node.position = at
		sparks.append({"node": node, "velocity": velocity, "life": life})

func _update_sparks(delta: float) -> void:
	for i in range(sparks.size() - 1, -1, -1):
		var spark := sparks[i]
		spark.life -= delta
		if spark.life <= 0:
			spark.node.queue_free()
			sparks.remove_at(i)
		else:
			spark.velocity.y -= 6.0 * delta
			spark.node.position += spark.velocity * delta
			spark.node.rotation.x += delta * 8.0
			spark.node.scale = Vector3.ONE * minf(1.0, spark.life * 6.0)

func _notice(message: String, seconds: float) -> void:
	feedback = message
	feedback_time = seconds

func _smoke_test() -> void:
	# The default-camera lane must not inherit a saved third-person preference.
	set_combat_view(0)
	_expect(state == "menu", "boot to menu")
	var splash_path := str(ProjectSettings.get_setting("application/boot_splash/image"))
	_expect(splash_path == "res://assets/viewbreak/ui/boot_splash.png" and FileAccess.file_exists(splash_path)
		and ResourceLoader.exists(splash_path), "custom splash is available to boot and deployment")
	ui.show_page("controls")
	_expect(ui.page == "controls", "controls page")
	ui.show_page("settings")
	_expect(ui.page == "settings", "settings page")
	ui.show_page("sweep")
	await get_tree().process_frame
	var sweep: Node = ui.menu.get_child(-1)
	var saved_menu_state := [state, health, elapsed, score, best_score]
	sweep._choose_pace(sweep.PRECISION)
	sweep._start()
	sweep._select(sweep.ORDER[sweep.position_index])
	var decoy: int = sweep._decoy_port()
	var live_port: int = sweep.ORDER[sweep.position_index]
	if decoy >= 0:
		sweep._select(decoy)
	_expect(decoy >= 0 and decoy != live_port and sweep.caught == 1 and sweep.decoy_hits == 1
		and sweep.streak == 0 and sweep.ORDER[sweep.position_index] == live_port, "Precision Sweep distinguishes decoy from live target")
	ui.show_page("menu")
	_expect(saved_menu_state == [state, health, elapsed, score, best_score], "Precision practice leaves normal run untouched")
	await get_tree().process_frame
	await get_tree().process_frame
	_click_button("Play")
	_expect(ui.page == "characters" and Roster.CHARACTERS.size() == 10, "Play opens the ten-character roster")
	await get_tree().process_frame
	_click_button("Daily dispatch")
	_expect(ui.page == "maps" and state == "menu", "daily dispatch previews a pairing before launch")
	await get_tree().process_frame
	var daily_courier := character_index
	_click_button("Practice weakest")
	_expect(ui.page == "maps" and map_index >= 0 and map_index < MAPS.size() and character_index == daily_courier,
		"practice picks a valid sector without replacing the courier")
	_click_button("Difficulty: Standard")
	_expect(run_difficulty == 1 and ui.page == "maps", "Scout mode selectable before deploy")
	_click_button("Difficulty: Scout")
	_expect(run_difficulty == 2 and ui.page == "maps", "Surge mode selectable before deploy")
	_click_button("Difficulty: Surge")
	_expect(run_difficulty == 0 and ui.page == "maps", "Standard mode retains default smoke rules")
	_click_button("Format: Mission")
	_expect(run_format == ENDLESS and ui.page == "maps", "Endless format selectable before deploy")
	_click_button("Format: Endless")
	_expect(run_format == MISSION and ui.page == "maps", "Mission format restores default smoke rules")
	_click_button("Back")
	await get_tree().process_frame
	for index in Roster.CHARACTERS.size():
		var entry: Dictionary = Roster.CHARACTERS[index]
		_click_button("%s\n%s" % [entry.name, entry.role])
		_expect(character_index == index and ui.menu.get_child(0).region_label.text == entry.region,
			"select and show home region for " + str(entry.name))
	_click_button("Choose map")
	_expect(ui.page == "maps", "character screen opens map selection")
	await get_tree().process_frame
	for index in MAPS.size():
		var entry: Dictionary = MAPS[index]
		_click_button("%s\n%s" % [entry.name, entry.faction])
		_expect(map_index == index, "select map " + str(entry.name))
	_click_button("Back")
	_expect(ui.page == "characters" and character_index == 9, "Back retains the chosen character")
	await get_tree().process_frame
	var first: Dictionary = Roster.CHARACTERS[0]
	_click_button("%s\n%s" % [first.name, first.role])
	_click_button("Choose map")
	await get_tree().process_frame
	_expect(map_index == 3, "returning to maps retains the chosen map")
	_click_button("%s\n%s" % [MAPS[0].name, MAPS[0].faction])
	_click_button("Deploy")
	_expect(ui.page == "loading" and state == "loading", "deploy enters loading page")
	for attempt in 120:
		if state == "play":
			break
		await get_tree().process_frame
	_expect(ui.page == "play" and state == "play", "loading completes in gameplay")
	await get_tree().physics_frame
	await get_tree().physics_frame
	_expect(health == 100 and not scoped and overhead.current, "new run and overhead camera")
	var initial := player.position
	var previous_zoom := map_size
	_test_mouse(MOUSE_BUTTON_WHEEL_UP, true)
	_expect(map_size > previous_zoom, "wheel expands map")
	_test_mouse(MOUSE_BUTTON_WHEEL_DOWN, true)
	_expect(is_equal_approx(map_size, previous_zoom), "wheel closes map")
	_test_mouse(MOUSE_BUTTON_MIDDLE, true)
	await get_tree().create_timer(0.12).timeout
	_expect(dash_timer > 0 and player.position.distance_to(initial) > 0.65, "dash moves the character")
	_test_mouse(MOUSE_BUTTON_RIGHT, true)
	var position_at_switch := player.position
	_expect(scoped and scope.current and not avatar.visible, "right mouse enters 3D")
	await get_tree().create_timer(0.25).timeout
	_expect(player.position.distance_to(position_at_switch) < 0.05, "scope holds world position")
	var motion := InputEventMouseMotion.new()
	motion.screen_relative = Vector2(35, -22)
	var old_yaw := yaw
	var old_pitch := pitch
	_input(motion)
	_expect(not is_equal_approx(old_yaw, yaw) and (pitch < old_pitch if invert_y else pitch > old_pitch), "captured mouse look")
	_test_mouse(MOUSE_BUTTON_WHEEL_UP, true)
	_expect(scope_fov < 70, "wheel zooms scope")
	_test_mouse(MOUSE_BUTTON_MIDDLE, true)
	_damage()
	_expect(shield_left > 0 and health == 100, "shield absorbs damage")
	_test_mouse(MOUSE_BUTTON_LEFT, true)
	_expect(not bolts.is_empty(), "left mouse launches energy projectile")
	_test_mouse(MOUSE_BUTTON_RIGHT, false)
	_expect(not scoped and overhead.current and avatar.visible and motion_lock, "release restores 2D and movement lock")
	for index in Roster.CHARACTERS.size():
		var fixture := Roster.character(index)
		Models.animate(fixture, "idle", 0.0, 0.0)
		var arm := fixture.get_node("Body/ArmR") as Node3D
		var before := arm.rotation.x
		Models.animate(fixture, "aim", 0.0, 0.0, 1.0 / 60.0)
		var blended := arm.rotation.x
		Models.animate(fixture, "aim", 0.0, 0.0)
		var target := arm.rotation.x
		_expect(absf(blended - before) > 0.001 and absf(blended - target) > 0.001,
			"aim pose blends for " + str(Roster.CHARACTERS[index].name))
		Models.animate(fixture, "walk", 0.0, 1.0, 1.0 / 60.0)
		var phase := float(fixture.get_meta("gait_phase"))
		Models.animate(fixture, "run", 100.0, 1.0, 1.0 / 60.0)
		_expect(is_equal_approx(float(fixture.get_meta("gait_phase")), fposmod(phase + 13.0 / 60.0, TAU)),
			"walk/run phase continuity for " + str(Roster.CHARACTERS[index].name))
		fixture.free()
	_spawn_bot()
	var bot: CharacterBody3D = bots[0].body
	_hit_bot(bot)
	_hit_bot(bot)
	_expect(score == 100 and bots.is_empty(), "robot defeat awards score")
	shield_left = 0
	grace_left = 0
	_damage()
	_expect(health == 88, "unshielded damage")
	await get_tree().process_frame
	_click_button("Pause")
	_expect(state == "pause" and ui.page == "pause", "pause page")
	await get_tree().process_frame
	_click_button("Resume")
	_expect(state == "play", "resume")
	for i in range(8):
		_damage()
	_expect(state == "defeat" and ui.page == "defeat", "defeat page")
	await get_tree().process_frame
	_click_button("Restart")
	_expect(state == "play" and health == 100 and score == 0 and bots.is_empty() and bolts.is_empty(), "restart resets run")
	for index in range(1, MAPS.size()):
		character_index = index
		map_index = index
		start()
		await get_tree().physics_frame
		_spawn_bot()
		_expect(loaded_map_index == index and active_map.kind == MAPS[index].kind
			and district.spawn_points.size() > 0 and not pickups.is_empty()
			and bots[0].hp == active_map.hp and is_instance_valid(avatar), "deploy and spawn " + str(active_map.faction))
	# Rapid view round trips must keep a single active run on every sector.
	for index in MAPS.size():
		map_index = index
		start()
		await get_tree().physics_frame
		_spawn_bot()
		var before_player := player
		var before_bot: CharacterBody3D = bots[0].body
		var before_position := player.position
		var before_clock := elapsed
		var before_health := health
		var before_score := score
		var intact := true
		for attempt in 8:
			_set_scope(true)
			intact = intact and scoped and scope.current and not overhead.current
			_set_scope(false)
			intact = intact and not scoped and overhead.current and not scope.current
			intact = intact and player == before_player and player.position == before_position
			intact = intact and health == before_health and elapsed == before_clock and score == before_score
			intact = intact and not bots.is_empty() and bots[0].body == before_bot
		_expect(intact and loaded_map_index == index, "live-run continuity through 16 view swaps: " + str(MAPS[index].id))
	print("Viewbreak smoke: ", "FAIL" if smoke_failed else "PASS")
	get_tree().quit(1 if smoke_failed else 0)

func _click_button(caption: String) -> void:
	for control in ui.root.find_children("*", "Button", true, false):
		if control.text != caption or not control.is_visible_in_tree():
			continue
		var center: Vector2 = control.get_global_rect().get_center()
		var move := InputEventMouseMotion.new()
		move.position = center
		get_viewport().push_input(move, true)
		for pressed in [true, false]:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = pressed
			click.position = center
			get_viewport().push_input(click, true)
		return
	_expect(false, "visible button " + caption)

func _test_mouse(button: MouseButton, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	if button == MOUSE_BUTTON_RIGHT or (scoped and button == MOUSE_BUTTON_LEFT):
		_input(event)
	else:
		_unhandled_input(event)

func _expect(condition: bool, caption: String) -> void:
	print("%s %s" % ["PASS" if condition else "FAIL", caption])
	smoke_failed = smoke_failed or not condition
