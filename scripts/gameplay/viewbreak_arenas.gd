extends "res://scripts/gameplay/district.gd"
## Viewbreak's four original environments. Data IDs stay stable for saved selection.
## Tall scenic silhouettes sit outside the playable boundary. All navigable cover uses
## the same mesh, solid collision, and navigation extent through District._solid.

const COAL := Color("#222b31")
const CONCRETE := Color("#596770")
const WET := Color("#3c5158")
const CREAM := Color("#ded4bb")
const SIGNAL := Color("#ffb65e")
const SEA := Color("#62dad2")
const BRICK := Color("#83594c")
const STEEL_BLUE := Color("#626a86")
const MOSS := Color("#849373")
const CRYSTAL := Color("#ae8fd0")

var arena_id: String
var _scenery: MultiMeshInstance3D
var _phase := 0.0
var _station_signs := {}

func _init(id: String) -> void:
	arena_id = id

func _ready() -> void:
	_build_lighting()
	match arena_id:
		"orbit":
			_shell("747181","211c46","f49aa4","ffdbcf")
			_orbit()
		"quarantine":
			_shell("9b8d69","5a9d98","ffefbb","fff1cd")
			_clinic()
		"rift":
			_shell("493958","19072f","ff6870","f5d5fc")
			_fault()
		_:
			_shell("746467","754058","ffb163","ffe0c6")
			_floodline()
	_sidewall_prints()
	_approach_markings()
	_relay_inlays()
	_north_landmark()
	_sector_pennants()
	_south_landmark()
	_sky_accents()
	_flush()
	_build_skyline_motion()
	for point in pickup_points:
		_pickup_landmark(point)
	_build_navigation()

# Shared silhouettes are drawn as instance buffers rather than one node per detail.
var batches := {}
func _part(p: Vector3, s: Vector3, tint: Color, kind := "box", rot := Vector3.ZERO, lit := false) -> void:
	var key := kind + ("+" if lit else "")
	if not batches.has(key):
		batches[key] = []
	batches[key].append([Transform3D(Basis.from_euler(rot).scaled_local(s), p), tint])

func _flush() -> MultiMeshInstance3D:
	var last: MultiMeshInstance3D
	for key: String in batches:
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		if key.begins_with("box"):
			multi.mesh = BoxMesh.new()
		elif key.begins_with("ball"):
			var orb := SphereMesh.new()
			orb.rings = 5
			orb.height = 1
			orb.radial_segments = 9
			multi.mesh = orb
		else:
			var drum := CylinderMesh.new()
			drum.height = 1
			drum.radial_segments = 6 if key.begins_with("rock") else 18
			drum.top_radius = 0.01 if key.begins_with("point") else (0.32 if key.begins_with("rock") else 0.5)
			multi.mesh = drum
		multi.instance_count = batches[key].size()
		for i in multi.instance_count:
			multi.set_instance_transform(i, batches[key][i][0])
			multi.set_instance_color(i, batches[key][i][1])
		var group := MultiMeshInstance3D.new()
		group.multimesh = multi
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		if key.ends_with("+"):
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		group.material_override = mat
		group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(group)
		last = group
	batches.clear()
	return last

# Paired road studs lead north along the central lane. These are paint, not
# objectives: stay off the active amber beacon and never pulse or react to waves.
func _approach_markings() -> void:
	var shoulder := 4.59
	var stripe := CREAM
	match arena_id:
		"orbit":
			shoulder = 5.58
			stripe = SEA
		"quarantine":
			shoulder = 3.7
			stripe = Color("a9e5bf")
		"rift":
			shoulder = 4.77
			stripe = CRYSTAL
	for side in [-1, 1]:
		for z in [18, 10, 1, -10, -20]:
			var x: float = shoulder * side
			# One, two or three bars identify the south, middle or north stretch.
			# Keep these rectangular so they cannot resemble a relay or a direction cue.
			var bars := 1 if z > 5 else (3 if z < -5 else 2)
			_tile(x, z, 0.76, 1.21, INK, 0.079)
			for bar in bars:
				_tile(x, z + (bar - (bars - 1) * 0.5) * 0.31, 0.51, 0.17, stripe, 0.092)

# Neutral floor sockets remain visible at street level. Only the game's amber
# beacon denotes a live relay; the sockets never light up or imply travel order.
func _relay_inlays() -> void:
	var game := get_parent()
	if not game.has_method("relay_position"):
		return # Standalone geometry fixtures do not have the game route table.
	# Read the authored route once, not the live stage (Endless reverses the order).
	for point: Vector3 in game.RELAY_ROUTES[game.map_index]:
		for side in [-1, 1]:
			var x: float = point.x + side * 1.47
			if arena_id == "orbit":
				_tile(x, point.z, 0.49, 1.96, INK, 0.072)
			match arena_id:
				"orbit":
					for end in [-1, 1]:
						_tile(x, point.z + end * 0.49, 0.20, 0.72, SEA, 0.086)
				"quarantine":
					# Broad clinic brackets stay distinct from the pale paving
					# under street-view foreshortening. Leave the centre clear.
					x += side * 0.17
					_tile(x, point.z, 0.83, 2.74, INK, 0.072)
					_tile(x, point.z, 0.35, 2.24, Color("a9e5bf"), 0.086)
					for end in [-1, 1]:
						_tile(x - side * 0.42, point.z + end * 1.13, 0.66, 0.44, INK, 0.081)
				"rift":
					x += side * 0.17
					_tile(x, point.z, 0.83, 2.74, INK, 0.072)
					for cut in [-1, 0, 1]:
						_part(Vector3(x, 0.086, point.z + cut * 0.80), Vector3(0.45, 0.012, 0.45), CRYSTAL, "box", Vector3(0, PI/4, 0))
				"digital":
					# Tide gauges frame Floodline's sockets. Parallel stripes,
					# not chevrons: the route also runs in reverse.
					x += side * 0.17
					_tile(x, point.z, 0.83, 2.74, INK, 0.072)
					for dash in [-1, 0, 1]:
						var stripe := SEA if dash == 0 else CREAM
						_part(Vector3(x, 0.086, point.z + dash * 0.78),
							Vector3(0.61, 0.012, 0.49), stripe, "box", Vector3(0, 0.32, 0))

