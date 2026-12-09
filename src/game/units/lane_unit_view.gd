extends Node3D
## Draws one Battle Unit on the lane: position, facing, team ring, health bar, animation, squish on death.
## Each unit scene (worker.tscn, twin_blader.tscn) lays out the nodes; this script only reads Unit state.

const SPREAD := 2.0  ## world units of sideways crowd spread; visual only, never changes range

## World units one move-animation cycle covers. Feet skating forward: lower it. Legs churning in place: raise it.
@export var stride := 1.2
## Fastest the move animation may play (x normal speed); 0 = no limit. For a unit whose walk was
## animated much slower than it moves: past this the legs blur, so a little foot slide reads better.
@export var max_move_anim_speed := 0.0
@export var shake_strength := 0.08  ## world units the model jolts when hit
@export var shake_time := 0.15      ## seconds a hit shake lasts

## Overlay alpha: how strongly the model takes its team colour. Model stays recognisable, side shows on a phone.
const TINT := 0.45
const HOVER := Color(1, 1, 1, 0.4)  ## overlay on the fruit under the pointer
const FLASH := Color(1, 1, 1, 0.85)  ## overlay for a hit flash
const HOVER_RING := 1.4             ## how much its ring grows
static var _mats := {}  ## shared by every unit: "kind:colour" -> material

var unit: Unit
var team_colors: Array = []  ## [you, enemy] Colors from config.csv, set by the arena (story 009)
var row: Dictionary       ## the unit's units.csv row, set by the arena
var lane_origin: Vector3  ## world position of lane 0 (the player's base), set by the arena
var action_time := 1.0    ## seconds one attack (or dig) takes; the action animation is fitted to it (0 = as animated)

@onready var pivot: Node3D = $Pivot
@onready var anim: AnimationPlayer = $Pivot/Model/AnimationPlayer
@onready var _player_ring: Node3D = $PlayerRing
@onready var _enemy_ring: Node3D = $EnemyRing
@onready var _bar: Node3D = $HealthBar
@onready var _player_fill: Node3D = $HealthBar/PlayerFill
@onready var _enemy_fill: Node3D = $HealthBar/EnemyFill
var _last_pos := NAN
var _dying := false
var _shake_left := 0.0
var _flash_left := 0.0
var _highlighted := false
var _exploding := false  ## was mid-fuse when last alive: dies by bursting, not squishing


func _ready() -> void:
	if unit == null:  # scene opened or run on its own in the editor
		return
	if team_colors.size() == 2:
		_apply_team_colors()
	if anim.has_animation(row.anim_move):
		anim.get_animation(row.anim_move).loop_mode = Animation.LOOP_LINEAR
	if anim.has_animation(row.anim_attack):
		# fighters play one attack per swing (play_attack); workers loop their dig, healers their healing
		var loops: bool = row.role in ["worker", "healer"]
		anim.get_animation(row.anim_attack).loop_mode = Animation.LOOP_LINEAR if loops else Animation.LOOP_NONE


## Sideways place of a unit in the crowd (world Z).
static func row_offset(u: Unit) -> float:
	return (float(u.id * 37 % 7) / 6.0 - 0.5) * SPREAD


## Spawn-time only: ring and bar in the side's config colour, plus a see-through tint on enemy models.
## Your own fruits keep their natural colours.
func _apply_team_colors() -> void:
	var c: Color = team_colors[unit.side]
	_player_ring.set_surface_override_material(0, _mat("ring", team_colors[0]))
	_enemy_ring.set_surface_override_material(0, _mat("ring", team_colors[1]))
	_player_fill.set_surface_override_material(0, _mat("bar", team_colors[0]))
	_enemy_fill.set_surface_override_material(0, _mat("bar", team_colors[1]))
	for mi in pivot.find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = _mat("tint", c) if unit.side == 1 else null


## Brightens the model and widens the ring while the pointer is on this fruit.
func set_highlight(on: bool) -> void:
	for ring in [_player_ring, _enemy_ring]:
		ring.scale *= HOVER_RING if on else 1.0 / HOVER_RING
	_highlighted = on
	if _flash_left > 0.0:
		return  # the flash ends by restoring the right overlay
	if not on and team_colors.size() == 2:
		_apply_team_colors()
		return
	for mi in pivot.find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = _mat("hover", HOVER) if on else null


func _mat(kind: String, c: Color) -> StandardMaterial3D:
	var key := "%s:%s" % [kind, c.to_html()]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if kind == "bar":
			m.no_depth_test = true
			m.render_priority = 2
		elif kind == "tint" or kind == "hover" or kind == "flash":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color.a = TINT if kind == "tint" else c.a
		_mats[key] = m
	return _mats[key]


