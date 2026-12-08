extends Node3D
## Test arena: buy any of the 7 fruit units. The enemy side is played by EnemyAI, or by hand with its
## buy buttons when enemy_ai is off. Right click (or long press) on a unit opens its menu:
## abilities, building walls and towers, upgrades. Destroying a castle ends the round; a match is best of
## three (design/game-brief.md). Winning a match moves to the next level's computer (data/levels.csv).
## Layout, UI and buy buttons live in test_areana.tscn. Rules come from Battle, numbers from data/*.csv.

const ROUNDS_TO_WIN := 2  ## round wins that decide the match

## Which scene draws each unit type (units.csv id -> scene). Set in the Inspector.
@export var unit_scenes := {}
## Which scene draws each projectile kind (arrow, banana) in flight. Set in the Inspector.
@export var projectile_scenes := {}
@export var arrow_arc := 0.08  ## arc height per world unit of flight distance
## Which scene plays each Battle effect (explode, meteor_shower, ...) and each arena effect (heal,
## power_up, banana_hit, build_done). Set in the Inspector.
@export var effect_scenes := {}
## Show the start screen first. Off: the match starts at once (recording and test tools).
@export var show_start_screen := true
@export var end_screen_delay := 1.5  ## seconds to watch the castle fall before the result shows
## The computer plays the enemy side. Off: the enemy buy buttons show and you control both sides.
@export var enemy_ai := true
@export var dev_gold := 1000  ## gold per press of the developer button (debug builds only)
## Fruits cast sun shadows. Always off in web and phone builds: shadows double the draw calls.
@export var unit_shadows := true
@export_group("Unit menu")
@export var pick_radius := 80.0      ## px from a unit's middle that a click or touch still picks it
@export var long_press_time := 0.5   ## seconds a touch must be held to open the menu
@export var menu_offset := Vector2(36, -60)  ## px from the unit to the menu's top-left corner
@export_group("")
@export_group("Training")
## Shown on the head of each fruit still in training: seconds until it is ready to march.
@export var training_timer_scene: PackedScene
@export var training_spacing := 1.1  ## world units between fruits waiting on a castle
@export var training_row := 4        ## fruits per row (back to front) before the next row starts
@export_group("")
@export_group("Damage numbers")
@export var damage_number_scene: PackedScene
@export var your_hit_color := Color(1.0, 0.45, 0.4)   ## damage taken by your side
@export var enemy_hit_color := Color(1.0, 0.85, 0.3)  ## damage dealt to the enemy
@export var heal_color := Color(0.4, 1.0, 0.45)       ## health restored by a healer
@export var heal_number_interval := 1.0               ## heals tick every frame: show them added up this often
## At most one number per unit this often; hits in between add up (keeps poison ticks readable).
@export var number_interval := 0.3

@onready var _player_base: Marker3D = $Lane/PlayerBase
@onready var _enemy_base: Marker3D = $Lane/EnemyBase
@onready var _player_mine: Marker3D = $Lane/PlayerMineSpot
@onready var _enemy_mine: Marker3D = $Lane/EnemyMineSpot
@onready var _units: Node3D = $Units
@onready var _castle_bars: Array[Node3D] = [$CastleBars/PlayerCastleBar, $CastleBars/EnemyCastleBar]
@onready var _effects: Node3D = $Effects
## Where fruits in training wait: on top of each castle, at the back. Move the markers in the editor.
@onready var _training_spots: Array[Node3D] = [$Lane/PlayerTrainingSpot, $Lane/EnemyTrainingSpot]

## This match's playing time and counts; static so they survive the reload between rounds.
static var _match := {time = 0.0, trained = 0, defeated = 0}