# Each north skyline has an asymmetric silhouette to recover orientation after
# a view change. All parts sit beyond the wall, in the existing static box batch.
func _north_landmark() -> void:
	match arena_id:
		"orbit":
			# A gantry with the access arm drawn back from the rocket.
			for x in [-8.5, -6.3]:
				_part(Vector3(x, 6.6, -29), Vector3(0.36, 13.2, 0.5), INK)
			for i in 4:
				var dx := 1.1 if i % 2 == 0 else -1.1
				_line(Vector3(-7.4 - dx, i * 3.2, -29), Vector3(-7.4 + dx, (i + 1) * 3.2, -29), 0.22, STEEL_BLUE)
			_part(Vector3(-6.1, 13.2, -29), Vector3(5.8, 0.7, 0.88), SCARLET)
			_part(Vector3(-3.45, 12.5, -29), Vector3(0.48, 1.0, 0.68), CREAM)
		"quarantine":
			# A striped windsock on the hospital's evacuation roof.
			_part(Vector3(-6.8, 11.3, -29), Vector3(0.18, 4.0, 0.18), COAL)
			for i in 5:
				_part(Vector3(-7.2 - 0.8 * i, 13.1 - i * 0.19, -29), Vector3(0.86, 1.36 - 0.2 * i, 0.52), SCARLET if i % 2 == 0 else CREAM, "box", Vector3(0, 0, 0.23))
		"rift":
			# A shattered, offset arc of masonry above the aperture.
			for i in 7:
				var angle := -1.07 + i * 0.19
				var radial := Vector3(sin(angle), cos(angle), 0)
				_part(Vector3(0, 6, -30) + radial * (11.8 + 0.34 * (i % 2)), Vector3(1.76, 0.93, 1.0), CRYSTAL if i % 3 == 1 else INK, "box", Vector3(0, 0, -angle))
		_:
			# A two-car commuter train halted on the east approach to the bridge.
			for x in [12.5, 19.3]:
				_part(Vector3(x, 5.82, -26.85), Vector3(6.45, 2.12, 1.02), CREAM)
				_part(Vector3(x, 5.30, -26.31), Vector3(6.42, 0.35, 0.10), SCARLET)
				for window in 4:
					_part(Vector3(x - 2.25 + 1.5 * window, 6.10, -26.31), Vector3(1.19, 0.80, 0.10), INK)

# The return leg used to face an empty horizon. One distant silhouette per
# sector distinguishes the southern edge from the north landmark, even in fog.
# These are static, unlit by gameplay signals, and clear of the 26 m perimeter.
func _south_landmark() -> void:
	match arena_id:
		"orbit":
			# The outpost's paired solar collectors on raised trestles.
			for side in [-1, 1]:
				var axis := Vector3(side * 8, 6.2, 44)
				_part(axis + Vector3.DOWN * 3.2, Vector3(0.63, 6.4, 0.70), COAL)
				_part(axis, Vector3(11.2, 4.8, 0.52), CREAM, "box", Vector3(0.21, 0, 0))
				for i in range(-2, 3):
					_part(axis + Vector3(2.17 * i, 0.06, -0.28), Vector3(2.00, 4.39, 0.12), Color("37305e"), "box", Vector3(0.21, 0, 0))
				# A pair of angled knee braces and a central collector rail.
				for brace in [-1, 1]:
					_line(axis + Vector3(0, -4.45, 0), axis + Vector3(3.6 * brace, -2.25, -0.46), 0.34, COAL)
				_part(axis + Vector3(0, 0.08, -0.38), Vector3(11.2, 0.19, 0.08), STEEL_BLUE, "box", Vector3(0.21, 0, 0))
		"quarantine":
			# A striped water tower in the clearing before the southern tree line.
			for side in [-1, 1]:
				_part(Vector3(-1 + side * 1.28, 2.25, 30.8), Vector3(0.22, 4.5, 0.22), COAL)
				_line(Vector3(-1 + side * 1.28, 1.2, 30.8), Vector3(-1 - side * 1.28, 4.4, 30.8), 0.14, COAL)
			_part(Vector3(-1, 5.4, 30.8), Vector3(3.6, 2.45, 3.6), Color("377063"), "tube")
			_part(Vector3(-1, 5.4, 30.8), Vector3(3.68, 0.48, 3.68), CREAM, "tube")
			_part(Vector3(-1, 6.7, 30.8), Vector3(3.92, 0.29, 3.92), BRICK, "tube")
			# A service ladder rises past the rim of the reservoir.
			for rail in [-1, 1]:
				_part(Vector3(-1.57 + 0.36 * rail, 5.08, 28.77), Vector3(0.11, 4.5, 0.11), COAL)
			for rung in 8:
				_part(Vector3(-1.57, 3.17 + rung * 0.54, 28.74), Vector3(0.78, 0.09, 0.12), COAL)
		"rift":
			# Twin leaning spires around a suspended violet shard.
			for side in [-1, 1]:
				_part(Vector3(side * 6.5, 2, 44), Vector3(5.3, 14.0, 5.3), INK, "rock", Vector3(0, 0, -side * 0.23))
				_part(Vector3(side * 8.55, 11.2, 44), Vector3(3.39, 5.6, 3.39), CRYSTAL, "point", Vector3(0, 0, -side * 0.23))
				_part(Vector3(0, 7 + side * 1.6, 44), Vector3(4.2, 3.2, 4.2), CRYSTAL if side > 0 else Color("92539c"), "point", Vector3(0, 0, 0 if side > 0 else PI))
				# Fragments follow a rising diagonal, framing rather than hiding the jewel.
				for shard in 3:
					var scale_factor := 0.93 - 0.20 * shard
					var drift := Vector3(side * (2.69 + 0.83 * shard), 7.0 + side * (1.26 + 1.58 * shard), 43.5)
					_part(drift, Vector3.ONE * scale_factor, CRYSTAL, "box", Vector3(0, 0, PI/4))
		_:
			# A waterfront loading crane with a single suspended cargo box.
			_part(Vector3(-4, 5, 43), Vector3(1.25, 10, 1.25), BRICK)
			_part(Vector3(1.3, 8.9, 43), Vector3(18.6, 0.75, 1.0), SCARLET)
			_part(Vector3(-5.5, 10.1, 43), Vector3(3.5, 1.8, 1.3), COAL)
			_line(Vector3(-4, 12.8, 43), Vector3(10.4, 9.2, 43), 0.14, COAL)
			_line(Vector3(-4, 12.8, 43), Vector3(-4, 10.0, 43), 0.31, SCARLET)
			for side in [-1, 1]:
				_part(Vector3(7.6 + side * 1.45, 7.1, 43), Vector3(0.13, 3.0, 0.13), INK)
			_part(Vector3(7.6, 4.5, 43), Vector3(4.6, 2.3, 2.3), WET)
			# Container corrugation and a cab window against the sunset.
			for rib in range(-2, 3):
				_part(Vector3(7.6 + 0.93 * rib, 4.5, 41.83), Vector3(0.21, 2.20, 0.13), CONCRETE)
			_part(Vector3(-5.63, 10.2, 42.31), Vector3(2.55, 0.96, 0.09), Color("b88b75"))

