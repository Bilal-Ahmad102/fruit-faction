extends Node3D
## Draws one Unit: model (or placeholder), team ring, health bar, turned spiral. Reads state, never writes it.

## Team colours, set from cfg.team_color_you / team_color_enemy when a view starts. main.gd still reads
## TEAM[side] for the base boxes while building the scene, before any view exists, so it sees these defaults.
static var TEAM := [Color(0.25, 0.85, 0.85), Color(1.0, 0.93, 0.75)]
const TINT := 0.4   # how strongly the model takes its team colour: model still reads, side is clear on a phone
static var _tints := {}   # Color -> shared overlay material, one per side
const TURNED := Color(0.9, 0.2, 0.9)

var u: Unit
var main: Node3D
var row: Dictionary
var height := 3.0
var pivot := Node3D.new()
var anim: AnimationPlayer
var ring: Node3D
var bar := Node3D.new()
var fill := MeshInstance3D.new()
var spiral := MeshInstance3D.new()
var door: MeshInstance3D
var z := 0.0
var _side_shown := -1
var _one_shot := 0.0         # seconds an ability animation still owns the model
var _dying := false


func _init(unit: Unit, arena: Node3D) -> void:
	u = unit
	main = arena


func _ready() -> void:
	row = main.battle.row(u)
	TEAM = [Color.html(main.bal.cfg.team_color_you), Color.html(main.bal.cfg.team_color_enemy)]
	# sideways spread is visual only and never changes who is in range (5.2)
	z = (float(u.id * 37 % 7) / 6.0 - 0.5) * main.bal.cfg.lane_spread if not u.is_structure else -0.5
	add_child(pivot)
	if u.is_structure:
		_build_structure()
	else:
		height = row.model_height
		_build_model()
		for mi in pivot.find_children("*", "MeshInstance3D", true, false):
			mi.material_overlay = _tint(TEAM[u.side])
	_build_bar()
	spiral.mesh = TorusMesh.new()
	spiral.mesh.inner_radius = 0.15
	spiral.mesh.outer_radius = 0.3
	spiral.material_override = _flat(TURNED)
	spiral.position.y = height + 1.0
	add_child(spiral)
	_process(0.0)


func _build_model() -> void:
	var path: String = row.model
	if path != "-" and ResourceLoader.exists(path):
		var m: Node3D = load(path).instantiate()
		pivot.add_child(m)
		_fit(m, height)
		var players := m.find_children("*", "AnimationPlayer", true, false)
		anim = players[0] if players else null
	else:
		# shortcut: capsule stand-in until the model is exported as a light GLB, swap by setting units.csv model
		var m := MeshInstance3D.new()
		m.mesh = CapsuleMesh.new()
		m.mesh.radius = height * 0.25
		m.mesh.height = height
		m.position.y = height / 2
		m.material_override = _lit(Color.from_hsv(float(hash(u.type) % 100) / 100.0, 0.55, 0.85))
		pivot.add_child(m)
		var label := Label3D.new()
		label.text = row.name
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position.y = height + 0.3
		label.font_size = 48
		label.outline_size = 12
		pivot.add_child(label)


## Scales an imported model to `h` feet tall, feet on the ground (exports come in at different sizes).
func _fit(m: Node3D, h: float) -> void:
	var box := AABB()
	var first := true
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = m.global_transform.affine_inverse() * mi.global_transform * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	var s := h / maxf(box.size.y, 0.001)
	m.scale = Vector3.ONE * s
	m.position.y = -box.position.y * s


func _build_structure() -> void:
	if u.type == "wall":
		height = 3.5
		var w := MeshInstance3D.new()
		w.mesh = BoxMesh.new()
		w.mesh.size = Vector3(0.8, height, main.bal.cfg.lane_spread + 3.0)
		w.position.y = height / 2
		w.material_override = _lit(Color(0.55, 0.38, 0.22))
		pivot.add_child(w)
		door = MeshInstance3D.new()
		door.mesh = BoxMesh.new()
		door.mesh.size = Vector3(0.9, 2.2, 1.8)
		door.material_override = _lit(Color(0.35, 0.22, 0.12))
		pivot.add_child(door)
	else:
		height = 5.0
		var t := MeshInstance3D.new()
		t.mesh = CylinderMesh.new()
		t.mesh.top_radius = 0.8
		t.mesh.bottom_radius = 1.0
		t.mesh.height = height
		t.position.y = height / 2
		t.material_override = _lit(Color(0.6, 0.45, 0.3))
		pivot.add_child(t)


