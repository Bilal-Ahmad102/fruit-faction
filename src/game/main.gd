extends Node3D
## Test arena (milestone 3): builds the lane, draws units, pans the camera and turns input into requests.
## All rules live in Battle; this script only asks it and shows the answer.

const UnitView := preload("res://src/game/unit_view.gd")
const ArenaUI := preload("res://src/ui/arena_ui.gd")
const LONG_PRESS := 0.45     # seconds; touch stand-in for right double click
const PICK_RADIUS := 64.0    # pixels; a thumb-sized pick on a 6-inch screen
const DRAG_START := 14.0     # pixels before a press becomes a pan

var bal: Balance
var battle: Battle
var views := {}              # Unit -> UnitView
var proj_views := {}         # projectile id -> [projectile, Node3D]
var cam: Camera3D
var ui: CanvasLayer
var targeting := {}          # {caster: Unit, ability: String, picked: Array} while picking mind control targets
var _press := {}             # {pos, time, moved, touch}


func _ready() -> void:
	bal = Balance.load_dir("res://data")
	ui = ArenaUI.new()
	add_child(ui)
	if not bal.errors.is_empty():
		ui.show_errors(bal.errors)
		return
	battle = Battle.new(bal)
	battle.unit_added.connect(_on_unit_added)
	battle.unit_removed.connect(func(u): if views.has(u): views[u].queue_free(); views.erase(u))
	battle.attacked.connect(func(u): if views.has(u): views[u].play_attack())
	battle.ability_used.connect(func(u, id): if views.has(u): views[u].play_ability())
	battle.projectile_added.connect(_on_projectile_added)
	battle.projectile_removed.connect(func(p): if proj_views.has(p.id): proj_views[p.id][1].queue_free(); proj_views.erase(p.id))
	battle.effect.connect(_on_effect)
	_build_world()
	ui.setup(self)


func _physics_process(dt: float) -> void:
	if battle:
		battle.step(dt)


func _process(_dt: float) -> void:
	if battle == null:
		return
	for pv in proj_views.values():
		var p: Dictionary = pv[0]
		var t: Unit = p.target
		var h := 1.2 if p.from_structure == false else 4.5
		pv[1].position = Vector3(p.pos, lerpf(h, 1.2, clampf(1.0 - absf(t.pos - p.pos) / 15.0, 0.0, 1.0)), 0.0)
	if _press and not _press.moved and Time.get_ticks_msec() / 1000.0 - _press.time >= LONG_PRESS:
		_press.moved = true  # fire once
		open_menu_at(_press.pos)


# --- World -----------------------------------------------------------------------

func _build_world() -> void:
	var lane: float = bal.cfg.lane_length
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.62, 0.85, 1.0)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.85, 0.85, 0.9)
	env.environment.ambient_light_energy = 0.6
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	add_child(sun)
	_box(Vector3(lane / 2, -0.05, 0), Vector3(lane + 60, 0.1, 40), Color(0.45, 0.72, 0.35))
	_box(Vector3(lane / 2, -0.02, 0), Vector3(lane, 0.1, bal.cfg.lane_spread + 3.0), Color(0.82, 0.72, 0.5))
	for side in 2:
		var c: Color = UnitView.TEAM[side]
		_box(Vector3(battle.base_pos(side) - battle.dir(side) * 3.0, 3.0, -1.0), Vector3(5, 6, 7), c.darkened(0.25))
		_box(Vector3(battle.mine_pos(side), 0.6, -3.2), Vector3(2.2, 1.2, 1.6), Color(0.95, 0.78, 0.15))
	cam = Camera3D.new()
	cam.fov = 40
	add_child(cam)
	_set_cam_x(20.0)


func _box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	m.position = pos
	add_child(m)
	return m


func _set_cam_x(x: float) -> void:
	x = clampf(x, 0.0, bal.cfg.lane_length)
	cam.position = Vector3(x, 10.0, 29.0)
	cam.look_at(Vector3(x, 1.5, 0.0))


func _on_unit_added(u: Unit) -> void:
	var v := UnitView.new(u, self)
	views[u] = v
	add_child(v)


func _on_projectile_added(p: Dictionary) -> void:
	var m := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	if p.kind == "banana":
		m.mesh = CapsuleMesh.new()
		m.mesh.radius = 0.18
		m.mesh.height = 0.8
		m.rotation_degrees.z = 90
		mat.albedo_color = Color(1.0, 0.9, 0.2)
	else:
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(0.9, 0.06, 0.06)
		mat.albedo_color = Color(0.35, 0.22, 0.1)
	m.material_override = mat
	m.position = Vector3(p.pos, 1.2, 0)
	add_child(m)
	proj_views[p.id] = [p, m]


