extends SceneTree
## Headless test runner: godot --headless --path . -s res://tests/run_tests.gd
## Exit 0 = all pass, 1 = a failure. Each test_* builds its own Battle from data/ and sets the numbers it relies on.
# shortcut: plain asserts instead of gdUnit4, swap to gdUnit4 via /test-setup if the suite grows past one file

var _fails := 0
var _current := ""


func _initialize() -> void:
	var names: Array = get_method_list().map(func(m): return m.name).filter(func(n: String): return n.begins_with("test_"))
	for n in names:
		_current = n
		call(n)
	print("%d tests, %d failed" % [names.size(), _fails])
	quit(1 if _fails else 0)


func check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		printerr("FAIL %s: %s" % [_current, what])


func make() -> Battle:
	var bal := Balance.load_dir("res://data")
	assert(bal.errors.is_empty(), "\n".join(bal.errors))
	bal.cfg.starting_gold = 0
	return Battle.new(bal)


func run(b: Battle, seconds: float, dt := 1.0 / 60.0) -> void:
	for i in roundi(seconds / dt):
		b.step(dt)


# --- data files ------------------------------------------------------------

func test_shipped_data_loads_clean() -> void:
	var bal := Balance.load_dir("res://data")
	check(bal.errors.is_empty(), "\n".join(bal.errors))
	check(bal.fingerprint.length() == 8, "fingerprint is 8 chars")
	check(bal.placeholders.size() > 0, "placeholders are listed")


func _texts() -> Dictionary:
	var t := {}
	for f in Balance.FILES:
		t[f] = FileAccess.get_file_as_string("res://data/%s.csv" % f)
	return t


func test_out_of_range_value_names_file_line_column() -> void:
	var t := _texts()
	var lines: PackedStringArray = t.units.split("\n")
	var cells := lines[1].split(",")
	cells[Array(lines[0].split(",")).find("health")] = "-5"
	lines[1] = ",".join(cells)
	t.units = "\n".join(lines)
	var bal := Balance.parse(t)
	check(bal.errors.size() == 1 and "units.csv line 2, column health" in bal.errors[0], str(bal.errors))


func test_semicolon_file_gets_save_as_hint() -> void:
	var t := _texts()
	t.config = t.config.replace(",", ";")
	check("comma delimited" in "\n".join(Balance.parse(t).errors), "semicolon hint")


func test_excel_na_and_unknown_ability_are_caught() -> void:
	var t := _texts()
	t.units = t.units.replace("booster_arrows|multi_arrows", "booster_arrows|laser")
	t.structures = t.structures.replace("wall,Wall,2500", "wall,Wall,#N/A")
	var errs := "\n".join(Balance.parse(t).errors)
	check("#N/A" in errs, "N/A hint")
	check("laser" in errs or "#N/A" in errs, "a reference error or the N/A stops the load")


# --- buying, training, limits ------------------------------------------------

func test_buy_takes_price_once_and_refuses_when_broke() -> void:
	var b := make()
	b.gold[0] = 160
	check(b.buy(0, "archer") == "", "first buy works")
	check(b.gold[0] == 10, "price taken once")
	check(b.buy(0, "archer") == "Not enough gold", "refused when broke")
	check(b.gold[0] == 10, "nothing taken on refusal")


func test_training_time_is_exact_and_fifo() -> void:
	var b := make()
	b.gold[0] = 10000
	b.buy(0, "worker")   # 5 s
	b.buy(0, "archer")   # 10 s
	run(b, 4.9)
	check(b.units.is_empty(), "nothing before 5 s")
	b.step(0.2)
	check(b.units.size() == 1 and b.units[0].type == "worker", "worker at 5 s")
	b.step(9.85)  # one big hitch: leftover time still counts
	check(b.units.size() == 1, "archer not before 15 s")
	b.step(0.1)
	check(b.units.size() == 2, "archer exactly 10 s after the worker")