var battle: Battle
var _profile: Profile
var _views := {}  ## Unit -> unit view
var _sides := {}  ## Unit -> side last seen, to tell which fruit mind control just turned
var _pending_damage := {}  ## Unit -> damage not shown yet
var _pending_heal := {}    ## Unit -> healing not shown yet
var _next_heal_number := {}  ## Unit -> time (s) its next heal number may show
var _shots := {}           ## projectile id -> {p, node, from: Vector3, distance}
var _training := [[], []]  ## per side, in queue order: {entry, view, timer} for each fruit in training
var _next_number := {}     ## Unit -> time (s) its next number may show
var _ai: EnemyAI
var _playing := false      ## the battle runs only between Play and the end of the match
static var _skip_start_once := false  ## Next Round and Play Again reload the scene straight into a fight
static var _rounds_won: Array[int] = [0, 0]  ## per side; static so it survives the reload between rounds
static var _level := 1     ## the computer's level; static, not saved: back to 1 when the game is closed
var _menu_unit: Unit       ## whose menu is open, or null
var _press_at := -1.0      ## when the current left press / touch started, -1 when none
var _press_pos := Vector2.ZERO
var _hovered: Unit          ## unit highlighted under the pointer, or null
var _pointer := Vector2(-1000, -1000)  ## where the mouse or finger last was
var _targeting := ""       ## ability waiting for the player to pick enemies (mind control), or ""
var _target_caster: Unit
var _targets: Array[Unit] = []


func _ready() -> void:
	if OS.is_debug_build():  # editor and debug exports only, never the released game
		_add_dev_gold_button()
	_show_score()
	_profile = Profile.load_file()
	var bal := Balance.load_dir("res://data")
	if not bal.errors.is_empty():
		_show_message("Balance data has errors:\n" + "\n".join(bal.errors), 0.0)
		return
	# The map sets its own distances: the lane runs from PlayerBase to EnemyBase along X.
	bal.cfg.lane_length = _enemy_base.global_position.x - _player_base.global_position.x
	bal.cfg.mine_offset = _player_mine.global_position.x - _player_base.global_position.x
	# shortcut: Battle has one mine_offset for both sides, so the mine spots must mirror; add a per-side offset if a map needs it
	if not is_equal_approx(_enemy_base.global_position.x - _enemy_mine.global_position.x, bal.cfg.mine_offset):
		push_warning("PlayerMineSpot and EnemyMineSpot are not the same distance from their bases; using the player's.")
	battle = Battle.new(bal)
	battle.unit_added.connect(_on_unit_added)
	battle.unit_removed.connect(_on_unit_removed)
	battle.side_lost.connect(_on_side_lost)
	battle.damaged.connect(_on_damaged)
	battle.healed.connect(_on_healed)
	battle.attacked.connect(func(u: Unit): if _views.has(u): _views[u].play_attack())
	battle.projectile_added.connect(_on_shot_added)
	battle.projectile_removed.connect(_on_shot_removed)
	battle.effect.connect(_on_effect)
	battle.ability_used.connect(_on_ability_used)
	battle.place_castles()
	%Level.text = "Level %d" % _level
	if enemy_ai:
		_ai = EnemyAI.new(battle, 1, randi(), bal.levels[str(_level)])
		battle.dig_bonus[1] = bal.levels[str(_level)].ai_gold_per_dig_bonus
	for n in $CanvasLayer/Control/HBoxContainer.get_children():
		if n.name.begins_with("Enemy"):  # the computer buys for the enemy
			n.visible = not enemy_ai
	if show_start_screen and not _skip_start_once:
		%StartScreen.show()
	else:
		start_match()
	_skip_start_once = false
	for side in 2:
		_castle_bars[side].get_node("PlayerFill").visible = side == 0
		_castle_bars[side].get_node("EnemyFill").visible = side == 1


## Developer tool: a button under your gold that gives your side `dev_gold` more.
func _add_dev_gold_button() -> void:
	var b := Button.new()
	b.name = "DevGold"
	b.text = "+%d gold (dev)" % dev_gold
	b.focus_mode = Control.FOCUS_NONE
	b.position = Vector2(12, 56)
	b.pressed.connect(func(): if battle: battle.add_gold(0, dev_gold))
	var start: Control = %StartScreen
	start.get_parent().add_child(b)
	start.get_parent().move_child(b, start.get_index())  # the start screen covers it


func _physics_process(delta: float) -> void:
	if battle and _playing:
		if _ai:
			_ai.step(delta)
		if battle.winner < 0:
			_match.time += delta
		battle.step(delta)


