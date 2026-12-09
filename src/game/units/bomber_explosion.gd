extends Node3D
## Bomber pop (design/game-brief.md, MVP feature 19): flash, shockwave, juice, peel and camera shake on
## the pop frame, with an Effekseer burst on top. Sizes follow `radius`; the look is set in the .tscn.
## explosion.tscn stays as the base of the other ability effects.

@export var effect_radius := 5.8   ## radius of the Effekseer burst at scale 1, in world units
@export var burst_size := 1.35     ## burst width compared with the blast radius
@export var windup_skip_speed := 7.0  ## the sample builds up slowly: it is fast-forwarded this much...
@export var windup_skip_time := 0.06  ## ...for this many seconds, so it lands on the pop
@export var flash_time := 0.28
@export var wave_time := 0.4       ## seconds for the ground ring to reach the blast edge
@export var shake_strength := 0.45  ## camera offset at the pop, in world units
@export var shake_time := 0.4
@export var lifetime := 2.2        ## everything has faded by now

static var shake_enabled := true  ## the screen-shake switch on the start screen; static so it survives reloads

var radius := 1.0  ## blast radius, set by the arena before adding

@onready var _emitter: Node3D = $Emitter
@onready var _flash: MeshInstance3D = $Flash
@onready var _wave: MeshInstance3D = $Wave


func _ready() -> void:
	_emitter.scale = Vector3.ONE * radius * burst_size / effect_radius
	_emitter.speed = windup_skip_speed
	_emitter.play()
	for p: CPUParticles3D in [$Juice, $Peel]:
		p.emitting = true
	_burst(_flash, radius * 0.5, radius * 1.5, flash_time)  # the sphere mesh is 1 across
	_burst(_wave, radius * 0.2, radius, wave_time)          # the ring mesh has radius 1
	var tw := create_tween()
	tw.tween_interval(windup_skip_time)
	tw.tween_callback(func(): _emitter.speed = 1.0)
	_shake()
	get_tree().create_timer(lifetime).timeout.connect(queue_free)


## Grows a mesh from one scale to another while it fades out.
func _burst(mesh: MeshInstance3D, from: float, to: float, time: float) -> void:
	var mat: StandardMaterial3D = mesh.get_surface_override_material(0).duplicate()  # fade this one only
	mesh.set_surface_override_material(0, mat)
	mesh.scale = Vector3.ONE * from
	var tw := create_tween().set_parallel()
	tw.tween_property(mesh, "scale", Vector3.ONE * to, time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(mat, "albedo_color:a", 0.0, time * 0.7).set_delay(time * 0.3)


## Jolts the camera's view (not the camera itself), dying away to rest.
func _shake() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or not shake_enabled:
		return
	var jolt := func(left: float):
		var s := shake_strength * left * left
		cam.h_offset = randf_range(-s, s)
		cam.v_offset = randf_range(-s, s)
	create_tween().tween_method(jolt, 1.0, 0.0, shake_time)
