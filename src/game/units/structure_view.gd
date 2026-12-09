extends Node3D
## Draws a wall or tower from Battle: position, team colour, health bar, sinks into the ground when destroyed.
## wall.tscn and tower.tscn lay out the nodes; this script only reads Unit state.

@export var shake_strength := 0.05  ## world units it jolts when hit
@export var shake_time := 0.15
@export var sink_time := 0.5        ## seconds it takes to sink away when destroyed

var unit: Unit
var row: Dictionary       ## the structures.csv row, set by the arena
var lane_origin: Vector3  ## world position of lane 0, set by the arena

@onready var _body: Node3D = $Body
@onready var _bar: Node3D = $HealthBar
var _shake_left := 0.0
var _sinking := false


func _process(delta: float) -> void:
	if unit == null:
		return
	position = lane_origin + Vector3(unit.pos, 0.0, 0.0)
	var yours := unit.side == 0
	for n in [$Body/PlayerMark, $HealthBar/PlayerFill]:
		n.visible = yours
	for n in [$Body/EnemyMark, $HealthBar/EnemyFill]:
		n.visible = not yours
	_bar.visible = not _sinking and unit.hp < unit.max_hp  # story 016: no bar at full health
	$HealthBar/PlayerFill.scale.x = maxf(unit.hp / unit.max_hp, 0.001)
	$HealthBar/EnemyFill.scale.x = $HealthBar/PlayerFill.scale.x
	var cam := get_viewport().get_camera_3d()
	if cam:
		_bar.global_basis = cam.global_basis
	_shake_left -= delta
	_body.position = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * shake_strength if _shake_left > 0.0 else Vector3.ZERO
	if not unit.alive and not _sinking:
		_sinking = true
		_bar.visible = false
		create_tween().tween_property(_body, "scale:y", 0.0, sink_time)


## Jolts it for shake_time. The arena calls it when this takes damage.
func shake() -> void:
	_shake_left = shake_time


## Where floating damage numbers start: just above the health bar.
func number_anchor() -> Vector3:
	return _bar.global_position + Vector3(0, 0.25, 0)


## Towers have no attack animation; the arena may still call this.
func play_attack() -> void:
	pass
