extends CanvasLayer
## Arena HUD: gold, buy bar, ability menu, mind-control targeting, test panel, data error screen.
## Display only: every button asks `main`, which asks Battle and toasts the reason if refused.
# shortcut: English strings inline, route through tr() when localisation starts

const BIG := 22
const TOUCH := 56            # px: minimum thumb target

var main: Node
var gold_label := Label.new()
var enemy_label := Label.new()
var toast_label := Label.new()
var menu := PanelContainer.new()
var menu_box := VBoxContainer.new()
var menu_unit: Unit
var menu_rows := []          # [Button, kind, id]
var target_bar := PanelContainer.new()
var target_label := Label.new()
var test_panel := PanelContainer.new()
var test_side := 0
var test_box := VBoxContainer.new()
var debug_label := Label.new()
var buy_buttons := {}
var _toast_left := 0.0


func show_errors(errors: PackedStringArray) -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.15, 0.05, 0.05)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var l := Label.new()
	l.text = "The balance data has errors, so the game will not start:\n\n" + "\n".join(errors)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.add_theme_font_size_override("font_size", BIG)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.offset_left = 24
	l.offset_top = 24
	l.offset_right = -24
	add_child(l)


func setup(arena: Node) -> void:
	main = arena
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 140
	top.offset_top = 8
	top.add_theme_constant_override("separation", 32)
	for l in [gold_label, enemy_label]:
		l.add_theme_font_size_override("font_size", BIG + 6 if l == gold_label else BIG - 4)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 6)
		top.add_child(l)
	add_child(top)

	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -TOUCH - 26
	bar.offset_bottom = -8
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	for type in main.bal.units:
		var b := _button("", func(): main.request(main.battle.buy(0, type)))
		b.custom_minimum_size = Vector2(110, TOUCH + 14)
		buy_buttons[type] = b
		bar.add_child(b)
	add_child(bar)

	toast_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast_label.offset_top = 70
	toast_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", BIG)
	toast_label.add_theme_color_override("font_outline_color", Color.BLACK)
	toast_label.add_theme_constant_override("outline_size", 8)
	add_child(toast_label)

	menu.add_child(menu_box)
	menu.visible = false
	add_child(menu)

	var tb := HBoxContainer.new()
	tb.add_theme_constant_override("separation", 12)
	target_label.add_theme_font_size_override("font_size", BIG - 2)
	tb.add_child(target_label)
	tb.add_child(_button("Cast", func(): main.finish_targeting(true)))
	tb.add_child(_button("Cancel", func(): main.finish_targeting(false)))
	target_bar.add_child(tb)
	target_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	target_bar.offset_top = 110
	target_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	target_bar.visible = false
	add_child(target_bar)

	var toggle := _button("Test", func(): test_panel.visible = not test_panel.visible)
	toggle.position = Vector2(8, 8)
	toggle.custom_minimum_size = Vector2(110, TOUCH)
	add_child(toggle)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(300, 460)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(test_box)
	test_panel.add_child(scroll)
	test_panel.position = Vector2(8, 72)
	test_panel.visible = false
	add_child(test_panel)
	_build_test_panel()


func _button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, TOUCH)
	b.add_theme_font_size_override("font_size", BIG - 4)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(on_press)
	return b


func _build_test_panel() -> void:
	for c in test_box.get_children():
		c.queue_free()
	var sides := HBoxContainer.new()
	for s in 2:
		var b := _button(["You", "Enemy"][s], func(): test_side = s; _build_test_panel())
		b.toggle_mode = true
		b.button_pressed = s == test_side
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sides.add_child(b)
	test_box.add_child(sides)
	test_box.add_child(_button("+1,000 gold", func(): main.battle.add_gold(test_side, 1000)))
	for type in main.bal.units:
		var row := HBoxContainer.new()
		var spawn := _button("Spawn " + main.bal.units[type].name, func(): main.request(main.battle.spawn_free(test_side, type)))
		spawn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(spawn)
		row.add_child(_button("Buy", func(): main.request(main.battle.buy(test_side, type))))
		row.add_child(_button("Up", func(): main.request(main.battle.upgrade(test_side, type))))
		test_box.add_child(row)
	debug_label = Label.new()  # the old one was freed with the rest of the panel above
	debug_label.add_theme_font_size_override("font_size", 14)
	debug_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	debug_label.custom_minimum_size.x = 280
	test_box.add_child(debug_label)