func _on_effect(kind: String, pos: float, radius: float) -> void:
	var colors := {poison = Color(0.4, 0.9, 0.2, 0.45), meteor_shower = Color(1.0, 0.45, 0.1, 0.5),
		explode = Color(1.0, 0.6, 0.1, 0.55), mind_control = Color(0.9, 0.2, 0.9, 0.6), clone = Color(1, 1, 1, 0.6)}
	var band := MeshInstance3D.new()
	band.mesh = BoxMesh.new()
	# area effects are a band across the whole lane: exactly the area they hit (5.2)
	band.mesh.size = Vector3(maxf(radius * 2.0, 1.2), 0.15 if radius > 0 else 2.5, bal.cfg.lane_spread + 3.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colors.get(kind, Color(1, 1, 1, 0.5))
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	band.material_override = mat
	band.position = Vector3(pos, 0.1 if radius > 0 else 1.5, 0)
	add_child(band)
	var tw := band.create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.8)
	tw.tween_callback(band.queue_free)


# --- Input: right double click or long press opens the menu; drag pans ---------------

func _unhandled_input(e: InputEvent) -> void:
	if battle == null:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT and e.pressed and e.double_click:
		open_menu_at(e.position)
	elif (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) or e is InputEventScreenTouch:
		if e.pressed:
			_press = {pos = e.position, time = Time.get_ticks_msec() / 1000.0, moved = false, touch = e is InputEventScreenTouch}
		elif _press:
			if not _press.moved and targeting:
				_pick_target(e.position)
			elif not _press.moved:
				ui.close_menu()
			_press = {}
	elif (e is InputEventMouseMotion and _press and not _press.touch) or (e is InputEventScreenDrag and _press):
		if _press.moved or e.position.distance_to(_press.pos) > DRAG_START:
			_press.moved = true
			_set_cam_x(cam.position.x - e.relative.x * 0.05)


## Nearest living unit to a screen point, within a thumb's reach.
func unit_at(screen: Vector2, side := -1) -> Unit:
	var best: Unit = null
	var best_d := PICK_RADIUS
	for u in views:
		if not u.alive or (side >= 0 and u.side != side):
			continue
		var world: Vector3 = views[u].global_position + Vector3.UP * 1.5
		if cam.is_position_behind(world):
			continue
		var d := cam.unproject_position(world).distance_to(screen)
		if d < best_d:
			best_d = d
			best = u
	return best


func open_menu_at(screen: Vector2) -> void:
	if targeting:
		return
	var u := unit_at(screen, 0)
	if u and not u.is_structure:
		ui.open_menu(u)


func _pick_target(screen: Vector2) -> void:
	var u := unit_at(screen, 1 - targeting.caster.side)
	if u == null or u.is_structure:
		ui.toast("Tap an enemy unit")
		return
	if targeting.get("send", false):  # a bomber's order: one enemy, and the bomber runs to it
		targeting.picked = [u]
		return
	if u in targeting.picked:
		targeting.picked.erase(u)
	elif targeting.picked.size() < int(bal.abilities[targeting.ability].amount):
		targeting.picked.append(u)


# --- Requests from the UI -------------------------------------------------------------

func request(why: String) -> void:
	if why != "":
		ui.toast(why)

func request_ability(u: Unit, id: String) -> void:
	if bal.abilities[id].kind == "mind_control":
		if u.cooldowns.get(id, 0.0) > 0.0:
			return request("Ready in %ds" % ceili(u.cooldowns[id]))
		targeting = {caster = u, ability = id, picked = []}
		ui.close_menu()
		ui.show_targeting(true)
		return
	request(battle.use_ability(u, id))

## Send-bomber targeting: the menu's "Send to an enemy" button.
func start_send(u: Unit) -> void:
	targeting = {caster = u, ability = "explode", picked = [], send = true}
	ui.close_menu()
	ui.show_targeting(true)

func finish_targeting(cast: bool) -> void:
	if cast and targeting.get("send", false):
		request("Tap an enemy first" if targeting.picked.is_empty() else battle.send_bomber(targeting.caster, targeting.picked[0].pos))
	elif cast:
		request(battle.use_ability(targeting.caster, targeting.ability, targeting.picked))
	targeting = {}
	ui.show_targeting(false)