func _process(_delta: float) -> void:
	if battle == null:
		return
	# Army shows spawned units only; queued ones (still counted by the limits) follow as (+N)
	var queued := [battle.queues[0].size(), battle.queues[1].size()]
	%PlayerGold.text = "Gold %d   Army %d/%d%s" % [battle.gold[0], battle.army_count(0) - queued[0], battle.bal.cfg.army_limit,
		" (+%d)" % queued[0] if queued[0] else ""]
	%EnemyGold.text = "Enemy gold %d   Army %d/%d%s" % [battle.gold[1], battle.army_count(1) - queued[1], battle.bal.cfg.army_limit,
		" (+%d)" % queued[1] if queued[1] else ""]
	for side in 2:
		var c: Unit = battle.castles[side]
		var ratio := maxf(c.hp / c.max_hp, 0.001)
		_castle_bars[side].get_node("PlayerFill").scale.x = ratio
		_castle_bars[side].get_node("EnemyFill").scale.x = ratio
	_show_numbers()
	_move_shots()
	_show_training()
	_update_menu()
	_update_hover()
	if _press_at >= 0.0 and Time.get_ticks_msec() / 1000.0 - _press_at >= long_press_time:
		_press_at = -1.0
		_open_menu(_unit_at(_press_pos))


## Called by the buy buttons. Shows the reason when the purchase is refused.
func buy(side: int, unit_type: String) -> void:
	if battle.winner >= 0:  # keep the result on screen
		return
	var why := battle.buy(side, unit_type)
	if why != "":
		_show_message(why)


func _on_unit_added(u: Unit) -> void:
	if u.type == "castle":  # the castles are the CSG bases already in the scene
		return
	_sides[u] = u.side
	if u.side == 0 and not u.is_structure:
		_match.trained += 1  # clones are taken off again in _on_effect
	if not unit_scenes.has(u.type):
		push_warning("No scene set for unit type '%s' in unit_scenes." % u.type)
		return
	var view: Node3D = unit_scenes[u.type].instantiate()
	view.unit = u
	view.row = battle.row(u)
	view.lane_origin = _player_base.global_position
	if "team_colors" in view and not u.is_structure:  # config.csv team_color_you / team_color_enemy
		view.team_colors = [Color.html(battle.bal.cfg.team_color_you), Color.html(battle.bal.cfg.team_color_enemy)]
	if u.is_structure:
		_units.add_child(view)
		_views[u] = view
		_play_effect("build_done", _player_base.global_position + Vector3(u.pos, 0.3, 0))
		return
	view.action_time = _action_time(view.row)
	if "digs_per_trip" in view:
		view.digs_per_trip = battle.bal.cfg.digs_per_trip
	if "aura_radius" in view:
		for a in view.row.abilities:
			if battle.bal.abilities[a].kind == "passive_heal":
				view.aura_radius = battle.bal.abilities[a].range
	_units.add_child(view)
	_views[u] = view
	_set_shadows(view)


## Shows every queued fruit waiting on top of its castle with a countdown on its head. Workers and the
## first queued fighter count down live; fighters behind it show their full train time in whole seconds, dimmed. Display only: a preview is
## not on the battlefield and can't be hit; Battle adds the real unit when the timer runs out.
func _show_training() -> void:
	for side in 2:
		var queue: Array = battle.queues[side]
		var shown: Array = _training[side]
		for item in shown.duplicate():
			if not queue.any(func(e): return is_same(e, item.entry)):
				item.view.queue_free()  # trained: the real unit takes its place
				shown.erase(item)
		for e in queue:
			if not shown.any(func(item): return is_same(item.entry, e)):
				shown.append(_make_preview(side, e))
		var fighter_training := false
		for i in shown.size():
			var item: Dictionary = shown[i]
			var is_worker: bool = battle.bal.units[item.entry.type].role == "worker"
			var waiting := not is_worker and fighter_training
			fighter_training = fighter_training or not is_worker
			item.timer.text = ("%ds" % ceili(item.entry.left)) if waiting else "%.1f" % item.entry.left
			item.timer.modulate = Color(1, 1, 1, 0.5) if waiting else Color.WHITE
			# from the training spot at the back of the roof toward the front; full rows step away from the camera
			var along := i % training_row
			var back := i / training_row
			item.view.position = _training_spots[side].global_position + Vector3(
				battle.dir(side) * along * training_spacing, 0.0, -back * training_spacing)