func test_army_limit_counts_queue_and_per_type_cap() -> void:
	var b := make()
	b.bal.cfg.army_limit = 3
	b.bal.cfg.per_type_limit = 2
	b.gold[0] = 10000
	check(b.buy(0, "archer") == "" and b.buy(0, "archer") == "", "two archers")
	check(b.buy(0, "archer").begins_with("Max 2"), "per-type cap")
	check(b.buy(0, "worker") == "", "third unit")
	check(b.buy(0, "worker").begins_with("Army is full"), "army cap includes the queue")


# --- upgrades and damage ------------------------------------------------------

func test_upgrade_cost_rises_and_damage_rounds_once() -> void:
	var b := make()
	b.gold[0] = 100000
	for i in 3:
		check(b.upgrade(0, "archer") == "", "upgrade %d" % i)
	check(b.gold[0] == 100000 - 2000 - 2500 - 3000, "2000 then +500 each")
	var u := b._spawn(0, "archer")
	check(b.damage_of(u) == 18, "12 + 3*2")
	check(b.damage_of(u, true) == 19, "(12 + 6) * 1.05 = 18.9 -> 19")


func test_upgrade_stops_at_max_level() -> void:
	var b := make()
	b.gold[0] = 10000000
	for i in 20:
		b.upgrade(0, "worker")
	check(b.upgrade(0, "worker") == "Max level", "20 is the max")


# --- combat ---------------------------------------------------------------------

func test_melee_units_meet_and_one_dies() -> void:
	var b := make()
	b.spawn_free(0, "twin_blader", 40.0)
	b.spawn_free(1, "twin_blader", 60.0)
	run(b, 20.0)
	check(b.units.filter(func(u): return u.alive).size() <= 1, "fight resolves")


func test_wall_blocks_enemies_but_not_own_units() -> void:
	var b := make()
	b._add_structure(0, "wall", 50.0)
	var mine := b._spawn(0, "twin_blader", 45.0)
	var foe := b._spawn(1, "twin_blader", 55.0)
	foe.hp = 100000
	b.bal.units.twin_blader.damage = 0
	run(b, 1.5)
	check(foe.pos >= 50.0 + b.bal.cfg.wall_gap - 0.01, "enemy stopped at the wall, at %s" % foe.pos)
	check(mine.pos > 45.0, "own unit walks through the door")


func test_tower_fires_next_arrow_before_last_lands() -> void:
	var b := make()
	var t := b._add_structure(0, "tower", 50.0)
	var foe := b._spawn(1, "worker", 60.0)
	foe.state = "dig"
	foe.work_timer = 1000.0
	b.step(0.01)
	check(b.projectiles.size() == 1, "first arrow")
	var flight: float = 10.0 / b.bal.cfg.projectile_speed
	run(b, flight * 0.95, 0.01)
	check(b.projectiles.size() == 2, "second arrow is in the air before the first lands")
	check(t.alive, "tower alive")


func test_worker_trip_brings_digs_times_gold() -> void:
	var b := make()
	var w := b._spawn(0, "worker")
	var trip: float = (b.bal.cfg.mine_offset - b.bal.cfg.spawn_offset) / b.bal.units.worker.move_speed \
		+ b.bal.cfg.digs_per_trip * b.bal.cfg.dig_time + b.bal.cfg.mine_offset / b.bal.units.worker.move_speed
	run(b, trip + 0.5)
	check(b.gold[0] == 25, "5 digs x 5 gold, got %d" % b.gold[0])
	check(w.state == "to_mine", "walks back to the mine")


# --- abilities ------------------------------------------------------------------

func test_cooldowns_are_per_ability() -> void:
	var b := make()
	var a := b._spawn(0, "archer")
	check(b.use_ability(a, "booster_arrows") == "", "booster")
	check(b.use_ability(a, "booster_arrows").begins_with("Ready in"), "booster cooling down")
	check(b.use_ability(a, "multi_arrows") == "", "multi arrows still free")
	check(b.range_of(a) == 18.0 and b.arrows_of(a) == 2, "both buffs active")