# Twin non-emissive pennants frame the last northbound approach. Fixed behind
# the wall so the same channel stays open in reverse on an Endless circuit.
func _sector_pennants() -> void:
	for side in [-1, 1]:
		var p := Vector3(side * 6.0, 3.32, -26.16)
		var tint := Color("a53424")
		match arena_id:
			"orbit": tint = Color("2f3566")
			"quarantine": tint = Color("245849")
			"rift": tint = Color("41234c")
		_part(p + Vector3(0, -1.0, -0.15), Vector3(0.15, 4.8, 0.14), COAL)
		_part(p + Vector3.UP * 1.32, Vector3(1.95, 0.13, 0.16), COAL)
		_part(p, Vector3(1.55, 2.58, 0.08), tint)
		_part(p + Vector3(0, -1.06, 0.06), Vector3(1.55, 0.12, 0.05), CREAM)
		var mark := p + Vector3(0, 0.13, 0.07)
		match arena_id:
			"orbit":
				# A ringed planet in projection.
				_part(mark, Vector3(0.89, 0.89, 0.09), CREAM, "ball")
				_part(mark + Vector3.BACK * 0.07, Vector3(1.41, 0.15, 0.03), SEA, "box", Vector3(0, 0, 0.45))
			"quarantine":
				# Paired sprouting leaves, distinct from a working medical cross.
				for leaf in [-1, 1]:
					_part(mark + Vector3(leaf * 0.25, leaf * 0.15, 0), Vector3(0.37, 0.93, 0.06), CREAM, "box", Vector3(0, 0, -leaf * 0.61))
			"rift":
				for half in [-1, 1]:
					_part(mark + Vector3.UP * half * 0.35, Vector3(0.53, 0.53, 0.06), CRYSTAL, "box", Vector3(0, 0, PI/4))
			_:
				# A bridge span cut into the warm transit flag.
				for column in [-1, 1]:
					_part(mark + Vector3.RIGHT * column * 0.39, Vector3(0.18, 1.13, 0.06), CREAM)
				_part(mark + Vector3.DOWN * 0.18, Vector3(1.31, 0.16, 0.07), CREAM)

# Far silhouettes frame the north skyline without adding motion or draw batches.
# Keep the middle clear: it carries the sector landmark and the objective banner.
func _sky_accents() -> void:
	match arena_id:
		"orbit":
			# A pair of long, broken orbital trails over the eastern ridge.
			for i in 2:
				var start := Vector3(28 + 8 * i, 18 + 0.8 * i, -61)
				var step := Vector3(1, 0.43, 0)
				_line(start, start + step * 1.3, 0.45, CREAM, true)
				_line(start + step * 1.9, start + step * 12.0, 0.25, Color("f4a5ad"), true)
				_line(start + step * 13.4, start + step * 17.0, 0.16, CRYSTAL, true)
		"quarantine":
			# Low banks of cream cloud over the tree line.
			for side in [-1, 1]:
				var bank := Vector3(side * 28, 15 + side, -52)
				for i in 4:
					var height := 2.4 if i != 1 else 4.2
					_part(bank + Vector3((i - 1.5) * 4.2, height * 0.43, 0), Vector3(7.4, height, 2.0), Color("ffeccc"), "ball")
		"rift":
			# Two broken fork silhouettes, far behind the outer columns.
			for side in [-1, 1]:
				var tip := Vector3(19 * side, 14.8, -42)
				var fork := tip + Vector3(side * 5.0, 5.6, 0)
				var elbow := fork + Vector3(-side * 3.2, -0.7, 0)
				_line(tip, fork, 0.25, CRYSTAL, true)
				_line(fork, elbow, 0.27, CRYSTAL, true)
				_line(elbow, elbow + Vector3(side * 7, 6.1, 0), 0.20, CRYSTAL, true)
				_line(fork, fork + Vector3(side * 6.1, 2.3, 0), 0.13, Color("ee8baa"), true)
		_:
			# Sunset breaks into thin peach strips across the riverside haze.
			for side in [-1, 1]:
				var cloud := Vector3(side * 31, 23.0 - side * 0.5, -53)
				_part(cloud, Vector3(16, 0.62, 0.38), Color("ffac80"), "box", Vector3.ZERO, true)
				_part(cloud + Vector3(side * 3, 0.61, 0), Vector3(9, 0.65, 0.38), Color("e89276"), "box", Vector3.ZERO, true)
				_part(cloud + Vector3(-side * 7, -1.22, 0), Vector3(7.3, 0.28, 0.3), Color("ffd192"), "box", Vector3.ZERO, true)

# A single rigid batch outside the playfield. No lighting pulses, particles or collision.
func _build_skyline_motion() -> void:
	match arena_id:
		"orbit":
			_part(Vector3.ZERO, Vector3(1.6, 1.9, 1.4), CREAM)
			_part(Vector3(0, 0, 0.75), Vector3(0.98, 1.1, 0.22), SIGNAL)
			for side in [-1, 1]:
				_part(Vector3(side * 2.84, 0, 0), Vector3(4.15, 1.62, 0.18), STEEL_BLUE)
				for i in 4:
					_part(Vector3(side * (1.38 + i), 0, 0.12), Vector3(0.9, 1.39, 0.09), COAL)
		"quarantine":
			for i in 3:
				var angle := i * TAU / 3
				var axis := Vector3.RIGHT.rotated(Vector3.BACK, angle)
				_part(axis * 1.35, Vector3(2.7, 0.4, 0.14), CREAM, "box", Vector3(0, 0, angle))
				_part(axis * 2.54, Vector3(0.32, 0.43, 0.17), SCARLET, "box", Vector3(0, 0, angle))
			_part(Vector3.ZERO, Vector3(0.72, 0.72, 0.45), COAL)
		"rift":
			for i in 3:
				var angle := i * TAU / 3
				var axis := Vector3.RIGHT.rotated(Vector3.BACK, angle)
				_part(axis * 5.4, Vector3(1.16, 1.16, 0.6), CRYSTAL, "box", Vector3(0, 0, angle + PI / 4))
				_part(axis * 4.15, Vector3(0.49, 0.49, 0.4), CREAM, "box", Vector3(0, 0, angle + PI / 4))
		_:
			_part(Vector3.ZERO, Vector3(3.1, 1.57, 1.05), SIGNAL)
			_part(Vector3(0, 0.2, 0.54), Vector3(2.85, 0.77, 0.1), INK)
			for side in [-1, 1]:
				_part(Vector3(side * 0.78, 0.78, 0), Vector3(0.13, 1.13, 0.15), COAL)
	_scenery = _flush()
	_pose_scenery()

# The roof tick already follows the live round; motion pauses with gameplay.
func update_roofs(player_position: Vector3) -> void:
	super.update_roofs(player_position)
	_phase = fmod(_phase + get_physics_process_delta_time() * TAU / 20.0, TAU)
	_pose_scenery()

