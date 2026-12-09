extends Button
## One line of the unit menu: an ability (an abilities.csv id) or "upgrade". The arena shows it only
## for units that have it and calls refresh() every frame while the menu is open.
## The owning scene's root must have `use_menu(ability_id)`, like test_areana.gd.

@export var ability_id := "upgrade"

var _icon := AbilityIcon.new()


func _ready() -> void:
	# The blank texture only reserves room at the left of the text; the drawn icon sits on top of it.
	var gap := Image.create_empty(int(AbilityIcon.SIZE), int(AbilityIcon.SIZE), false, Image.FORMAT_RGBA8)  # transparent
	icon = ImageTexture.create_from_image(gap)
	_icon.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_icon.offset_left = GameTheme.MARGIN_X
	_icon.offset_right = GameTheme.MARGIN_X + AbilityIcon.SIZE
	_icon.offset_top = -AbilityIcon.SIZE / 2.0
	_icon.offset_bottom = AbilityIcon.SIZE / 2.0
	add_child(_icon)


func _pressed() -> void:
	owner.use_menu(ability_id)


## Shows this line for unit u, or hides it when u does not have this ability.
func refresh(b: Battle, u: Unit) -> void:
	if ability_id == "upgrade":
		visible = true
		var lv := b.level(u)
		disabled = lv >= b.bal.cfg.upgrade_max_level
		text = "Upgrade all %s  Lv %d" % [b.bal.units[u.type].name, lv] + \
			("  (max)" if disabled else "  (%d gold)" % b.upgrade_cost(u.side, u.type))
		_icon.kind = "upgrade"
		_icon.sweep = 0.0
		return
	visible = ability_id in b.bal.units[u.type].abilities and not b.bal.abilities[ability_id].kind.begins_with("passive")
	if not visible:
		return
	var a: Dictionary = b.bal.abilities[ability_id]
	var cd: float = u.cooldowns.get(ability_id, 0.0)
	_icon.kind = a.kind
	_icon.sweep = cd / maxf(float(a.cooldown), 0.001)
	text = a.name
	if a.kind == "build":
		text += "  (%d gold)" % b.bal.structures[a.structure[0]].cost
	if u.buffs.has(ability_id):
		text += "  active %ds" % ceili(u.buffs[ability_id])
	elif cd > 0.0:
		text += "  ready in %ds" % ceili(cd)
	var used: bool = a.kind == "clone" and (u.has_cloned or u.is_clone)
	if used:
		text += "  (used)"
	disabled = cd > 0.0 or used or (a.kind == "build" and u.state == "build")
