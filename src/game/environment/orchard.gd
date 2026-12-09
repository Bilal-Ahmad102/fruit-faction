extends Node3D
## Sunny-orchard scenery for the arena, built in code from primitive meshes and flat colours (no assets).
## Implements Brief MVP feature 24 / story-015: grass and dirt lane, castles with whole / cracked /
## rubble looks, gold mine, lane edges (fences, rocks, tufts), hills, trees and drifting clouds.
## Nothing here is read by battle logic; the Lane markers, castle and mine positions stay in the arena scene.

## Castle root nodes, player first (the arena shakes these; the orchard only fills them with meshes).
@export var castle_roots: Array[NodePath] = []
@export var player_castle_color := Color(0.33, 0.68, 0.70)  ## muted teal, matches the player health bar
@export var enemy_castle_color := Color(0.82, 0.40, 0.28)   ## muted red-orange
@export var player_roof_color := Color(0.35, 0.42, 0.72)    ## blueberry roof
@export var enemy_roof_color := Color(0.80, 0.25, 0.28)     ## apple roof
@export var stone_color := Color(0.74, 0.69, 0.60)
@export var crack_color := Color(0.16, 0.13, 0.11)
@export_range(0.0, 1.0) var cracked_below := 0.66  ## castle hp fraction under which the cracked look shows
@export_range(0.0, 1.0) var rubble_below := 0.33   ## and under which the rubble look shows

@export var grass_color := Color(0.40, 0.60, 0.28)
@export var dirt_color := Color(0.58, 0.44, 0.28)
@export var lane_center_z := 9.4
@export var lane_half_width := 2.2
@export var lane_half_length := 22.0
@export var wood_color := Color(0.58, 0.42, 0.26)
@export var rock_color := Color(0.50, 0.49, 0.46)
@export var tuft_color := Color(0.40, 0.60, 0.30)
@export var hill_color := Color(0.36, 0.54, 0.34)
@export var tree_leaf_color := Color(0.38, 0.60, 0.34)
@export var tree_fruit_color := Color(0.80, 0.30, 0.28)
@export var cloud_color := Color(0.97, 0.98, 1.0)
@export var gold_color := Color(1.0, 0.78, 0.15)
@export var mine_position := Vector3(0, 0, 9.453)  ## where the old mine blobs stood

@export var fence_spacing := 1.6
@export var rock_count := 40
@export var tuft_count := 140
@export var tree_count := 16
@export var fruits_per_tree := 6
@export var hill_count := 7
@export var cloud_count := 6
@export var cloud_speed := 0.5   ## world units per second
@export var cloud_range := 70.0  ## clouds wrap from +range to -range on x
@export var scatter_seed := 7    ## fixed so the scenery looks the same every run

var _mats := {}
var _castles: Array = []        ## per side: [whole, cracked, rubble] nodes
var _castle_state := [-1, -1]
var _clouds: Array[Node3D] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = scatter_seed
	_build_ground()
	_build_mine()
	_build_edges()
	_build_background()
	var colors := [player_castle_color, enemy_castle_color]
	var roofs := [player_roof_color, enemy_roof_color]
	for side in castle_roots.size():
		_castles.append(_build_castle(get_node(castle_roots[side]), colors[side], roofs[side]))
		set_castle_damage(side, 1.0)


func _process(delta: float) -> void:
	for c in _clouds:
		c.position.x += cloud_speed * delta
		if c.position.x > cloud_range:
			c.position.x = -cloud_range


## Shows the whole, cracked or rubble look for a castle from its hp fraction (0..1). Cheap to call every frame.
func set_castle_damage(side: int, hp_fraction: float) -> void:
	if side >= _castles.size():
		return
	var state := 0 if hp_fraction > cracked_below else (1 if hp_fraction > rubble_below else 2)
	if state == _castle_state[side]:
		return
	_castle_state[side] = state
	for i in 3:
		_castles[side][i].visible = i == state


# --- builders ----------------------------------------------------------------

func _mat(color: Color, unshaded := false) -> StandardMaterial3D:
	var key := [color, unshaded]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 1.0
		if unshaded:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mats[key] = m
	return _mats[key]


