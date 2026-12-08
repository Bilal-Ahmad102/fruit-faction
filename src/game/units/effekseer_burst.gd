extends Node3D
## One-shot Effekseer ability effect (design/game-brief.md, MVP feature 20). The look and timing are
## set in each .tscn; the node frees itself after `lifetime`. Sources: Assets/vfx/SOURCE.md.

@export var effect_radius := 5.0   ## radius of the Effekseer effect at scale 1, in world units
@export var size := 1.0            ## width compared with `radius`
@export var skip_speed := 1.0      ## samples build up slowly: fast-forwarded this much...
@export var skip_time := 0.0       ## ...for this many seconds
@export var play_speed := 1.0      ## speed after the skip
@export var lifetime := 2.0        ## seconds until the node is freed

var radius := 1.0  ## area the ability covers, set by the arena before adding

@onready var _emitter: Node3D = $Emitter


func _ready() -> void:
	_emitter.scale = Vector3.ONE * radius * size / effect_radius
	_emitter.speed = skip_speed if skip_time > 0.0 else play_speed
	_emitter.play()
	if skip_time > 0.0:
		create_tween().tween_callback(func(): _emitter.speed = play_speed).set_delay(skip_time)
	get_tree().create_timer(lifetime).timeout.connect(queue_free)