func _pose_scenery() -> void:
	match arena_id:
		"orbit":
			_scenery.position = Vector3(16 + 4 * sin(_phase), 18 + cos(_phase), -42)
			_scenery.rotation.z = -0.27
		"quarantine":
			_scenery.position = Vector3(6, 12.5, -28)
			_scenery.rotation.z = _phase * 2
		"rift":
			_scenery.position = Vector3(0, 6, -28)
			_scenery.rotation.z = -_phase
		_:
			_scenery.position = Vector3(5.9 * sin(_phase), 2.85, -27.5)

# Fold the sidewall motif down onto the paving so the same landmark can be
# spotted from either camera. The dark footing is paint, not a raised curb.
func _sidewall_prints() -> void:
	var tint := SEA
	var slant := 0.48
	match arena_id:
		"orbit":
			tint = CREAM
			slant = 0.0
		"quarantine":
			tint = Color("a9e5bf")
			slant = 0.68
		"rift":
			tint = CRYSTAL
			slant = PI / 4
	for side: int in [-1, 1]:
		for z in [-9, -3, 3, 9]:
			_tile(side * 25.12, z, 1.31, 5.24, COAL, 0.067)
			_tile(side * 24.59, z, 0.11, 5.24, tint, 0.082)
			# Ferry slashes, orbital signal bars, paired leaves or cut gems.
			for n in 4:
				# Two separate pairs on the east bank, one framed pair on
				# the west. Repeat on the pavement without adding instances.
				var offset := (n - 1.5) * 0.88
				if side > 0:
					offset += -0.53 if n < 2 else 0.53
				var angle := -slant if arena_id == "quarantine" and (n + int(side < 0)) % 2 == 0 else slant
				var length := 0.78 if arena_id != "orbit" or n in [1, 2] else 0.4
				var width := 0.25
				if arena_id == "rift":
					length = 0.5
					width = 0.5
				if side < 0 and n in [0, 3]:
					offset *= 1.36
					angle = PI / 2
					length = 1.18
					width = 0.14
				_part(Vector3(side * 25.77, 0.77, z + offset), Vector3(0.023, length, width),
					tint, "box", Vector3(angle, 0, 0))
				_part(Vector3(side * 25.22, 0.083, z + offset), Vector3(length, 0.014, width),
					tint, "box", Vector3(0, side * angle, 0))

func _shell(base: String, top: String, horizon: String, light: String) -> void:
	var env := (get_child(0) as WorldEnvironment).environment
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(top)
	sky_mat.sky_horizon_color = Color(horizon)
	sky_mat.sky_curve = 0.32
	sky_mat.ground_horizon_color = Color(horizon)
	sky_mat.sun_angle_max = 0
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.ambient_light_color = Color(light)
	env.ambient_light_energy = 0.68
	# Keep the 32 m overhead board out of the haze; blend only distant skyline.
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 33.0
	env.fog_depth_end = 92.0
	env.fog_density = 0.42
	env.fog_light_color = Color(horizon)
	env.fog_sky_affect = 0
	var sun := get_child(1) as DirectionalLight3D
	sun.light_color = Color(light)
	sun.light_energy = 1.12
	_solid(self,Vector3(0,-0.31,0),Vector3(53,0.62,53),Color(base),false)
	for signum: float in [-1.0,1.0]:
		for side in [true,false]:
			var shift := Vector3(26,0,0) if side else Vector3(0,0,26)
			var extent := Vector3(0.42,1.52,52.3) if side else Vector3(52.3,1.52,0.42)
			_solid(self,shift*signum+Vector3.UP*0.76,extent,COAL,false)
			_part(shift*signum+Vector3.UP*1.53,extent*Vector3(1,0.055,1),CREAM)
			for n in range(-24,25,6):
				var p := shift*signum + (Vector3.BACK if side else Vector3.RIGHT)*n
				_part(p+Vector3.UP*0.88, Vector3(0.64,1.76,0.64),Color(base))
				_part(p+Vector3.UP*1.8, Vector3(0.64,0.1,0.64),SIGNAL,"box",Vector3.ZERO,true)

func _line(a: Vector3, b: Vector3, w: float, tint: Color, lit := false) -> void:
	var unit := (b-a).normalized()
	var angle := Quaternion(Vector3.UP,unit).get_euler()
	_part((a+b)*0.5,Vector3(w,a.distance_to(b),w),tint,"box",angle,lit)

func _tile(x: float,z: float,w: float,d: float,c: Color,y := 0.021) -> void:
	_part(Vector3(x,y,z),Vector3(w,0.012,d),c)

func _hoop(p: Vector3,r: float,w: float,col: Color,vertical := false,lit := false) -> void:
	var axis := Vector3.UP if vertical else Vector3.BACK
	for i in 36:
		var a := TAU*i/36
		var b := TAU*(i+1)/36
		_line(p+(Vector3.RIGHT*cos(a)+axis*sin(a))*r,p+(Vector3.RIGHT*cos(b)+axis*sin(b))*r,w,col,lit)

func _base(p: Vector3,s: Vector3,c: Color) -> void:
	# Preserve the original apron and physics extents. The low, non-emissive
	# seam shows where solid cover meets the floor without marking an objective.
	var trim := Color("ad826e") # Weathered bridge copper
	match arena_id:
		"orbit":
			trim = Color("8692ae") # Brushed blue steel
		"quarantine":
			trim = Color("bbb18d") # Sandstone footings
		"rift":
			trim = Color("936ca2") # Cut amethyst
	_tile(p.x, p.z, s.x + 0.47, s.z + 0.47, COAL, 0.066)
	_part(p + Vector3.UP * 0.096, Vector3(s.x + 0.32, 0.047, s.z + 0.32), trim)
	_part(p + Vector3.UP * 0.162, Vector3(s.x + 0.07, 0.09, s.z + 0.07), INK)
	_solid(self,p+Vector3.UP*s.y*0.5,s,c)

# The same district survives a same-map restart. Rebind each new item immediately;
# never infer availability from a second timer or recolor a shared material in place.
func bind_station(at: Vector3, item: Node3D) -> void:
	item.visibility_changed.connect(_show_station_state.bind(at, item))
	_show_station_state(at, item)

func _show_station_state(at: Vector3, item: Node3D) -> void:
	var sign: Dictionary = _station_signs[at]
	var ready_now := item.visible
	sign.upright.visible = ready_now
	sign.rail.material_override = _material(SEA, 0.58) if ready_now else _material(CONCRETE, 0)
	sign.bar.material_override = _material(WHITE, 0.43) if ready_now else _material(CREAM, 0)
	sign.lamp.material_override = _material(SEA, 1.1) if ready_now else _material(CONCRETE, 0)