## Adds one mesh as a child of `parent` with a flat colour.
func _part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = _mat(color)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # only the units cast shadows: far fewer draw calls
	n.position = pos
	n.rotation = rot
	n.scale = scl
	parent.add_child(n)
	return n


func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m


func _ball(radius := 1.0) -> SphereMesh:  # low-poly on purpose
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = 8
	m.rings = 4
	return m


func _cyl(radius: float, height: float, top_radius := -1.0, sides := 8) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.bottom_radius = radius
	m.top_radius = radius if top_radius < 0.0 else top_radius
	m.height = height
	m.radial_segments = sides
	return m


## One MultiMeshInstance3D drawing `mesh` at every transform.
func _multi(mesh: Mesh, color: Color, xforms: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = _mat(color)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


func _build_ground() -> void:
	_part(self, _box(Vector3(400, 1, 160)), Vector3(0, -0.5, -55), grass_color)
	_part(self, _box(Vector3(lane_half_length * 2.0, 0.04, lane_half_width * 2.0)), Vector3(0, 0.02, lane_center_z), dirt_color)


func _build_castle(root: Node3D, body: Color, roof: Color) -> Array:
	var g := -root.position.y  # local y of the ground
	var whole := Node3D.new()
	var cracked := Node3D.new()
	var rubble := Node3D.new()
	var dark := body.darkened(0.15)
	var darker := body.darkened(0.3)
	var leaf := Color(0.35, 0.62, 0.30)
	var brown := Color(0.40, 0.28, 0.18)
	for s in [whole, cracked, rubble]:
		root.add_child(s)
		_part(s, _box(Vector3(2.7, 0.3, 4.1)), Vector3(0, g + 0.15, 0), stone_color.darkened(0.1))  # base slab
	# whole: keep, six battlements, gate, fruit roof with stem and leaf
	_part(whole, _box(Vector3(2.4, 2.2, 3.8)), Vector3(0, g + 1.1, 0), body)
	for x in [-1.0, 1.0]:
		for z in [-1.4, 0.0, 1.4]:
			_part(whole, _box(Vector3(0.4, 0.4, 0.7)), Vector3(x, g + 2.4, z), stone_color)
	_part(whole, _box(Vector3(0.2, 1.3, 1.1)), Vector3(1.2, g + 0.8, 0), brown.darkened(0.4))
	_part(whole, _ball(0.9), Vector3(0, g + 3.0, 0), roof)
	_part(whole, _cyl(0.06, 0.4), Vector3(0, g + 3.9, 0), brown)
	_part(whole, _box(Vector3(0.5, 0.06, 0.25)), Vector3(0.3, g + 4.0, 0), leaf, Vector3(0, 0, 0.4))
	# cracked: darker keep, dark cracks, half the battlements gone or tilted, roof sagging
	_part(cracked, _box(Vector3(2.4, 2.1, 3.8)), Vector3(0, g + 1.05, 0), dark)
	for p in [Vector3(-1.0, 2.35, -1.4), Vector3(1.0, 2.35, 0.0), Vector3(-1.0, 2.35, 1.4)]:
		_part(cracked, _box(Vector3(0.4, 0.4, 0.7)), Vector3(p.x, g + p.y, p.z), stone_color.darkened(0.15))
	_part(cracked, _box(Vector3(0.4, 0.4, 0.7)), Vector3(1.0, g + 2.3, 1.4), stone_color.darkened(0.15), Vector3(0.4, 0, 0.3))
	_part(cracked, _box(Vector3(0.2, 1.3, 1.1)), Vector3(1.2, g + 0.8, 0), brown.darkened(0.4))
	for c in [[0.9, -1.0, 0.2], [1.5, -0.8, -0.3], [1.1, 0.7, 0.1], [0.5, 1.3, -0.4]]:  # [y, z, tilt]
		_part(cracked, _box(Vector3(0.05, 0.9, 0.08)), Vector3(1.22, g + c[0] + 0.4, c[1]), crack_color, Vector3(c[2], 0, 0))
	_part(cracked, _box(Vector3(0.08, 0.08, 1.6)), Vector3(0.4, g + 2.1, 0), crack_color, Vector3(0.2, 0, 0))
	_part(cracked, _ball(0.9), Vector3(0.2, g + 2.8, 0), roof.darkened(0.1), Vector3(0, 0, 0.35))
	_part(cracked, _cyl(0.06, 0.4), Vector3(0.0, g + 3.6, 0), brown, Vector3(0, 0, 0.5))
	# rubble: low heap, scattered blocks, the fruit roof fallen and half buried
	_part(rubble, _box(Vector3(2.3, 0.6, 3.6)), Vector3(0, g + 0.6, 0), darker)
	for i in 9:
		var s := _rng.randf_range(0.3, 0.7)
		_part(rubble, _box(Vector3(s, s * 0.8, s)), Vector3(_rng.randf_range(-1.9, 1.9), g + s * 0.4 + 0.3, _rng.randf_range(-2.4, 2.4)),
			[dark, darker, stone_color.darkened(0.25)][i % 3], Vector3(_rng.randf(), _rng.randf(), _rng.randf()) * 1.2)
	_part(rubble, _ball(0.9), Vector3(1.0, g + 0.55, 0.9), roof.darkened(0.2), Vector3(0.3, 0, 0.5))
	_part(rubble, _box(Vector3(0.05, 0.9, 0.08)), Vector3(1.0, g + 0.9, -0.2), crack_color, Vector3(0.2, 0, 0.1))
	return [whole, cracked, rubble]


func _build_mine() -> void:
	var m := Node3D.new()
	m.position = mine_position
	add_child(m)
	var brown := wood_color.darkened(0.15)
	var shade := Color(0.10, 0.08, 0.07)
	_part(m, _ball(), Vector3(0, 0, 0), rock_color.darkened(0.1), Vector3.ZERO, Vector3(1.25, 0.9, 1.1))  # mound
	for p in [Vector3(-0.9, 0.0, 0.7), Vector3(0.9, 0.0, -0.6), Vector3(-0.5, 0.0, -0.9)]:
		_part(m, _ball(0.3), p, rock_color, Vector3(p.x, 0, 0), Vector3(1, 0.7, 1))
	_part(m, _box(Vector3(0.9, 0.6, 0.4)), Vector3(0, 0.3, 0.95), shade)  # dark arched entrance: box + rounded top
	_part(m, _cyl(0.45, 0.4), Vector3(0, 0.6, 0.95), shade, Vector3(PI / 2, 0, 0))
	for x in [-0.6, 0.6]:  # wooden frame round the entrance
		_part(m, _box(Vector3(0.14, 1.1, 0.2)), Vector3(x, 0.55, 1.05), brown)
	_part(m, _box(Vector3(1.5, 0.16, 0.2)), Vector3(0, 1.1, 1.05), brown)
	for x in [-0.45, 0.45]:  # winch frame on top of the mound
		_part(m, _box(Vector3(0.1, 0.8, 0.1)), Vector3(x, 1.1, -0.1), brown, Vector3(0, 0, -x * 0.5))
	_part(m, _cyl(0.07, 1.1), Vector3(0, 1.45, -0.1), brown.lightened(0.1), Vector3(0, 0, PI / 2))
	# gold pile beside the entrance: flat nuggets, three layers
	var pile := Node3D.new()
	pile.position = Vector3(0.95, 0, 1.25)
	m.add_child(pile)
	var layers := [[Vector3(-0.2, 0.08, 0), Vector3(0.2, 0.08, 0.05), Vector3(0, 0.08, 0.25), Vector3(0.05, 0.08, -0.22)],
		[Vector3(-0.1, 0.22, 0.05), Vector3(0.12, 0.22, 0.1), Vector3(0, 0.22, -0.1)], [Vector3(0, 0.35, 0)]]
	for layer in layers:
		for p in layer:
			_part(pile, _ball(0.2), p, gold_color, Vector3(0, p.x * 9.0, 0), Vector3(1, 0.45, 0.8)).material_override = _gold_mat()


func _gold_mat() -> StandardMaterial3D:
	var m := _mat(gold_color).duplicate() as StandardMaterial3D
	m.metallic = 0.4
	m.emission_enabled = true
	m.emission = gold_color * 0.35
	return m


func _build_edges() -> void:
	var posts: Array[Transform3D] = []
	for z in [lane_center_z - lane_half_width - 0.6, lane_center_z + lane_half_width + 0.8]:
		var x := -lane_half_length
		while x <= lane_half_length:
			posts.append(Transform3D(Basis.IDENTITY, Vector3(x, 0.35, z)))
			x += fence_spacing
		for y in [0.25, 0.55]:
			_part(self, _box(Vector3(lane_half_length * 2.0, 0.07, 0.07)), Vector3(0, y, z), wood_color)
	_multi(_box(Vector3(0.14, 0.7, 0.14)), wood_color.darkened(0.15), posts)
	var rocks: Array[Transform3D] = []
	var tufts: Array[Transform3D] = []
	for i in rock_count + tuft_count:
		var far := _rng.randf() < 0.5  # far or near band, both clear of the lane and fences
		var z := _rng.randf_range(3.0, 6.0) if far else _rng.randf_range(12.8, 15.0)
		var pos := Vector3(_rng.randf_range(-40, 40), 0, z)
		if i < rock_count:
			var s := _rng.randf_range(0.25, 0.5)
			rocks.append(Transform3D(Basis.from_euler(Vector3(0, _rng.randf() * TAU, 0)).scaled(Vector3(s, s * 0.7, s)), pos + Vector3(0, s * 0.3, 0)))
		else:
			var s := _rng.randf_range(0.7, 1.3)
			tufts.append(Transform3D(Basis.from_euler(Vector3(0, _rng.randf() * TAU, 0)).scaled(Vector3(s, s, s)), pos + Vector3(0, 0.2 * s, 0)))
	_multi(_ball(), rock_color, rocks)
	_multi(_cyl(0.18, 0.4, 0.0, 5), tuft_color, tufts)


func _build_background() -> void:
	for i in hill_count:  # far, big and low; only the tops show past the trees
		var r := _rng.randf_range(22.0, 32.0)
		_part(self, _ball(), Vector3(-90.0 + i * 30.0, 0, _rng.randf_range(-100.0, -70.0)),
			hill_color.lerp(Color(0.46, 0.60, 0.40), _rng.randf() * 0.5), Vector3.ZERO, Vector3(r, r * 0.35, r * 0.8))
	var trunks: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	var fruits: Array[Transform3D] = []
	for i in tree_count:
		var pos := Vector3(-55.0 + i * 110.0 / maxf(tree_count - 1, 1), 0, _rng.randf_range(-40.0, -18.0))
		var s := _rng.randf_range(0.8, 1.3)
		trunks.append(Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)), pos + Vector3(0, 0.8 * s, 0)))
		var crown := pos + Vector3(0, 2.9 * s, 0)
		crowns.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.7, 1.5, 1.7) * s), crown))
		for j in fruits_per_tree:
			var dir := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.3, 1), _rng.randf_range(-1, 1)).normalized()
			fruits.append(Transform3D(Basis.IDENTITY, crown + dir * 1.65 * s * Vector3(1, 0.9, 1)))
	_multi(_cyl(0.25, 1.6, 0.18), wood_color.darkened(0.2), trunks)
	_multi(_ball(), tree_leaf_color, crowns)
	_multi(_ball(0.16), tree_fruit_color, fruits)
	for i in cloud_count:  # a few blobs of low-poly spheres, unshaded white
		var c := Node3D.new()
		c.position = Vector3(_rng.randf_range(-cloud_range, cloud_range), _rng.randf_range(12.0, 15.0), _rng.randf_range(-85.0, -55.0))
		for p in [Vector3(0, 0, 0), Vector3(3.5, -0.4, 0.5), Vector3(-3.5, -0.5, -0.3), Vector3(1.5, 0.8, 0)]:
			var n := _part(c, _ball(), p, cloud_color, Vector3.ZERO, Vector3(3.2, 1.5, 2.0))
			n.material_override = _mat(cloud_color, true)
		add_child(c)
		_clouds.append(c)