func _make_preview(side: int, entry: Dictionary) -> Dictionary:
	var row: Dictionary = battle.bal.units[entry.type]
	var view: Node3D = unit_scenes[entry.type].instantiate()  # no unit set: the view stays still
	_units.add_child(view)
	_set_shadows(view)
	view.get_node("PlayerRing").visible = side == 0
	view.get_node("EnemyRing").visible = side == 1
	view.get_node("HealthBar").visible = false
	view.get_node("Pivot").rotation.y = 0.0 if side == 0 else PI  # face the enemy
	var anim: AnimationPlayer = view.get_node("Pivot/Model/AnimationPlayer")
	if anim.has_animation(row.anim_move):
		anim.play(row.anim_move)
		anim.pause()  # stand in the first frame of the walk
	var timer: Label3D = training_timer_scene.instantiate()
	timer.position.y = view.get_node("HealthBar").position.y
	view.add_child(timer)
	return {entry = entry, view = view, timer = timer}


## Seconds the unit's action animation is fitted to, so its key frame lands with the game event:
## a dig for workers; the fuse for bombers, with the pop frame (hit_times) at the fuse's end;
## one attack for everyone else.
func _action_time(row: Dictionary) -> float:
	match row.role:
		"worker":
			return battle.bal.cfg.dig_time
		"bomber":
			var fuse: float = battle.bal.abilities[row.abilities[0]].duration
			return fuse / maxf(row.hit_times[0], 0.01)
		"healer":
			return 0.0  # healing is a steady aura: play the animation as made
	return row.attack_interval


func _set_shadows(view: Node3D) -> void:
	if unit_shadows and not OS.has_feature("web") and not OS.has_feature("mobile"):
		return
	for g in view.find_children("*", "GeometryInstance3D", true, false):
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _on_effect(kind: String, pos: float, radius: float) -> void:
	var middle := _player_base.global_position + Vector3(pos, 0.8, 0)
	match kind:
		"clone":  # Battle reports the cloner's spot; the puffs go where the copies (just added) stand
			for c in battle.units.slice(-int(battle.bal.abilities[kind].amount)):
				_play_effect(kind, _fruit_spot(c), radius)
				if c.side == 0:
					_match.trained -= 1
		"mind_control":  # on the turned fruit, in its own crowd row
			for u in _views:
				if u.pos == pos and u.side != _sides[u]:
					_sides[u] = u.side
					_play_effect(kind, _fruit_spot(u), radius)
					break
		_:
			_play_effect(kind, middle, radius)


## The middle of a fruit's body (its view may not have moved there yet).
func _fruit_spot(u: Unit) -> Vector3:
	return _player_base.global_position + Vector3(u.pos, 0.8, _views[u].row_offset(u))


## Plays effect_scenes[kind] at `at`, a position inside `parent` (default: the world). Each frees itself.
func _play_effect(kind: String, at: Vector3, radius := 1.0, parent: Node3D = _effects) -> void:
	if not effect_scenes.has(kind):
		return
	var fx: Node3D = effect_scenes[kind].instantiate()
	if "radius" in fx:
		fx.radius = maxf(radius, 0.8)  # mind control and clone have no area: still show a small one
	fx.position = at  # Effects sits at the origin
	parent.add_child(fx)


func _on_ability_used(u: Unit, id: String) -> void:
	if u.type == "archer" and battle.bal.abilities[id].kind == "buff" and _views.has(u):
		_play_effect("power_up", Vector3.ZERO, 1.0, _views[u])  # follows the archer


func _on_unit_removed(u: Unit) -> void:
	_pending_damage.erase(u)
	_pending_heal.erase(u)
	_next_heal_number.erase(u)
	_next_number.erase(u)
	_sides.erase(u)
	if _views.has(u):
		_views[u].queue_free()
		_views.erase(u)


