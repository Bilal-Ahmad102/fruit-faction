extends Button
## Buys one unit for one side. Set `side` and `unit_type` (a units.csv id) in the Inspector.
## The owning scene's root must have `battle` and `buy(side, unit_type)`, like test_areana.gd.
## An optional child Label named TrainTime shows how long one of these takes to train, or when it would be ready if fighters are queued ahead.

@export_enum("You", "Enemy") var side := 0
@export var unit_type := "worker"

const BUTTON_SIZE := Vector2(84, 90)  ## px; portrait on top, name and price under it
const COMPACT_MARGIN := 4             ## px, content padding
const PORTRAIT_SIZE := 40             ## px, icon_max_width


func _ready() -> void:
	var path := "res://src/ui/avatars/%s.png" % unit_type  # avatars are named by their units.csv id
	if ResourceLoader.exists(path):
		icon = load(path)
	expand_icon = true
	vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_theme_constant_override("icon_max_width", PORTRAIT_SIZE)
	add_theme_constant_override("h_separation", 0)
	for state in GameTheme.BUTTON_FACES:  # tighter padding than the theme's, so a long name still fits
		add_theme_stylebox_override(state, GameTheme.box(GameTheme.BUTTON_FACES[state], GameTheme.WOOD_EDGE if state != "focus" else Color(0, 0, 0, 0), COMPACT_MARGIN, COMPACT_MARGIN))
	custom_minimum_size = custom_minimum_size.max(BUTTON_SIZE)


func _pressed() -> void:
	owner.buy(side, unit_type)


func _process(_delta: float) -> void:
	var b: Battle = owner.battle
	if b == null or not b.bal.units.has(unit_type):
		return
	var queued: int = b.queues[side].filter(func(q): return q.type == unit_type).size()
	text = "%s\n%d%s" % [b.bal.units[unit_type].name, b.bal.units[unit_type].cost, "  (+%d)" % queued if queued else ""]
	var train_label := get_node_or_null("TrainTime") as Label
	if train_label:
		var secs: float = b.bal.units[unit_type].train_time
		if b.bal.units[unit_type].role != "worker":  # fighters train one at a time: add the ones ahead
			for q in b.queues[side]:
				if b.bal.units[q.type].role != "worker":
					secs += q.left
			if secs > b.bal.units[unit_type].train_time:
				train_label.text = "Ready %ds" % ceili(secs)
				return
		train_label.text = ("Train %ds" % secs) if is_equal_approx(secs, roundf(secs)) else ("Train %.1fs" % secs)