func _process(dt: float) -> void:
	if main == null:
		return
	var b: Battle = main.battle
	gold_label.text = "Gold %d   Army %d/%d" % [b.gold[0], b.army_count(0), main.bal.cfg.army_limit]
	enemy_label.text = "Enemy gold %d   army %d" % [b.gold[1], b.army_count(1)]
	for type in buy_buttons:
		var queued: int = b.queues[0].filter(func(q): return q.type == type).size()
		buy_buttons[type].text = "%s\n%d%s" % [main.bal.units[type].name, main.bal.units[type].cost, "  x%d" % queued if queued else ""]
	_toast_left -= dt
	toast_label.visible = _toast_left > 0.0
	if test_panel.visible:
		debug_label.text = "Data %s   placeholders %d\n%s\nqueue you %d / enemy %d\nlevels you %s\nlevels enemy %s" % [
			main.bal.fingerprint, main.bal.placeholders.size(), ", ".join(main.bal.placeholders.slice(0, 12)) + " ...",
			b.queues[0].size(), b.queues[1].size(), b.levels[0], b.levels[1]]
	if main.targeting:
		target_label.text = "Tap an enemy to send the bomber there" if main.targeting.get("send", false) else \
			"Tap up to %d enemies in range (%d picked)" % [
				int(main.bal.abilities[main.targeting.ability].amount), main.targeting.picked.size()]
		if not main.targeting.caster.alive:
			main.finish_targeting(false)
	if menu.visible:
		_update_menu()


func toast(text: String) -> void:
	toast_label.text = text
	_toast_left = 2.0


func show_targeting(on: bool) -> void:
	target_bar.visible = on


# --- Ability menu: opens next to the unit, never below it --------------------------------

func open_menu(u: Unit) -> void:
	menu_unit = u
	menu_rows.clear()
	for c in menu_box.get_children():
		c.queue_free()
	var title := Label.new()
	title.add_theme_font_size_override("font_size", BIG)
	menu_box.add_child(title)
	menu_rows.append([title, "title", ""])
	for id in main.bal.units[u.type].abilities:
		var a: Dictionary = main.bal.abilities[id]
		if a.kind.begins_with("passive"):
			var l := Label.new()
			l.text = "%s (automatic)" % a.name
			menu_box.add_child(l)
			continue
		var btn := _button(a.name, func(): main.request_ability(u, id))
		menu_box.add_child(btn)
		menu_rows.append([btn, "ability", id])
	if u.type == "bomber" and u.alive:
		menu_box.add_child(_button("Send to an enemy", func(): main.start_send(u)))
	var up := _button("", func(): main.request(main.battle.upgrade(u.side, u.type)))
	menu_box.add_child(up)
	menu_rows.append([up, "upgrade", ""])
	menu_box.add_child(_button("Close", close_menu))
	menu.visible = true
	menu.reset_size()
	_update_menu()


func close_menu() -> void:
	menu.visible = false
	menu_unit = null


func _update_menu() -> void:
	var u := menu_unit
	if u == null or not u.alive:
		close_menu()
		return
	var b: Battle = main.battle
	for r in menu_rows:
		match r[1]:
			"title":
				r[0].text = "%s  Lv %d%s" % [main.bal.units[u.type].name, b.level(u), "  (clone)" if u.is_clone else ""]
			"ability":
				var a: Dictionary = main.bal.abilities[r[2]]
				var cd: float = u.cooldowns.get(r[2], 0.0)
				var cost: String = "  %d gold" % main.bal.structures[a.structure[0]].cost if a.kind == "build" else ""
				r[0].text = a.name + cost + ("  %ds" % ceili(cd) if cd > 0.0 else "")
				r[0].disabled = cd > 0.0 or (a.kind == "clone" and (u.has_cloned or u.is_clone))
			"upgrade":
				var lv := b.level(u)
				r[0].text = "Max level" if lv >= main.bal.cfg.upgrade_max_level else "Upgrade to Lv %d  %d gold" % [lv + 1, b.upgrade_cost(u.side, u.type)]
				r[0].disabled = lv >= main.bal.cfg.upgrade_max_level
	var view: Node3D = main.views.get(u)
	if view == null:
		return
	var p: Vector2 = main.cam.unproject_position(view.global_position + Vector3.UP * view.height * 0.6)
	var vp := menu.get_viewport_rect().size
	var x := p.x + 48.0 if p.x + 48.0 + menu.size.x < vp.x else p.x - 48.0 - menu.size.x
	menu.position = Vector2(clampf(x, 4.0, vp.x - menu.size.x - 4.0), clampf(p.y - menu.size.y / 2.0, 4.0, vp.y - menu.size.y - 4.0))