func _on_damaged(u: Unit, amount: float) -> void:
	# a fruit's last hit (Battle never hurts the dead); a bomber whose fuse ran out was not defeated by you
	if u.hp <= 0.0 and u.side == 1 and not u.is_structure and not (u.state == "explode" and u.work_timer <= 0.0):
		_match.defeated += 1
	if u.state == "explode" and u.hp <= 0.0:  # a bomber popping itself: the blast says it all
		return
	_pending_damage[u] = _pending_damage.get(u, 0.0) + amount
	if _views.has(u):  # castles have no view, so they don't shake
		_views[u].shake()


func _on_healed(healer: Unit, target: Unit, amount: float) -> void:
	_pending_heal[target] = _pending_heal.get(target, 0.0) + amount
	if _views.has(healer):
		_views[healer].show_aura()


func _show_numbers() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	for u in _pending_damage.keys():
		var amount: float = _pending_damage[u]
		if amount < 1.0 or now < _next_number.get(u, 0.0):
			continue
		var anchor: Vector3
		if u.type == "castle":
			anchor = _castle_bars[u.side].global_position + Vector3(0, 0.5, 0)
		elif _views.has(u):
			anchor = _views[u].number_anchor()
		else:
			_pending_damage.erase(u)
			continue
		var n: Label3D = damage_number_scene.instantiate()
		n.text = str(roundi(amount))
		n.modulate = your_hit_color if u.side == 0 else enemy_hit_color
		n.position = anchor + Vector3(randf_range(-0.3, 0.3), 0, 0)  # Effects sits at the origin
		_effects.add_child(n)
		_pending_damage.erase(u)
		_next_number[u] = now + number_interval
	for u in _pending_heal.keys():
		var amount: float = _pending_heal[u]
		if amount < 1.0 or now < _next_heal_number.get(u, 0.0):
			continue
		if not _views.has(u):
			_pending_heal.erase(u)
			continue
		var n: Label3D = damage_number_scene.instantiate()
		n.text = "+%d" % roundi(amount)
		n.modulate = heal_color
		n.position = _views[u].number_anchor() + Vector3(randf_range(-0.3, 0.3), 0, 0)
		_effects.add_child(n)
		if not u.is_structure:  # at most once per heal_number_interval per fruit
			_play_effect("heal", Vector3(0, 1.0, 0), 1.0, _views[u])
		_pending_heal.erase(u)
		_next_heal_number[u] = now + heal_number_interval


## Where a shot leaves from or flies to: a unit's chest, or the middle of a castle.
func _aim_point(u: Unit) -> Vector3:
	if _views.has(u):
		return _views[u].global_position + Vector3(0, 1.0, 0)
	return _player_base.global_position + Vector3(u.pos, 2.0, 0)


func _on_shot_added(p: Dictionary) -> void:
	if not projectile_scenes.has(p.kind):
		return
	var node: Node3D = projectile_scenes[p.kind].instantiate()
	_effects.add_child(node)
	var from := _aim_point(p.shooter)
	node.position = from
	_shots[p.id] = {p = p, node = node, from = from, distance = maxf(absf(p.target.pos - p.pos), 0.01)}


func _on_shot_removed(p: Dictionary) -> void:
	if p.kind == "banana" and p.target.side != p.side:  # a fruit turned mid-flight is passed by
		_play_effect("banana_hit", _aim_point(p.target))
	if _shots.has(p.id):
		_shots[p.id].node.queue_free()
		_shots.erase(p.id)


## Battle moves each shot along the lane; this draws it from the shooter to the target on an arc.
func _move_shots() -> void:
	for s in _shots.values():
		var p: Dictionary = s.p
		var to := _aim_point(p.target)
		var progress := clampf(1.0 - absf(p.target.pos - p.pos) / s.distance, 0.0, 1.0)
		var at: Vector3 = s.from.lerp(to, progress)
		at.x = _player_base.global_position.x + p.pos
		at.y += sin(progress * PI) * arrow_arc * s.distance
		if not at.is_equal_approx(s.node.position):
			s.node.look_at_from_position(s.node.position, at)  # point along the flight
		s.node.position = at


