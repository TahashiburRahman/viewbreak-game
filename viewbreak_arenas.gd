extends "res://district.gd"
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

func _init(id: String) -> void:
	arena_id = id

func _ready() -> void:
	_build_lighting()
	match arena_id:
		"orbit":
			_shell(Color("#464a5e"), Color("#5b668e"), Color("#d8e2ff"), "FALLING SIGNAL")
			_orbit()
		"quarantine":
			_shell(Color("#454a3f"), Color("#665b4b"), Color("#fff0c7"), "CINDER CLINIC")
			_clinic()
		"rift":
			_shell(Color("#3d334a"), Color("#51405f"), Color("#f6dcff"), "SIGNAL FAULT")
			_fault()
		_:
			_shell(WET, Color("#375864"), Color("#cbf4fc"), "FLOODLINE")
			_floodline()
	_atmosphere_detail()
	for point in pickup_points:
		_pickup_landmark(point)
	_build_navigation()

func _shell(floor_color: Color, fog_color: Color, daylight: Color, title: String) -> void:
	var atmosphere := get_child(0) as WorldEnvironment
	atmosphere.environment.background_color = fog_color.darkened(0.45)
	atmosphere.environment.fog_light_color = fog_color
	atmosphere.environment.ambient_light_color = daylight
	atmosphere.environment.ambient_light_energy = 0.66
	atmosphere.environment.fog_density = 0.011
	var sun := get_child(1) as DirectionalLight3D
	sun.light_color = daylight
	_solid(self, Vector3(0, -0.31, 0), Vector3(53, 0.62, 53), floor_color, false)
	for edge in [-1.0, 1.0]:
		_solid(self, Vector3(edge * 26, 0.76, 0), Vector3(0.42, 1.52, 52.3), COAL, false)
		_solid(self, Vector3(0, 0.76, edge * 26), Vector3(52.3, 1.52, 0.42), COAL, false)
		_box(self, Vector3(edge * 25.88, 1.49, 0), Vector3(0.18, 0.13, 51.5), CONCRETE)
		_box(self, Vector3(0, 1.49, edge * 25.88), Vector3(51.5, 0.13, 0.18), CONCRETE)
		for i in [-22, -11, 0, 11, 22]:
			_box(self, Vector3(float(i), 1.64, edge * 25.9), Vector3(0.72, 0.48, 0.67), COAL)
			_box(self, Vector3(edge * 25.9, 1.64, float(i)), Vector3(0.67, 0.48, 0.72), COAL)
	_label(self, title, Vector3(0, 0.051, 13.3), CREAM, 84, 0.011, true)

func _mat_floor(at: Vector3, footprint: Vector2, tint: Color, layer := 0.024) -> void:
	_box(self, at + Vector3.UP * layer, Vector3(footprint.x, 0.018, footprint.y), tint)

func _route_x(z: float, left: int, right: int, tint: Color = SIGNAL) -> void:
	for x in range(left, right, 2):
		_box(self, Vector3(float(x), 0.073, z), Vector3(0.93, 0.014, 0.11), tint, 0.35)

func _route_z(x: float, top: int, bottom: int, tint: Color = SIGNAL) -> void:
	for z in range(top, bottom, 2):
		_box(self, Vector3(x, 0.073, float(z)), Vector3(0.11, 0.014, 0.93), tint, 0.35)

func _cover(at: Vector3, size: Vector3, tint: Color, accent: Color = SIGNAL) -> void:
	_solid(self, at + Vector3.UP * (size.y * 0.5), size, tint)
	_box(self, at + Vector3.UP * (size.y + 0.04), Vector3(size.x + 0.13, 0.095, size.z + 0.13), CONCRETE)
	var long_x := size.x > size.z
	var n := mini(5, maxi(1, int(maxf(size.x, size.z) / 1.25)))
	for i in n:
		var offset := (i - (n - 1) * 0.5) * 0.92
		for side in [-1.0, 1.0]:
			var p := Vector3(offset, size.y * 0.69, side * (size.z * 0.5 + 0.012)) if long_x else Vector3(side * (size.x * 0.5 + 0.012), size.y * 0.69, offset)
			var s := Vector3(0.44, 0.14, 0.025) if long_x else Vector3(0.025, 0.14, 0.44)
			_box(self, at + p, s, accent, 0.38)

func _pickup_landmark(at: Vector3) -> void:
	_station(self, at, SEA)
	# Neighboring shape marks the interaction site in both perspectives. Leave the
	# actual pickup point and an open approach clear of physical fixtures.
	var p := at + Vector3(0.88, 0, 0.88)
	var prop := Relay.instantiate() as Node3D
	add_child(prop)
	prop.position = p
	Roster.apply_vertex_paint(prop)
	_box(self, p + Vector3.UP * 1.5, Vector3(0.11, 0.28, 0.11), SEA, 1.1)