func _pickup_landmark(at: Vector3) -> void:
	# A bright + becomes a dim minus when empty; the side lamp follows in street view.
	_box(self, at + Vector3.UP * 0.04, Vector3(1.65, 0.065, 1.65), DARK)
	var rail := _box(self, at + Vector3.UP * 0.078, Vector3(1.45, 0.02, 1.45), SEA, 0.58)
	_box(self, at + Vector3.UP * 0.092, Vector3(1.25, 0.018, 1.25), GRAPHITE)
	var bar := _box(self, at + Vector3.UP * 0.108, Vector3(1.02, 0.019, 0.24), WHITE, 0.43)
	var upright := _box(self, at + Vector3.UP * 0.109, Vector3(0.24, 0.019, 1.02), WHITE, 0.43)
	# Neighboring shape marks the interaction site in both perspectives. Leave the
	# actual pickup point and an open approach clear of physical fixtures.
	var p := at + Vector3(0.88, 0, 0.88)
	var prop := Relay.instantiate() as Node3D
	add_child(prop)
	prop.position = p
	Roster.apply_vertex_paint(prop)
	var lamp := _box(self, p + Vector3.UP * 1.5, Vector3(0.18, 0.34, 0.18), SEA, 1.1)
	_station_signs[at] = {"rail": rail, "bar": bar, "upright": upright, "lamp": lamp}

const SCARLET := Color("d7452a")
const INK := Color("23212f")
const GOLD := Color("ffcb57")

func _bus(p: Vector3, paint: Color, ambulance := false) -> void:
	var length := 4.6 if ambulance else 7.8
	_base(p,Vector3(2.65,2.68,length),paint)
	_part(p+Vector3.UP*1.81,Vector3(2.68,1.13,length+0.03),INK)
	_part(p+Vector3.UP*2.73,Vector3(2.73,0.15,length+0.12),paint)
	_part(p+Vector3.UP*1.07,Vector3(2.7,0.16,length+0.08),CREAM)
	_part(p+Vector3.UP*2.89,Vector3(1.32,0.24,1.6),INK)
	for edge: int in [-1,1]:
		for wheel in [-1,1]:
			var axle := p+Vector3(edge*1.32,0.52,wheel*length*0.32)
			_part(axle,Vector3(1,0.15,1),INK,"tube",Vector3(0,0,PI/2))
			_part(axle+Vector3.RIGHT*edge*0.09,Vector3(0.54,0.16,0.54),CONCRETE,"tube",Vector3(0,0,PI/2))
		var face := p+Vector3.BACK*edge*(length*0.5+0.05)
		_part(face+Vector3.UP*0.37,Vector3(2.72,0.24,0.17),COAL)
		_part(face+Vector3.UP*2.25,Vector3(1.5,0.11,0.06),GOLD,"box",Vector3.ZERO,true)
		for k in [-1,1]:
			_part(face+Vector3(k*0.93,0.77,0),Vector3(0.46,0.17,0.08),CREAM,"box",Vector3.ZERO,true)
		for i in range(-3,4):
			_part(p+Vector3(edge*1.36,1.84,i*length/7.0),Vector3(0.065,1.16,0.11),paint)
		# Flush service panels distinguish the ambulance from the longer city bus.
		# Carry the paint around the side nearest the player, below the window line.
		var flank := p + Vector3(edge * 1.355, 0, 0)
		if ambulance:
			_part(flank + Vector3.UP * 0.97, Vector3(0.08, 0.16, length - 0.14), Color("287466"))
			_part(flank + Vector3.UP * 1.79, Vector3(0.095, 1.1, 1.22), CREAM)
			var badge := flank + Vector3(edge * 0.06, 1.79, 0)
			_part(badge, Vector3(0.05, 0.82, 0.26), Color("287466"))
			_part(badge, Vector3(0.06, 0.26, 0.82), Color("287466"))
		else:
			_part(flank + Vector3.UP * 0.68, Vector3(0.06, 0.77, 1.99), INK)
			_part(flank + Vector3.UP * 1.27, Vector3(0.09, 2.01, 0.08), CONCRETE)
			_part(flank + Vector3.UP * 0.34, Vector3(0.10, 0.10, 1.85), CREAM)
			for door in [-1, 1]:
				_part(flank + Vector3(edge * 0.06, 1.22, door * 0.24), Vector3(0.05, 0.54, 0.09), GOLD)
	# The player reads cover from above: a grille, recessed roof hatches and
	# rails give each parked vehicle depth without adding any physics bodies.
	for flank: int in [-1, 1]:
		_part(p + Vector3(1.12 * flank, 2.83, 0), Vector3(0.08, 0.07, length - 0.5), COAL)
		if not ambulance:
			var hatch := p + Vector3(0, 2.82, 2.38 * flank)
			_part(hatch, Vector3(1.86, 0.06, 1.55), BRICK)
			_part(hatch + Vector3.UP * 0.04, Vector3(1.63, 0.06, 1.31), STEEL_BLUE)
			_part(hatch + Vector3.UP * 0.08, Vector3(1.71, 0.04, 0.09), COAL)
	if not ambulance:
		for louver in range(-2, 3):
			_part(p + Vector3(0, 3.025, louver * 0.26), Vector3(1.10, 0.05, 0.10), CONCRETE)
	if ambulance:
		# In overhead, reserve the plus for working med stations, not solid vehicles.
		for side in [-1, 1]:
			_part(p + Vector3(side * 0.31, 3.04, 0), Vector3(0.49, 0.06, 1.11), SCARLET if side < 0 else SEA)

