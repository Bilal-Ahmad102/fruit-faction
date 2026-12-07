extends Node3D
## Bomber pop (design/game-brief.md, MVP feature 19): an Effekseer burst sized to the blast, freed when done.
## explosion.tscn stays as the base of the other ability effects.

@export var effect_radius := 5.8  ## radius of the effect at scale 1, in world units

var radius := 1.0  ## blast radius, set by the arena before adding

@onready var _emitter: Node3D = $Emitter


func _ready() -> void:
	scale = Vector3.ONE * radius / effect_radius
	_emitter.finished.connect(queue_free)
	_emitter.play()