func _cargo(at: Vector3, color: Color) -> void:
	_cover(at, Vector3(2.2, 1.35, 1.65), color)
	var prop := Crate.instantiate() as Node3D
	add_child(prop)
	prop.position = at + Vector3.UP * 1.42
	Roster.apply_vertex_paint(prop)
	prop.rotation.y = PI / 2.0

func _beam(at: Vector3, size: Vector3, color: Color) -> void:
	_box(self, at, size, color)

func _floodline() -> void:
	spawn_points = [Vector3(-22, 0, -20), Vector3(22, 0, -20), Vector3(-22, 0, 21), Vector3(22, 0, 21)]
	pickup_points = [Vector3(-14, 0, -15), Vector3(14, 0, -11), Vector3(0, 0, 20)]
	# Four parallel embankments frame a flat low-contrast flood channel. Nothing
	# fake-depth blocks the player: water bands are paint; vertical walls are cover.
	_mat_floor(Vector3(0, 0, -6), Vector2(7.3, 38), COAL)
	_mat_floor(Vector3(0, 0, -6), Vector2(4.4, 37.9), Color("#33474e"), 0.044)
	for z in [-19.0, -5.0, 12.0]:
		_mat_floor(Vector3(0, 0, z), Vector2(11, 3.1), CONCRETE, 0.061)
		_route_x(z, -22, 23)
	for x in [-5.6, 5.6]:
		_cover(Vector3(x, 0, -12.0), Vector3(1.0, 1.33, 7.8), COAL)
		_cover(Vector3(x, 0, 2.5), Vector3(1.0, 1.33, 8.8), COAL)
		_route_z(x * 1.8, -18, 23, SEA)
	for z in [-18, -4, 11, 21]:
		_cargo(Vector3(-18, 0, float(z)), COAL)
		_cargo(Vector3(19, 0, float(z) + 2.0), BRICK)
	for x in [-18.0, -11.0, 11.0, 18.0]:
		_beam(Vector3(x, 4.7, -28.1), Vector3(1.5, 9.4, 1.45), COAL)
		_beam(Vector3(x, 7.65, -27.3), Vector3(1.45, 0.17, 0.21), SEA)
	_beam(Vector3(0, 8.1, -28.4), Vector3(51, 1.05, 2.55), CONCRETE)
	_beam(Vector3(0, 7.55, -28.8), Vector3(51, 0.15, 1.7), COAL)
	_label(self, "NORTH VIADUCT", Vector3(0, 6.8, -27.0), CREAM, 76, 0.015)

func _orbit() -> void:
	spawn_points = [Vector3(-22, 0, -21), Vector3(22, 0, -21), Vector3(-22, 0, 21), Vector3(22, 0, 21)]
	pickup_points = [Vector3(-17, 0, 3), Vector3(15, 0, -15), Vector3(9, 0, 20)]
	_mat_floor(Vector3(0, 0, -7), Vector2(43, 8), Color("#303849"))
	_mat_floor(Vector3(0, 0, 4), Vector2(9, 42), Color("#303849"), 0.042)
	_route_x(-7.0, -22, 24, CREAM)
	_route_z(0, -23, 23)
	for z in [-19.0, -14.1, -9.2]:
		_cover(Vector3(-11.0, 0, z), Vector3(6.5, 1.75, 1.45), STEEL_BLUE, SEA)
	for z in [-1.0, 4.5, 13.5]:
		_cover(Vector3(11.2, 0, z), Vector3(6.5, 1.75, 1.45), STEEL_BLUE, SEA)
	for x in [-11, -7, 7, 11]:
		_cover(Vector3(float(x), 0, 17.4), Vector3(1.75, 1.18, 1.4), CONCRETE, SEA)
	# One asymmetric antenna mainframe gives this arena a clear north sightline target.
	for x in [-6.0, 1.0, 7.0]:
		_beam(Vector3(x, 5.3, -29), Vector3(1.05, 10.6, 1.05), COAL)
		_beam(Vector3(x, 10.8, -29), Vector3(1.15, 0.34, 1.15), SIGNAL)
	_beam(Vector3(0, 7.1, -29), Vector3(16.7, 0.68, 1.5), STEEL_BLUE)
	_beam(Vector3(0, 8.7, -29), Vector3(19, 0.55, 1.12), CONCRETE)
	_label(self, "ARRAY 07", Vector3(0, 5.7, -28), CREAM, 78, 0.016)

