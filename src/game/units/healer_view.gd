extends "res://src/game/units/lane_unit_view.gd"
## Healer: everything a lane unit shows, plus its heal area (HealAura) while it is healing.

@export var aura_linger := 0.4  ## seconds the heal area stays visible after the last heal

var aura_radius := 1.0  ## the heal ability's range from abilities.csv, set by the arena
var _aura_left := 0.0

@onready var _aura: MeshInstance3D = $HealAura


## The arena calls this whenever this healer restores someone's health.
func show_aura() -> void:
	_aura_left = aura_linger


func _process(delta: float) -> void:
	super(delta)
	if unit == null:
		return
	_aura_left -= delta
	_aura.visible = _aura_left > 0.0 and unit.alive
	_aura.scale = Vector3(aura_radius, 1.0, aura_radius)  # disc mesh is radius 1: covers exactly the heal range