func _build_bar() -> void:
	bar.position.y = height + 0.55
	add_child(bar)
	var frame := _quad(Vector2(1.5, 0.26), Color(0.1, 0.1, 0.1))
	bar.add_child(frame)
	fill.mesh = QuadMesh.new()
	fill.mesh.size = Vector2(1.3, 0.16)
	fill.position.z = 0.01
	bar.add_child(fill)
	var heart := _quad(Vector2(0.26, 0.26), Color(0.9, 0.15, 0.2))  # shortcut: square heart, swap for a heart sprite with the HUD art
	heart.position = Vector3(-0.85, 0, 0.02)
	bar.add_child(heart)


func _process(dt: float) -> void:
	position = Vector3(u.pos, 0.0, z)
	if _side_shown != u.side:
		_side_shown = u.side
		_build_ring()
		fill.material_override = _flat(TEAM[u.side])
		if not u.is_structure:
			pivot.rotation.y = deg_to_rad(row.model_yaw) + (0.0 if u.side == 0 else PI)
	bar.global_basis = main.cam.global_basis
	var ratio := clampf(u.hp / u.max_hp, 0.0, 1.0)
	fill.scale.x = maxf(ratio, 0.001)
	fill.position.x = -0.65 * (1.0 - ratio)
	spiral.visible = u.turned and u.alive
	spiral.rotate_y(dt * 4.0)
	if ring:
		ring.scale = Vector3.ONE * (1.6 if main.targeting and u in main.targeting.picked else 1.0)
	if door:
		var own_near: bool = main.battle.in_range(u.pos, 2.0, -1, u.side).any(func(x: Unit): return not x.is_structure)
		door.position.y = lerpf(door.position.y, 3.2 if own_near else 1.1, minf(1.0, dt * 8.0))
	if not u.alive:
		_die()
		return
	_one_shot -= dt
	if anim and _one_shot <= 0.0:
		match u.state:
			"march", "to_mine", "to_base":
				_loop(row.anim_move)
			"attack", "dig", "build", "explode":
				_loop(row.anim_attack)
			_:
				anim.pause()


func _loop(name: String) -> void:
	if not anim.has_animation(name):
		return
	if anim.current_animation != name or not anim.is_playing():
		anim.get_animation(name).loop_mode = Animation.LOOP_LINEAR
		anim.play(name, 0.15)


func play_attack() -> void:
	if anim and anim.has_animation(row.get("anim_attack", "-")) and _one_shot <= 0.0:
		anim.play(row.anim_attack, 0.1)
		anim.seek(0.0)


func play_ability() -> void:
	if anim and anim.has_animation(row.get("anim_ability", "-")):
		var a: Animation = anim.get_animation(row.anim_ability)
		a.loop_mode = Animation.LOOP_NONE
		anim.play(row.anim_ability, 0.1)
		_one_shot = a.length


## Pop and squish, never an injury (design rule 4). No death animations exist yet, so it is a tween.
func _die() -> void:
	if _dying:
		return
	_dying = true
	bar.visible = false
	if anim:
		anim.pause()
	var t: float = 0.5 if u.is_structure else row.death_time
	var tw := create_tween()
	tw.tween_property(pivot, "scale", Vector3(1.35, 0.25, 1.35), t * 0.35)
	tw.tween_property(pivot, "scale", Vector3(1.6, 0.05, 1.6), t * 0.35)
	tw.tween_property(pivot, "scale", Vector3.ZERO, t * 0.25)


func _build_ring() -> void:
	if ring:
		ring.queue_free()
	ring = Node3D.new()
	ring.position.y = 0.05
	add_child(ring)
	var r := 0.9 if not u.is_structure else 1.4
	if u.side == 0:  # solid aqua ring
		var t := MeshInstance3D.new()
		t.mesh = TorusMesh.new()
		t.mesh.inner_radius = r - 0.12
		t.mesh.outer_radius = r
		t.material_override = _flat(TEAM[0], false)
		ring.add_child(t)
	else:  # notched cream ring: colour is never the only cue
		for i in 8:
			var seg := MeshInstance3D.new()
			seg.mesh = BoxMesh.new()
			seg.mesh.size = Vector3(0.45 * r, 0.06, 0.14)
			var ang := TAU * i / 8.0
			seg.position = Vector3(cos(ang), 0, sin(ang)) * (r - 0.06)
			seg.rotation.y = -ang + PI / 2
			seg.material_override = _flat(TEAM[1], false)
			ring.add_child(seg)


func _quad(size: Vector2, c: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = QuadMesh.new()
	m.mesh.size = size
	m.material_override = _flat(c)
	return m


func _flat(c: Color, on_top := true) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.no_depth_test = on_top
	mat.render_priority = 1 if on_top else 0
	return mat


## See-through unshaded colour laid over a model's own materials: no texture, shared by every unit of a side.
func _tint(c: Color) -> StandardMaterial3D:
	if not _tints.has(c):
		var mat := _flat(c, false)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = TINT
		_tints[c] = mat
	return _tints[c]


func _lit(c: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	return mat