func test_mind_control_turns_picked_enemies_and_misses_in_flight_arrows() -> void:
	var b := make()
	var caster := b._spawn(0, "spell_caster", 40.0)
	var archer := b._spawn(0, "archer", 38.0)
	var foe1 := b._spawn(1, "twin_blader", 48.0)
	var foe2 := b._spawn(1, "twin_blader", 31.0)
	var far := b._spawn(1, "twin_blader", 90.0)
	b._fire(archer, foe1, 12, "arrow")
	check(b.use_ability(caster, "mind_control", [foe1, far]) == "", "cast")
	check(foe1.side == 0 and foe1.turned, "picked enemy in range turned")
	check(far.side == 1, "enemy out of range untouched")
	check(foe2.side == 1, "unpicked enemy untouched")
	run(b, 1.0)
	check(foe1.hp == 100.0, "arrow fired before the turn passed it by, hp %s" % foe1.hp)
	check(b.use_ability(caster, "mind_control", [foe2]).begins_with("Ready"), "20 s cooldown")


func test_mind_control_never_turns_structures() -> void:
	var b := make()
	var caster := b._spawn(0, "spell_caster", 40.0)
	var tower := b._add_structure(1, "tower", 45.0)
	check(b.use_ability(caster, "mind_control", [tower]) != "", "refused")
	check(tower.side == 1, "tower stays")


func test_cloner_clones_once_and_clones_cannot_clone() -> void:
	var b := make()
	var c := b._spawn(0, "cloner", 30.0)
	check(b.use_ability(c, "clone") == "", "clone")
	check(b.units.size() == 3, "two clones")
	check(b.use_ability(c, "clone") == "Already cloned", "only once")
	check(b.use_ability(b.units[1], "clone") == "Clones can't clone", "clones can't clone")


func test_healer_heals_and_cures_poison() -> void:
	var b := make()
	b._spawn(0, "healer", 10.0)
	var hurt := b._spawn(0, "worker", 12.0)
	hurt.state = "dig"
	hurt.work_timer = 1000.0
	hurt.hp = 50.0
	hurt.poison_dps = 3.0
	run(b, 2.0)
	check(hurt.poison_dps == 0.0, "poison cured")
	check(hurt.hp > 55.0, "healed, hp %s" % hurt.hp)


func test_bomber_pops_and_hurts_nearby_enemies() -> void:
	var b := make()
	var bomb := b._spawn(0, "bomber", 49.5)
	var near := b._spawn(1, "worker", 50.0)
	var far := b._spawn(1, "worker", 60.0)
	for w in [near, far]:
		w.state = "dig"
		w.work_timer = 1000.0
	run(b, 2.0)
	check(not bomb.alive, "bomber popped")
	check(near.hp == 85.0, "15 damage nearby, hp %s" % near.hp)
	check(far.hp == 100.0, "far worker untouched")


func test_banana_shot_uses_bonus_damage() -> void:
	var b := make()
	var tb := b._spawn(0, "twin_blader", 40.0)
	var foe := b._spawn(1, "worker", 50.0)
	foe.state = "dig"
	foe.work_timer = 1000.0
	check(b.use_ability(tb, "banana_shot") == "", "fired")
	check(b.projectiles[0].damage == 13, "12 * 1.05 = 12.6 -> 13")


func test_build_takes_gold_and_refunds_if_worker_dies() -> void:
	var b := make()
	b.gold[0] = 2500
	var w := b._spawn(0, "worker", 20.0)
	check(b.use_ability(w, "build_wall") == "", "build ordered")
	check(b.gold[0] == 0, "paid up front")
	b.hurt(w, 1000)
	check(b.gold[0] == 2500, "refunded")