func _floodline() -> void:
	spawn_points = [Vector3(-22,0,-20),Vector3(22,0,-20),Vector3(-22,0,21),Vector3(22,0,21)]
	pickup_points = [Vector3(-14,0,-15),Vector3(14,0,-11),Vector3(0,0,20)]
	_tile(0,0,10,51,Color("393644"))
	for s: float in [-1.0,1.0]:
		_tile(s*4.6,0,0.13,51,GOLD,0.035)
		_tile(s*14.5,0,6.4,51,Color("3e676c"))
		# Tidal canal coping and storm drains at the edge of the bridge.
		for edge: int in [-1, 1]:
			_tile(s * (14.5 + edge * 3.18), 0, 0.18, 51, COAL, 0.031)
			_tile(s * (14.5 + edge * 2.96), 0, 0.10, 51, CONCRETE, 0.032)
		for drain: int in [-22, -18, -12, -5, 2, 9, 17, 23]:
			_tile(s * 4.0, drain, 0.58, 1.45, INK, 0.04)
			for rib in range(-2, 3):
				_tile(s * 4.0, drain + rib * 0.236, 0.52, 0.08, CONCRETE, 0.054)
		for k in range(-24,25,2):
			_tile(s*(12+posmod(k*7,9)*0.57),k,1.3,0.08,SEA,0.034)
			_tile(s*0.16,k,0.08,1.2,CREAM,0.034)
		for z in [-16,-8,14.65]:
			_tile(s*14.5,z,7,3.5,CONCRETE,0.039)
			for j in range(6):
				_tile(s*(0.9+j*1.47),z,0.61,1.75,Color("af9b89"),0.047)
		_bus(Vector3(s*6.72,0,1.5+s*2.1),SCARLET if s<0 else GOLD)
		_bus(Vector3(s*19,0,-8*s),Color("af5737"))
		for z in [-12,17]:
			_base(Vector3(s*8,0,z),Vector3(5.0,1.29,1.72),SCARLET)
			for j in range(-2,3):
				_part(Vector3(s*8+j,0.72,z),Vector3(0.44,0.68,1.75),CREAM,"box",Vector3(0,0,-0.38))
				# Continue the barricade stripe across the top, inside its collision footprint.
				_part(Vector3(s*8+j, 1.305, z), Vector3(0.40, 0.025, 1.51), CREAM, "box", Vector3(0, -0.31, 0))
		var tower := Vector3(8*s,0,-28)
		_part(tower+Vector3.UP*8,Vector3(1.63,16,1.4),SCARLET)
		for i in 10:
			var x := s*(10+i*2)
			_line(tower+Vector3.UP*(15-i*0.38),Vector3(x,4.9,-28),0.095,CREAM)
		for i in 6:
			var pole := Vector3(s*29,0,-23+i*9)
			_part(pole+Vector3.UP*4,Vector3(6,8,7),Color("564047"))
			_part(pole+Vector3.UP*8,Vector3(6.4,0.6,7.6),BRICK)
			# The central ferry halls distinguish the two banks without a HUD:
			# cool glass to the east, sunset panes to the west. Keep the stepped
			# roof and all glazing beyond the wall's inside edge (25.79 m).
			if i in [2, 3]:
				var glass := SEA if s > 0 else Color("ed9562")
				_part(pole + Vector3(-s * 3.04, 5.45, 0), Vector3(0.06, 1.42, 5.8), INK)
				for pane in [-1, 0, 1]:
					_part(pole + Vector3(-s * 3.09, 5.45, 1.87 * pane), Vector3(0.05, 1.07, 1.65), glass)
				_part(pole + Vector3(0, 8.74, 0), Vector3(4.85, 1.08, 5.25), COAL)
				_part(pole + Vector3(0, 9.35, 0), Vector3(5.13, 0.24, 5.58), CREAM)
	# A shallow suspension arch leaves the sunset open between the two pylons.
	for side in [-1, 1]:
		var crown := Vector3(side * 8, 16.15, -28)
		_part(crown, Vector3(2.18, 0.43, 1.76), INK)
		_part(crown + Vector3.UP * 0.48, Vector3(1.18, 0.62, 1.0), CREAM)
		_line(Vector3(side * 8, 9.3, -28), Vector3(side * 4.2, 12.7, -28), 0.89, SCARLET)
		_line(Vector3(side * 4.2, 12.7, -28), Vector3(0, 13.5, -28), 0.89, SCARLET)
		_line(Vector3(side * 8, 15.4, -27.9), Vector3(side * 4.2, 12.7, -27.9), 0.24, CREAM)
	_part(Vector3(0, 5, -28), Vector3(17, 0.92, 1.3), SCARLET)
	_part(Vector3(0,4.4,-28),Vector3(66,0.63,3.4),INK)
	_part(Vector3(1,9,-49),Vector3(14,14,1),Color("fff395"),"ball",Vector3.ZERO,true)
	for i in 14:
		var x := -43+6.6*i
		var height := 5+posmod(i*7,15)
		var at := Vector3(x,0,-39)
		if absf(x)<7: continue
		_part(at+Vector3.UP*height/2,Vector3(5.8,height,6),Color("543748"))
		for j in range(2,height,2):
			_part(at+Vector3(0,j,-0.0+3.04),Vector3(4.9,0.31,0.1),Color("ed9562"))

func _dish(p: Vector3, scale_factor: float) -> void:
	var hub := p+Vector3.UP*scale_factor*0.92
	_part(p+Vector3.UP*scale_factor*0.46,Vector3(0.5,0.92,0.5)*scale_factor,INK,"rock")
	var axis := Vector3(-0.36,0.64,0.68).normalized()
	var rot := Quaternion(Vector3.UP,axis)
	_part(hub,Vector3(1.93,0.22,1.93)*scale_factor,CREAM,"ball",rot.get_euler())
	var tip := hub + axis*scale_factor*0.92
	for i in 4:
		var a := TAU*i/4
		_line(hub+rot*Vector3(cos(a),0,sin(a))*scale_factor*0.8,tip,scale_factor*0.035,INK)
	_part(tip,Vector3.ONE*scale_factor*0.18,SCARLET,"ball")