# --- Unit menu ----------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if battle == null:
		return
	if event is InputEventMouse:
		_pointer = event.position
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if _targeting != "":
				_cast_on_targets()
			else:
				_open_menu(_unit_at(event.position))
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if not event.pressed:
				_press_at = -1.0
			elif _targeting != "":
				_pick_target(event.position)
			else:
				close_menu()
				_press_at = Time.get_ticks_msec() / 1000.0
				_press_pos = event.position
	elif event is InputEventMouseMotion and _press_at >= 0.0 and event.position.distance_to(_press_pos) > pick_radius * 0.5:
		_press_at = -1.0  # a drag, not a long press
	elif event.is_action_pressed("ui_cancel"):
		if _targeting != "":
			_stop_targeting()
		else:
			close_menu()


## Highlights what a click would pick; nothing while the pointer is on a button or panel.
func _update_hover() -> void:
	var u: Unit = null
	if get_viewport().gui_get_hovered_control() == null and battle.winner < 0:
		u = _unit_at(_pointer)
	if u == _hovered:
		return
	if _hovered != null and _views.has(_hovered):
		_views[_hovered].set_highlight(false)
	_hovered = u
	if u != null:
		_views[u].set_highlight(true)


## The living unit (not wall or tower) drawn nearest a screen point, within pick_radius, or null.
## Only units a click can act on: yours (both sides with the computer off), or enemies while targeting.
func _unit_at(screen: Vector2) -> Unit:
	var cam := get_viewport().get_camera_3d()
	var best: Unit = null
	var best_d := pick_radius
	for u in _views:
		if not u.alive or u.is_structure:
			continue
		if (u.side == _target_caster.side) if _targeting != "" else not _controls(u):
			continue
		var world: Vector3 = _views[u].global_position + Vector3(0, 0.8, 0)
		if cam.is_position_behind(world):
			continue
		var d := cam.unproject_position(world).distance_to(screen)
		if d < best_d:
			best_d = d
			best = u
	return best


func _controls(u: Unit) -> bool:
	return u.side == 0 or not enemy_ai


func _open_menu(u: Unit) -> void:
	if u == null or not _controls(u) or battle.winner >= 0:
		return
	_menu_unit = u
	%MenuTitle.text = battle.bal.units[u.type].name + (" (clone)" if u.is_clone else "")
	%AbilityMenu.show()
	_update_menu()


## Called by the menu's Close button, a click elsewhere, or Esc.
func close_menu() -> void:
	_menu_unit = null
	%AbilityMenu.hide()


## Keeps the open menu beside its unit and its lines current; closes it when the unit is gone.
func _update_menu() -> void:
	if _menu_unit == null:
		return
	if not _menu_unit.alive or not _controls(_menu_unit) or not _views.has(_menu_unit) or battle.winner >= 0:
		close_menu()
		return
	for b in %AbilityMenu.get_node("List").get_children():
		if b.has_method("refresh"):
			b.refresh(battle, _menu_unit)
	var menu: Control = %AbilityMenu
	menu.reset_size()  # shrink to the lines this unit shows
	var cam := get_viewport().get_camera_3d()
	var at := cam.unproject_position(_views[_menu_unit].global_position + Vector3(0, 1.0, 0)) + menu_offset
	var screen := get_viewport().get_visible_rect().size
	menu.position = at.clamp(Vector2.ZERO, screen - menu.size)


## Called by the menu's ability buttons with an abilities.csv id, or "upgrade".
func use_menu(ability_id: String) -> void:
	var u := _menu_unit
	if u == null:
		return
	var why := ""
	if ability_id == "upgrade":
		why = battle.upgrade(u.side, u.type)
	else:
		why = battle.use_ability(u, ability_id)
		if why == "Pick an enemy unit in range":  # ready to cast: the player picks who
			_targeting = ability_id
			_target_caster = u
			_targets.clear()
			close_menu()
			_update_target_bar()
			return
	if why != "":
		_show_message(why)