func _clinic() -> void:
	spawn_points = [Vector3(-22, 0, -20), Vector3(22, 0, -20), Vector3(-22, 0, 21), Vector3(22, 0, 21)]
	pickup_points = [Vector3(-16, 0, -16), Vector3(17, 0, -8), Vector3(-17, 0, 17)]
	_mat_floor(Vector3(-12, 0, -13), Vector2(19, 17), Color("#65705c"))
	_mat_floor(Vector3(13, 0, 5), Vector2(20, 20), Color("#514738"))
	_route_z(-2.8, -22, 24, CREAM)
	_route_x(-3.0, -22, 24)
	_route_x(18, -22, 24)
	for x in [-16.0, -7.8, 7.8, 16.0]:
		var z := -9.1 if x < 0.0 else 5.2
		_cover(Vector3(x, 0, z), Vector3(1.4, 1.56, 7.2), BRICK, CREAM)
		_cover(Vector3(x + 1.0, 0, z + 10.0), Vector3(3.9, 1.15, 1.4), MOSS, CREAM)
	for at: Vector3 in [Vector3(-18,0,-26.8), Vector3(18,0,-26.8)]:
		_beam(at + Vector3.UP * 3.0, Vector3(1.15, 6, 1.15), BRICK)
		_beam(at + Vector3.UP * 5.85, Vector3(7.6, 0.24, 2.7), CREAM)
	_beam(Vector3(0, 6.6, -28), Vector3(34, 1.14, 2.1), BRICK)
	_beam(Vector3(0, 6.6, -26.9), Vector3(0.38, 0.86, 0.07), CREAM)
	_beam(Vector3(0, 6.6, -26.85), Vector3(0.92, 0.38, 0.07), CREAM)
	_label(self, "WARD ENTRY", Vector3(0, 5.09, -26.67), CREAM, 74, 0.015)

func _fault() -> void:
	spawn_points = [Vector3(-22, 0, -21), Vector3(22, 0, -21), Vector3(-22, 0, 21), Vector3(22, 0, 21)]
	pickup_points = [Vector3(-16, 0, -10), Vector3(17, 0, -13), Vector3(10, 0, 20)]
	_mat_floor(Vector3(0, 0, -9), Vector2(19, 20), Color("#5b4866"))
	_route_z(0.0, 11, 24)
	for x in [-13.5, 13.5]:
		_route_z(x, -17, 23, CREAM)
	for x in [-9.8, 9.8]:
		_cover(Vector3(x, 0, -7), Vector3(2.7, 1.55, 11.5), Color("#59445e"), CRYSTAL)
		_cover(Vector3(x + signf(x) * 3.6, 0, 6.0), Vector3(5.1, 1.11, 1.7), Color("#59445e"), CRYSTAL)
	for at: Vector3 in [Vector3(-5,0,-18),Vector3(5,0,-18),Vector3(-20,0,14),Vector3(20,0,13)]:
		_cover(at, Vector3(2.1, 1.32, 2.1), Color("#624d70"), CRYSTAL)
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.12
		mesh.bottom_radius = 0.84
		mesh.height = 1.67
		mesh.radial_segments = 5
		var crystal := MeshInstance3D.new()
		crystal.mesh = mesh
		crystal.material_override = _material(CRYSTAL, 0.43)
		add_child(crystal)
		crystal.position = at + Vector3.UP * 2.21
		crystal.rotation.z = 0.10 if at.x > 0.0 else -0.10
	for x in [-10.0, 10.0]:
		_beam(Vector3(x, 5, -29), Vector3(2.5, 10, 3.25), Color("#59445e"))
		_beam(Vector3(x, 7.0, -27.5), Vector3(0.22, 5, 0.15), CRYSTAL)
	_beam(Vector3(0, 8.3, -29), Vector3(24, 2.4, 3.25), Color("#59445e"))
	_label(self, "FAULT GATE", Vector3(0, 6.8, -27.1), CREAM, 79, 0.015)