func _orbit() -> void:
	spawn_points = [Vector3(-22,0,-21),Vector3(22,0,-21),Vector3(-22,0,21),Vector3(22,0,21)]
	pickup_points = [Vector3(-17,0,3),Vector3(15,0,-15),Vector3(9,0,20)]
	var indigo := Color("362e60")
	_tile(0,0,12,51,indigo)
	for p: Vector3 in [Vector3(-3,0.04,2.5),Vector3(0,0.04,-14),Vector3(1.5,0.04,12)]:
		_part(p,Vector3(7.5,0.016,7.5),INK,"tube")
		_hoop(p+Vector3.UP*0.018,3.37,0.075,SEA)
		# Four signal peaks echo the receiver arrays. Keep the 24 existing
		# marks on the outer rim so the centre reads clearly in both views.
		for notch in 24:
			var theta := TAU * notch / 24.0
			var radial := Vector3(sin(theta), 0, cos(theta))
			var step := absi((notch + 3) % 6 - 3)
			var length := 0.93 if step == 0 else (0.59 if step == 1 else 0.27)
			var tint := CREAM if step == 0 else (Color("b6a1dd") if step == 1 else STEEL_BLUE)
			_part(p + Vector3.UP * 0.017 + radial * (3.23 - length * 0.5),
				Vector3(0.33 - step * 0.07, 0.012, length), tint, "box", Vector3(0, theta, 0))
	for s: int in [-1,1]:
		# Panel seams on the maintenance apron, with recessed conduit rails.
		for seam in range(-24, 25, 6):
			_tile(s * 15.75, seam, 19.5, 0.082, STEEL_BLUE, 0.014)
			_tile(s * 6.68, seam + 0.17, 1.15, 0.11, INK, 0.029)
		for x in [6.25, 12.0, 18.0, 24.0]:
			_tile(s * x, 0, 0.085, 51, STEEL_BLUE, 0.015)
		for i in range(-23,25,3):
			_tile(s*5.6,i,0.4,1.55,GOLD,0.037)
		for j in 3:
			var site := Vector3(s*(8+j*3),0,8*s-j*8)
			_base(site,Vector3(3.2,1.18,3.2),indigo)
			_dish(site,1.54)
			# Receiver chassis: an inset band and ceramic end caps, visible at street level.
			for face in [-1, 1]:
				# The dark receiver roof merges into the purple apron without the end caps.
				_part(site + Vector3(0, 1.21, face * 1.46), Vector3(2.85, 0.045, 0.16), SEA)
				_part(site + Vector3(0, 0.71, face * 1.61), Vector3(2.98, 0.4, 0.04), STEEL_BLUE)
				_part(site + Vector3(s * 1.07, 0.71, face * 1.635), Vector3(0.55, 0.23, 0.035), CREAM)
		for i in 2:
			var bank := Vector3(s*8,0,16-19*i)
			_base(bank,Vector3(6,1.48,1.62),Color("cc5032"))
			for face in [-1, 1]:
				var panel := bank + Vector3(0, 0.73, face * 0.82)
				_part(panel, Vector3(5.65, 0.98, 0.04), INK)
				for strip in [-1, 0, 1]:
					_part(panel + Vector3(0, strip * 0.25, face * 0.03), Vector3(4.38, 0.11, 0.04), STEEL_BLUE)
				_part(panel + Vector3(-s * 2.5, 0, face * 0.03), Vector3(0.21, 0.69, 0.04), SEA)
			for j in range(-2,3):
				_part(bank+Vector3(j*1.15,1.54,0),Vector3(1.06,0.14,1.54),indigo,"box",Vector3(-0.22,0,0))
				_part(bank + Vector3(j*1.15, 1.745, 0.56), Vector3(0.91, 0.027, 0.13), SEA, "box", Vector3(-0.22, 0, 0))
		_dish(Vector3(s*17,0,-32),8.5)
		for i in 6:
			_part(Vector3(s*39,3,-34+i*12),Vector3(24,16+sin(i)*8,19),indigo,"rock")
		var booster := Vector3(s*2.8,0,-29)
		_part(booster+Vector3.UP*5,Vector3(1.8,10,1.8),SCARLET,"tube")
		_part(booster+Vector3.UP*11,Vector3(1.8,2,1.8),CREAM,"point")
	_part(Vector3(0,7,-29),Vector3(4.4,14,4.4),CREAM,"tube")
	_part(Vector3(0,16,-29),Vector3(4.4,4,4.4),SCARLET,"point")
	for y in [2,3,9,13]:
		_part(Vector3(0,y,-29),Vector3(4.5,0.64,4.5),INK,"tube")
	# Split stabilisers and a dark observation blister break the central capsule silhouette.
	for side in [-1, 1]:
		_line(Vector3(side * 3.35, 6.2, -29), Vector3(side * 5.7, 1.6, -29), 0.89, SCARLET)
		_part(Vector3(side * 4.7, 1.78, -29), Vector3(2.34, 0.62, 0.86), INK)
		_part(Vector3(side * 2.8, 7.7, -29), Vector3(1.88, 0.51, 1.88), CREAM, "tube")
	_part(Vector3(0, 11.1, -26.92), Vector3(2.31, 2.31, 0.6), INK, "ball")
	_part(Vector3(0, 11.1, -26.61), Vector3(1.46, 1.46, 0.20), SEA, "ball")
	# Echo the outpost pennant in the western sky. A flattened disc shares
	# the planet's mesh batch; the globe hides its rear edge naturally.
	var planet := Vector3(-33, 34, -56)
	_part(planet, Vector3.ONE * 20, Color("fbc5ad"), "ball", Vector3.ZERO, true)
	var tilt := Quaternion(Vector3.UP, Vector3(-0.42, 0.88, 0.46).normalized())
	_part(planet, Vector3(34, 0.86, 34), Color("63395c"), "ball", tilt.get_euler(), true)
	for i in 66:
		_part(Vector3(-60+posmod(i*37,121),12+posmod(i*67,35),-70),Vector3.ONE*0.23,CREAM,"box",Vector3.ZERO,true)

func _tree(p: Vector3,h: float) -> void:
	_part(p+Vector3.UP*h*0.36,Vector3(0.74,h*0.72,0.74),BRICK,"rock")
	for i in 3:
		var center := p+Vector3((i-1)*1.24,h*0.7+(i%2)*1.65,sin(i))
		_part(center,Vector3(3.8,4.2,3.7),Color("477151") if i!=1 else Color("98ae55"),"ball")

func _clinic() -> void:
	spawn_points = [Vector3(-22,0,-20),Vector3(22,0,-20),Vector3(-22,0,21),Vector3(22,0,21)]
	pickup_points = [Vector3(-5,0,-18),Vector3(17,0,-8),Vector3(-17,0,17)]
	var turf := Color("65743d")
	var mint := Color("377063")
	for s: int in [-1,1]:
		_tile(s*15,0,21,51,turf)
		_tile(s*3.7,0,0.22,51,CREAM)
		for i in 8:
			_tree(Vector3(31*s,0,-28+i*8),7+posmod(i*5,7))
			_tree(Vector3(-27+i*8,0,s*35),8+posmod(i*3,5))
		for j in range(3):
			var p := Vector3(s*(9+j*1.25),0,12-j*13+s*2)
			_base(p,Vector3(6,2.3,5),mint)
			for side: int in [-1,1]:
				_part(p+Vector3(1.53*side,2.83,0),Vector3(3.32,0.14,5.3),CREAM,"box",Vector3(0,0,-0.34*side))
				# Bands wrap the sloped canvas, so the tents read from both views.
				var tilt := Vector3(0, 0, -0.34 * side)
				for strap in [-1.94, 1.94]:
					_part(p + Vector3(1.53*side, 2.92, strap), Vector3(3.35, 0.06, 0.19), mint, "box", tilt)
				# Fixed canvas louvers, not pickup-like roof crosses. The lane-facing slope
				# has one, two or three stripes, matching the south-to-north road markings.
				if side == -s:
					for band in j + 1:
						_part(p + Vector3(1.53*side, 2.94, (band - j * 0.5) * 0.55), Vector3(1.92, 0.055, 0.29), mint, "box", tilt)
				else:
					# Lift the flat vent onto the canvas ridge. The capped exhaust
					# breaks the skyline while leaving the lane-side tent ID visible.
					_part(p + Vector3(0, 3.46, 0), Vector3(1.04, 0.84, 3.40), COAL)
					for slat in [-1, 0, 1]:
						_part(p + Vector3(0, 3.94, slat * 1.14), Vector3(1.46, 0.18, 0.9), mint)
				var front := p + Vector3.BACK*side*2.53
				# This face is solid: a fastened canvas flap, not a walk-through doorway.
				_part(front+Vector3.UP*1.1,Vector3(1.9,2.2,0.052),Color("294843"))
				for angle in [-0.76, 0.76]:
					_part(front + Vector3(0, 1.16, 0.043 * side), Vector3(0.12, 2.43, 0.026), Color("bab595"), "box", Vector3(0, 0, angle))
				_part(front+Vector3.UP*2.26,Vector3(3.5,0.36,0.06),GOLD)
				_part(front+Vector3(2*side,1.36,0),Vector3(1.25,0.77,0.05),CREAM)
				for angle in [0,PI/2]:
					_part(front+Vector3(2*side,1.36,0.04*side),Vector3(0.63,0.2,0.07),SCARLET,"box",Vector3(0,0,angle))
		_bus(Vector3(5.15*s,0,-5*s),CREAM,true)
		for j in 3:
			var garden := Vector3(s*19,0,-13+j*13)
			_base(garden,Vector3(3.9,1.3,3.9),BRICK)
			_tree(garden,4.7)
	for z in [-8,7,20]:
		_tile(0,z,50,3.6,Color("b79770"),0.043)
	for i in range(-24,25,3):
		_tile(-2.6,i,1.58,2.86,Color("cbb994"),0.059)
		_tile(2.6,i,1.58,2.86,Color("cbb994"),0.059)
	_part(Vector3(0,4.5,-30),Vector3(21,9,7),Color("aa563c"))
	_part(Vector3(0,2.6,-26.32),Vector3(6,5.2,0.22),mint)
	_part(Vector3(6, 11, -28.28), Vector3(0.25, 3.15, 0.25), COAL)
	_part(Vector3(0,9.2,-30),Vector3(22,0.5,7.5),CREAM)
	for i in [-8,-5,5,8]:
		for j in [2,4,6,8]:
			_part(Vector3(i,j,-26.4),Vector3(2.1,1.12,0.16),GOLD,"box",Vector3.ZERO,true)
	# Lift the badge into the silhouette of a stepped triage tower.
	_part(Vector3(0, 8.85, -28.56), Vector3(6.25, 7.3, 4.92), mint)
	_part(Vector3(0, 12.52, -28.56), Vector3(6.83, 0.37, 5.04), CREAM)
	_part(Vector3(0, 13.00, -28.56), Vector3(4.6, 0.65, 3.74), mint)
	_part(Vector3(0, 6.14, -26.03), Vector3(5.17, 0.71, 0.14), INK)
	for a in [0, PI/2]:
		_part(Vector3(0, 9.63, -26.0), Vector3(3.75, 1.17, 0.16), CREAM, "box", Vector3(0, 0, a), true)

