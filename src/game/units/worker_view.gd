extends "res://src/game/units/lane_unit_view.gd"
## Worker: everything a lane unit shows, plus gold in the backpack that fills with each dig.

var digs_per_trip := 1  ## from config.csv, set by the arena

@onready var _gold: MeshInstance3D = $Pivot/Model/RIG_CH4/Skeleton3D/BagAttachment/Gold


func _process(delta: float) -> void:
	super(delta)
	if unit == null:
		return
	# gold shows from the first dig, grows with each dig, and is gone once emptied at the base
	_gold.visible = unit.bag > 0 and unit.alive
	_gold.scale = Vector3.ONE * lerpf(0.5, 1.0, clampf(float(unit.digs) / digs_per_trip, 0.0, 1.0))