## Flashes the whole model white for `time` seconds, then puts back the hover or enemy-tint overlay.
func flash(time: float) -> void:
	_flash_left = time
	_set_overlay(_mat("flash", FLASH))


func _set_overlay(m: Material) -> void:
	for mi in pivot.find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = m


func _process(delta: float) -> void:
	if unit == null:
		return
	_shake_left -= delta
	if _flash_left > 0.0:
		_flash_left -= delta
		if _flash_left <= 0.0:
			_set_overlay(_mat("hover", HOVER) if _highlighted else _mat("tint", team_colors[1]) if unit.side == 1 and team_colors.size() == 2 else null)
	pivot.position = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * shake_strength if _shake_left > 0.0 else Vector3.ZERO
	position = lane_origin + Vector3(unit.pos, 0.0, row_offset(unit))
	var yours := unit.side == 0
	_player_ring.visible = yours
	_enemy_ring.visible = not yours
	_player_fill.visible = yours
	_enemy_fill.visible = not yours
	var cam := get_viewport().get_camera_3d()
	if cam:
		_bar.global_basis = cam.global_basis
	_bar.visible = not _dying and unit.hp < unit.max_hp  # story 016: no bar at full health
	_player_fill.scale.x = maxf(unit.hp / unit.max_hp, 0.001)
	_enemy_fill.scale.x = _player_fill.scale.x
	if not unit.alive:
		_die()
		return
	_exploding = unit.state == "explode"
	if not is_nan(_last_pos) and not is_equal_approx(unit.pos, _last_pos):
		pivot.rotation.y = 0.0 if unit.pos > _last_pos else PI  # models face +X at rest
	elif unit.state in ["attack", "explode"]:
		pivot.rotation.y = 0.0 if yours else PI  # stand facing the enemy while fighting
	_last_pos = unit.pos
	_animate()


## Starts the attack animation from the top, fitted to one attack interval, so the blows on screen
## land when Battle deals the damage (units.csv hit_times). The arena calls it on Battle.attacked.
func play_attack() -> void:
	if unit == null or not anim.has_animation(row.anim_attack):
		return
	anim.play(row.anim_attack, 0.05)
	anim.seek(0.0, true)
	anim.speed_scale = anim.get_animation(row.anim_attack).length / action_time


## Jolts the model for shake_time. The arena calls it when this unit takes damage.
func shake() -> void:
	_shake_left = shake_time


## Where floating damage numbers start: just above the health bar.
func number_anchor() -> Vector3:
	return _bar.global_position + Vector3(0, 0.25, 0)


func _animate() -> void:
	if unit.state == "attack":
		if anim.current_animation != row.anim_attack:
			anim.pause()  # between entering the fight and the first swing
		return  # play_attack() starts each swing
	var name := ""
	match unit.state:
		"march", "to_mine", "to_base":
			name = row.anim_move
		"attack", "dig", "build", "explode", "hold":
			name = row.anim_attack
	if not anim.has_animation(name):
		if anim.assigned_animation == "" and anim.has_animation(row.anim_move):
			anim.play(row.anim_move)  # stand in the walk's first frame, never the T-shaped rest pose
			anim.seek(0.0, true)
		anim.pause()
		return
	if anim.current_animation != name or not anim.is_playing():
		anim.play(name, 0.15)
	var length := anim.get_animation(name).length
	# one action animation per attack or dig; move cycles keep pace with the walking speed
	if name == row.anim_attack:
		anim.speed_scale = length / action_time if action_time > 0.0 else 1.0  # 0 = play as animated
	else:
		var walk: float = row.move_speed * length / stride
		anim.speed_scale = minf(walk, max_move_anim_speed) if max_move_anim_speed > 0.0 else walk


## Pop and squish, never an injury (design rule 4). There are no death animations yet.
func _die() -> void:
	if _dying:
		return
	_dying = true
	_bar.visible = false
	if _exploding and anim.is_playing():
		# the burst is in the animation: let it play out, then the pieces vanish
		var left := (anim.current_animation_length - anim.current_animation_position) / maxf(anim.speed_scale, 0.001)
		create_tween().tween_property(pivot, "scale", Vector3.ZERO, 0.15).set_delay(left)
		return
	anim.pause()
	var t: float = row.death_time
	var tw := create_tween()
	tw.tween_property(pivot, "scale", Vector3(1.35, 0.25, 1.35), t * 0.35)
	tw.tween_property(pivot, "scale", Vector3(1.6, 0.05, 1.6), t * 0.35)
	tw.tween_property(pivot, "scale", Vector3.ZERO, t * 0.25)
