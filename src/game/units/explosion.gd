extends Node3D
## Bomber pop: a flash that grows to the blast radius and fades, plus a spray of juice drops.
## Its look is set in explosion.tscn. The arena sets `radius` before adding it, so the flash
## covers exactly the area the explosion hit.

@export var flash_time := 0.35  ## seconds for the flash to grow and fade

var radius := 1.0

@onready var _flash: MeshInstance3D = $Flash
@onready var _juice: CPUParticles3D = $Juice


func _ready() -> void:
	_juice.emitting = true
	var mat: StandardMaterial3D = _flash.get_surface_override_material(0).duplicate()  # fade this one only
	_flash.set_surface_override_material(0, mat)
	_flash.scale = Vector3.ONE * radius * 0.4  # the sphere mesh is 1 across, so scale 2 * radius covers the blast
	var tw := create_tween().set_parallel()
	tw.tween_property(_flash, "scale", Vector3.ONE * radius * 2.0, flash_time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(mat, "albedo_color:a", 0.0, flash_time * 0.7).set_delay(flash_time * 0.3)
	get_tree().create_timer(_juice.lifetime + 0.3).timeout.connect(queue_free)
