extends Label3D
## Floating damage number: rises, fades, then frees itself. Its look is set in damage_number.tscn.

@export var rise := 1.0      ## world units it floats up
@export var duration := 0.8  ## seconds on screen


func _ready() -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "position:y", position.y + rise, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(self, "modulate:a", 0.0, duration * 0.6).set_delay(duration * 0.4)
	tw.tween_property(self, "outline_modulate:a", 0.0, duration * 0.6).set_delay(duration * 0.4)
	tw.chain().tween_callback(queue_free)