func _atmosphere_detail() -> void:
	# Stage silhouettes and light belong outside the navigable boundary so both
	# viewpoints read the same lanes. Local shading never indicates collision.
	match arena_id:
		"orbit":
			for site: Vector3 in [Vector3(-26,4.5,-32),Vector3(-16,3.4,-35),Vector3(21,4.0,-32)]:
				_beam(site, Vector3(7.3,site.y*2,5), Color("#34384d"))
				_radome(site + Vector3.UP * site.y, 2.45, STEEL_BLUE)
			for x in [-22.0, 22.0]:
				_lamp(Vector3(x,0,-6.8),SEA)
				_lamp(Vector3(x,0,8.6),SEA)
			for x in range(-4,5,2):
				_mat_floor(Vector3(x,0,10.8),Vector2(1.52,0.31),STEEL_BLUE,0.037)
		"quarantine":
			for i in range(6):
				var x := -30.0 + i * 12.0
				var h := 8.5 + float((i * 5) % 4) * 1.6
				_beam(Vector3(x,h*0.5,-36.0), Vector3(9.9,h,7), Color("#4a4135"))
				_beam(Vector3(x,h+0.21,-35.8), Vector3(10.2,0.42,7.3), BRICK)
				for floor_no in 3:
					for wing in [-1.0, 1.0]:
						var ft := 2.0 + floor_no*1.7
						_beam(Vector3(x + wing * 2.3,ft,-32.48),Vector3(1.6,0.7,0.04),Color("#706449"))
			for x in [-20.0, 19.4]:
				_lamp(Vector3(x,0,-3.2),SIGNAL)
				_lamp(Vector3(x,0,18.4),CREAM)
			for x in range(-18,20,3):
				_mat_floor(Vector3(x,0,0.9),Vector2(1.1,0.33),Color("#625747"),0.027)
		"rift":
			for i in range(12):
				var x := -33.0 + i * 6.1
				var h := 8.0 + float((i * 7) % 5) * 1.7
				_spire(Vector3(x,0,-36.7),h,2.8,Color("#45374f"),false)
				if i in [1,4,8,10]:
					_spire(Vector3(x+1.4,0,-34.75),h*0.75,1.5,Color("#8f71ab"),true)
			for x in [-19.7, 21.0]:
				_lamp(Vector3(x,0,-8.0),CRYSTAL)
			for i in range(6):
				_mat_floor(Vector3(-7.3+i*3.0,0,-2.0),Vector2(1.03,0.18),CRYSTAL,0.036)
		_:
			for i in range(11):
				var x := -44.0 + i*8.8
				var h := 8.1 + float((i*9)%7)*1.55
				var facade := Color("#2e424c").lightened(float(i%4)*0.04)
				_beam(Vector3(x,h*0.5,-42-(i%3)*4.4),Vector3(6.7,h,6.2),facade)
				if i % 3 == 0:
					_beam(Vector3(x,h+1.6,-42-(i%3)*4.4),Vector3(0.28,3.2,0.25),CONCRETE)
				for floor_no in range(2,int(h),3):
					_beam(Vector3(x,floor_no,-38.86-(i%3)*4.4), Vector3(2.9,0.16,0.045), Color("#5c858b"))
			for x in [-12.0, 12.0]:
				for z in [-15.0, 3.7, 18.2]:
					_lamp(Vector3(x,0,z),SEA)
			for i in range(15):
				var x := -2.1 + float((i * 5) % 9) * 0.48
				var z := -21.0 + float(i) * 2.64
				_mat_floor(Vector3(x,0,z),Vector2(0.14,0.78),Color("#485a5e"),0.053)

func _lamp(at: Vector3, tint: Color) -> void:
	# Mesh supported inside play has a clearly readable floor collar.
	_solid(self, at + Vector3.UP * 0.91, Vector3(0.4,1.82,0.40), COAL)
	_box(self, at + Vector3.UP*0.013, Vector3(0.75,0.022,0.75), CONCRETE)
	_box(self, at + Vector3.UP*1.86, Vector3(0.44,0.11,0.58), tint,0.67)
	_light(self,at + Vector3.UP*1.87,tint,0.23,3.65)

func _radome(at: Vector3, radius: float, tint: Color) -> void:
	var shell := SphereMesh.new()
	shell.radius = radius
	shell.height = radius*1.34
	shell.radial_segments = 12
	shell.rings = 6
	var visual := MeshInstance3D.new()
	visual.mesh = shell
	visual.material_override = _material(tint,0)
	add_child(visual)
	visual.position = at
	_beam(at+Vector3.UP*1.75, Vector3(0.15,1.2,0.16), CREAM)

func _spire(at: Vector3, h: float, radius: float, tint: Color, luminous: bool) -> void:
	var shell := CylinderMesh.new()
	shell.radial_segments = 5
	shell.top_radius = radius * 0.15
	shell.bottom_radius = radius
	shell.height = h
	var visual := MeshInstance3D.new()
	visual.mesh = shell
	visual.material_override = _material(tint,0.13 if luminous else 0.0)
	add_child(visual)
	visual.position = at + Vector3.UP*h*0.5
	visual.rotation.z = deg_to_rad(-9.0 if at.x > 0 else 7.0)
