extends "res://src/game/units/lane_unit_view.gd"
## Worker: everything a lane unit shows, plus the gold bag. While digging the bag sits on the ground
## (GroundBag) and fills with each dig; the worker carries it home on his back and empties it there.

var digs_per_trip := 1  ## from config.csv, set by the arena

@onready var _back_bag: MeshInstance3D = $Pivot/Model/RIG_CH4/Skeleton3D/Bag
@onready var _back_gold: MeshInstance3D = $Pivot/BagAttachment/Gold
@onready var _ground_bag: Node3D = $Pivot/GroundBag
@onready var _ground_gold: MeshInstance3D = $Pivot/GroundBag/Gold


func _ready() -> void:
	super()
	$Pivot/GroundBag/BagMesh.mesh = _back_bag.mesh  # same bag model, drawn unskinned on the ground


func _process(delta: float) -> void:
	super(delta)
	if unit == null:
		return
	var on_ground := unit.state == "dig" and unit.alive
	_back_bag.visible = not on_ground
	_ground_bag.visible = on_ground
	# gold shows from the first dig, grows with each dig, and is gone once emptied at the base
	var gold_scale := Vector3.ONE * lerpf(0.5, 1.0, clampf(float(unit.digs) / digs_per_trip, 0.0, 1.0))
	_back_gold.visible = unit.bag > 0 and unit.alive and not on_ground
	_ground_gold.visible = unit.bag > 0
	_back_gold.scale = gold_scale
	_ground_gold.scale = gold_scale