func _pick_target(screen: Vector2) -> void:
	var t := _unit_at(screen)
	if t == null or t.side == _target_caster.side or t in _targets:
		return
	if absf(t.pos - _target_caster.pos) > battle.range_of(_target_caster):
		_show_message("Too far from the %s" % battle.bal.units[_target_caster.type].name)
		return
	_targets.append(t)
	if _targets.size() >= int(battle.bal.abilities[_targeting].amount):
		_cast_on_targets()
	else:
		_update_target_bar()


func _cast_on_targets() -> void:
	if not _targets.is_empty():
		var why := battle.use_ability(_target_caster, _targeting, _targets)
		if why != "":
			_show_message(why)
	_stop_targeting()


func _stop_targeting() -> void:
	_targeting = ""
	_targets.clear()
	%TargetBar.hide()


func _update_target_bar() -> void:
	var a: Dictionary = battle.bal.abilities[_targeting]
	%TargetBar.text = "%s: click up to %d enemies near the %s (%d picked)\nRight click to cast now, Esc to cancel" % [
		a.name, int(a.amount), battle.bal.units[_target_caster.type].name, _targets.size()]
	%TargetBar.show()


# --- Home, profile and leaderboard ------------------------------------------------

## Called by the home page's Profile button.
func show_profile() -> void:
	%StartScreen.hide()
	%ProfilePage.open(_profile)


## Called by the home page's Leaderboard button.
func show_leaderboard() -> void:
	%StartScreen.hide()
	%LeaderboardPage.open(_profile)


## Called by the Back buttons.
func show_home() -> void:
	%ProfilePage.hide()
	%LeaderboardPage.hide()
	%StartScreen.show()


## Saves a decided match. Not with the computer off, nor with the start screen off (test tools).
func _record_match(is_win: bool, level: int) -> void:
	if enemy_ai and show_start_screen:
		_profile.record_match(is_win, level, _match.time, _match.trained, _match.defeated,
			Time.get_date_string_from_system())
		_profile.save()


# --- Match flow -------------------------------------------------------------------

## Called by the start screen's Play button.
func start_match() -> void:
	%StartScreen.hide()
	_playing = true


## Called by the between-rounds screen: a fresh battle with the round tally kept, skipping the start screen.
func next_round() -> void:
	_skip_start_once = true
	get_tree().reload_current_scene()


## Called by the end screen: a new match at 0-0, skipping the start screen.
func play_again() -> void:
	_reset_match()
	next_round()


## Called by the end screen: back to the start screen, with the round tally cleared.
func main_menu() -> void:
	_reset_match()
	get_tree().reload_current_scene()


func _reset_match() -> void:
	_rounds_won.fill(0)
	_match = {time = 0.0, trained = 0, defeated = 0}


func _on_side_lost(side: int) -> void:
	_stop_targeting()
	close_menu()
	var round_winner := 1 - side
	_rounds_won[round_winner] += 1
	_show_score()
	var decided := _rounds_won[round_winner] >= ROUNDS_TO_WIN
	if decided:
		# deferred: a blast that fells the castle is still killing fruits; _level is read now
		_record_match.call_deferred(round_winner == 0, _level)
		if round_winner == 0:  # the next match is one level up; the last level repeats
			_level = mini(_level + 1, battle.bal.levels.size())
		%ResultLabel.text = "You win!" if side == 1 else "Defeat"
	else:
		%ResultLabel.text = "You win the round!" if side == 1 else "Enemy wins the round"
	%ResultDetail.text = "The enemy castle has fallen." if side == 1 else "Your castle has fallen."
	%NextRoundButton.visible = not decided
	%PlayAgainButton.visible = decided
	%MenuButton.visible = decided
	get_tree().create_timer(end_screen_delay).timeout.connect(%EndScreen.show)


## Writes the rounds won by each side to the HUD and to the between-rounds / end screen.
func _show_score() -> void:
	var text := "You %d – %d Enemy" % _rounds_won
	%Score.text = text
	%EndScore.text = text


func _show_message(text: String, seconds := 2.0) -> void:
	%Message.text = text
	%Message.show()
	if seconds > 0.0:
		%MessageTimer.start(seconds)