func _fault() -> void:
	spawn_points = [Vector3(-22,0,-21),Vector3(22,0,-21),Vector3(-22,0,21),Vector3(22,0,21)]
	pickup_points = [Vector3(-16,0,-10),Vector3(17,0,-13),Vector3(10,0,20)]
	var vein := Color("ff6979")
	for r in [5,11,17,23]:
		_hoop(Vector3(0,0.036,0),r,0.055,vein,false,true)
	for s: int in [-1,1]:
		for i in 6:
			var a := -1.04+i*0.414
			var p := Vector3(s*10*cos(a),0,15*sin(a))
			_base(p,Vector3(2.4,1.26,2.4),INK)
			# A recessed amethyst seam and keystone carry the roof motif down to eye level.
			_part(p + Vector3.UP * 0.64, Vector3(2.43, 0.13, 2.43), Color("724578"))
			for face in [-1, 1]:
				# Inset amethyst rails separate the plinth edges from dark floor rings.
				_part(p + Vector3(0, 1.28, face * 1.11), Vector3(2.27, 0.036, 0.15), CRYSTAL)
				_part(p + Vector3(0, 0.64, face * 1.23), Vector3(0.46, 0.46, 0.06), CRYSTAL, "box", Vector3(0, 0, PI/4))
			_part(p+Vector3.UP*1.38,Vector3(2.22,0.21,2.22),vein,"rock",Vector3.ZERO,true)
			var h := 1.48+posmod(i*7,5)*0.61
			_part(p+Vector3.UP*(1.49+h/2),Vector3(2,h,2),Color("92539c"),"rock",Vector3(0,0,s*0.18))
			_part(p+Vector3(s*-h*0.12,1.38+h,0),Vector3(1.46,1.49,1.46),CRYSTAL,"point",Vector3(0,0,s*0.32))
		for i in 3:
			var slab := Vector3(s*17, 0, -5+i*9)
			_base(slab, Vector3(6.3,1.48,2.06), Color("724578"))
			for face in [-1, 1]:
				var seam := slab + Vector3(0, 0.75, face * 1.045)
				_part(seam, Vector3(6.21, 0.31, 0.06), INK)
				for marker in [-1, 1]:
					_part(seam + Vector3(marker * 2.46, 0, face * 0.04), Vector3(0.46, 0.46, 0.05), CRYSTAL, "box", Vector3(0, 0, PI/4))
			# Broken inlays echo the shape of the distant aperture.
			for cut in range(-2, 3):
				var notch := slab + Vector3(cut * 1.12, 1.50, 0)
				_part(notch, Vector3(0.63, 0.055, 0.63), INK, "box", Vector3(0, PI/4, 0))
				_part(notch + Vector3.UP * 0.033, Vector3(0.34, 0.035, 0.34), CRYSTAL, "box", Vector3(0, PI/4, 0))
		for branch in 7:
			var root := Vector3(s * 22.5, 0.018, -21 + branch * 7)
			var elbow := root + Vector3(-s * 4.4, 0, 1.7)
			var end := elbow + Vector3(-s * 3.2, 0, -0.7)
			_line(root, elbow, 0.03, INK)
			_line(elbow, end, 0.03, INK)
			_line(end, end + Vector3(-s * 1.4, 0, 0.9), 0.03, INK)
		for i in 12:
			var h := 5+posmod(i*17,13)
			_part(Vector3(s*33,h*0.46,-31+i*6),Vector3(8,h,8),INK,"rock",Vector3(0,0,s*0.13))
			_part(Vector3(s*(9+i*2),h*0.46,-36),Vector3(5,h,6),Color("4d2c62"),"rock")
			_part(Vector3(s*(6+i*2),4+posmod(i*5,11),-28),Vector3.ONE*(0.65+i*0.14),CRYSTAL,"rock",Vector3(i,i,0.6))
	var center := Vector3(0,6,-30)
	_part(center,Vector3(14,14,1),INK,"ball",Vector3.ZERO,true)
	_hoop(center,7,0.42,GOLD,true,true)
	_hoop(center,8.6,0.23,vein,true,true)
	_hoop(center,9.1,0.16,INK,true)
	for j in 16:
		var a := TAU*j/16
		_part(center+Vector3(sin(a),cos(a),0)*9.1,Vector3(1.18,2.7,1.4),INK,"box",Vector3(0,0,-a))
	# The split keystone floats inside the dark rim, behind the moving violet shards.
	for side in [-1, 1]:
		var tip := center + Vector3(0, side * 3.83, 1.0)
		for wing in [-1, 1]:
			_line(tip, center + Vector3(wing * 2.29, side * 0.41, 1.0), 0.38, GOLD, true)
	_part(center + Vector3.BACK, Vector3(1.23, 1.23, 0.74), CRYSTAL, "box", Vector3(0, 0, PI/4), true)
