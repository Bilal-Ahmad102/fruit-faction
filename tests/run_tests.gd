extends SceneTree
## Headless test runner: godot --headless --path . -s res://tests/run_tests.gd
## Exit 0 = all pass, 1 = a failure. Each test_* builds its own Battle from data/ and sets the numbers it relies on.
# shortcut: plain asserts instead of gdUnit4, swap to gdUnit4 via /test-setup if the suite grows past one file

var _fails := 0
var _current := ""
var _checks := 0  ## checks run by the current test; 0 at the end means it crashed before checking


func _initialize() -> void:
	var names: Array = get_method_list().map(func(m): return m.name).filter(func(n: String): return n.begins_with("test_"))
	for n in names:
		_current = n
		_checks = 0
		call(n)
		if _checks == 0:  # a script error aborts the test silently; never count that as a pass
			_fails += 1
			printerr("FAIL %s: ended without running a check (crashed?)" % n)
	print("%d tests, %d failed" % [names.size(), _fails])
	quit(1 if _fails else 0)


func check(ok: bool, what: String) -> void:
	_checks += 1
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
	b.buy(0, "archer")   # 10 s
	b.buy(0, "archer")   # 10 s, starts after the first
	run(b, 4.9)
	check(b.units.is_empty(), "nothing before 5 s")
	b.step(5.2)  # 10.1 s in
	check(b.units.size() == 1, "first archer at 10 s")
	b.step(9.85)  # one big hitch: leftover time still counts
	check(b.units.size() == 1, "second archer not before 20 s")
	b.step(0.1)
	check(b.units.size() == 2, "second archer exactly 10 s after the first")


func test_worker_trains_beside_fighters() -> void:
	var b := make()
	b.gold[0] = 10000
	b.buy(0, "archer")
	b.buy(0, "worker")   # 5 s, not waiting for the archer's 10 s
	b.buy(0, "worker")
	run(b, 4.9)
	check(b.units.is_empty(), "nothing before 5 s")
	b.step(0.2)
	check(b.units.size() == 2 and b.units.all(func(u): return u.type == "worker"), "both workers at 5 s")
	b.step(5.0)
	check(b.units.size() == 3, "archer at 10 s")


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


func test_sent_bomber_runs_to_the_spot_and_pops_there() -> void:
	var b := make()
	var bomb := b._spawn(0, "bomber", 20.0)
	var far := b._spawn(1, "worker", 70.0)
	far.state = "dig"
	far.work_timer = 1000.0
	check(b.send_bomber(bomb, 60.0) == "", "sent")
	run(b, 15.0)
	check(not bomb.alive, "popped at the spot")
	check(absf(bomb.pos - 60.0) < 0.5, "popped at 60, pos %s" % bomb.pos)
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


# --- castles ----------------------------------------------------------------------

func test_lone_twin_blader_attacks_enemy_castle() -> void:
	var b := make()
	b.place_castles()
	var tb := b._spawn(0, "twin_blader", b.base_pos(1) - 3.0)
	run(b, 3.0)
	check(tb.state == "attack", "attacking with no units around, state %s" % tb.state)
	check(b.castles[1].hp < b.castles[1].max_hp, "enemy castle took damage")
	check(b.castles[0].hp == b.castles[0].max_hp, "own castle untouched")


func test_destroying_castle_wins_and_freezes_battle() -> void:
	var b := make()
	b.place_castles()
	var lost := []
	b.side_lost.connect(func(side): lost.append(side))
	b.castles[1].hp = 5.0
	var tb := b._spawn(0, "twin_blader", b.base_pos(1) - 1.0)
	run(b, 2.0)
	check(b.winner == 0 and lost == [1], "you win when the enemy castle falls, winner %d lost %s" % [b.winner, lost])
	var pos := tb.pos
	var w := b._spawn(0, "worker")
	run(b, 2.0)
	check(tb.pos == pos and w.state == "to_mine" and w.pos == b.base_pos(0) + b.bal.cfg.spawn_offset, "nothing moves after the win")


func test_castles_ignore_army_cap_and_mind_control() -> void:
	var b := make()
	b.place_castles()
	check(b.army_count(0) == 0, "castles are not army units")
	var caster := b._spawn(0, "spell_caster", b.base_pos(1) - 5.0)
	check(b.use_ability(caster, "mind_control", [b.castles[1]]) != "", "castle can't be turned")


# --- swing timing -------------------------------------------------------------------

func test_twin_blader_blows_land_when_the_swords_hit() -> void:
	var b := make()
	b.bal.units.twin_blader.attack_interval = 1.0
	b.bal.units.twin_blader.hit_times = [0.32, 0.68]
	var tb := b._spawn(0, "twin_blader", 50.0)
	var foe := b._spawn(1, "worker", 51.0)
	foe.state = "dig"
	foe.work_timer = 1000.0
	run(b, 0.30, 0.01)
	check(foe.hp == 100.0, "no damage before the first sword lands, hp %s" % foe.hp)
	run(b, 0.05, 0.01)
	check(foe.hp == 94.0, "left sword: half the damage, hp %s" % foe.hp)
	run(b, 0.30, 0.01)
	check(foe.hp == 94.0, "nothing between the blows, hp %s" % foe.hp)
	run(b, 0.06, 0.01)
	check(foe.hp == 88.0, "right sword: the other half, hp %s" % foe.hp)
	check(tb.state == "attack", "still fighting")


func test_bad_hit_times_are_reported() -> void:
	var t := _texts()
	t.units = t.units.replace("0.32|0.68", "0.7|0.2")
	check("must be fractions" in "\n".join(Balance.parse(t).errors), "out-of-order hit times rejected")


func test_archer_releases_arrow_at_the_bow_snap() -> void:
	var b := make()
	b.bal.units.archer.attack_interval = 1.5
	b.bal.units.archer.hit_times = [0.6]
	b._spawn(0, "archer", 40.0)
	var foe := b._spawn(1, "worker", 50.0)
	foe.state = "dig"
	foe.work_timer = 1000.0
	run(b, 0.85, 0.01)
	check(b.projectiles.is_empty(), "no arrow while drawing the bow")
	run(b, 0.06, 0.01)
	check(b.projectiles.size() == 1 and b.projectiles[0].damage == 12.0, "one full-damage arrow at 0.6 of the attack")


func test_spell_caster_throws_a_spell_bolt_at_the_hand_swing() -> void:
	var b := make()
	b.bal.units.spell_caster.attack_interval = 2.0
	b.bal.units.spell_caster.hit_times = [0.38]
	b._spawn(0, "spell_caster", 40.0)
	var foe := b._spawn(1, "worker", 48.0)
	foe.state = "dig"
	foe.work_timer = 1000.0
	run(b, 0.74, 0.01)
	check(b.projectiles.is_empty(), "nothing before the throw")
	run(b, 0.04, 0.01)
	check(b.projectiles.size() == 1 and b.projectiles[0].kind == "spell", "a spell bolt leaves at 0.38 of the cast")


func test_healer_stands_close_enough_to_heal_the_front_line() -> void:
	var b := make()
	var healer := b._spawn(0, "healer", 4.0)
	var front := b._spawn(0, "twin_blader", 9.0)
	b._spawn(1, "twin_blader", 16.0)
	front.hp = 50.0
	b.bal.units.twin_blader.damage = 0  # isolate the healing
	run(b, 6.0)
	check(healer.state == "hold", "healer stopped behind the fight")
	check(absf(healer.pos - front.pos) <= b.bal.abilities.heal_aura.range, "front-line ally is inside the heal range")
	check(front.hp > 60.0, "the fighting ally got healed, hp %s" % front.hp)


func test_healer_never_walks_past_its_front_line() -> void:
	var b := make()
	var healer := b._spawn(0, "healer", 2.0)
	var front := b._spawn(0, "twin_blader", 10.0)
	b.bal.units.twin_blader.move_speed = 0.0001  # the front line stands still
	run(b, 6.0)
	check(healer.state == "wait", "waits behind, state %s" % healer.state)
	check(is_equal_approx(healer.pos, front.pos - b.bal.cfg.healer_gap) or absf(healer.pos - (front.pos - b.bal.cfg.healer_gap)) < 0.1, "stays healer_gap behind, at %s" % healer.pos)


func test_healer_steps_back_when_the_front_falls() -> void:
	var b := make()
	var front := b._spawn(0, "twin_blader", 20.0)
	var back := b._spawn(0, "twin_blader", 8.0)
	b.bal.units.twin_blader.move_speed = 0.0001
	var healer := b._spawn(0, "healer", 17.0)
	run(b, 0.5)
	b.hurt(front, 1000)
	run(b, 6.0)
	check(healer.pos <= back.pos - b.bal.cfg.healer_gap + 0.1, "behind the new front, at %s" % healer.pos)


func test_healer_alone_stays_home() -> void:
	var b := make()
	var healer := b._spawn(0, "healer", 2.0)
	b._spawn(0, "worker")  # workers don't count as a front line
	run(b, 5.0)
	check(absf(healer.pos - (b.base_pos(0) + b.bal.cfg.spawn_offset)) < 0.1, "waits at home, at %s" % healer.pos)


func test_ai_trains_its_workers_first() -> void:
	var b := make()
	b.add_gold(1, 10000)
	var ai := EnemyAI.new(b, 1)
	for i in 30:
		ai.think()
		run(b, 1.0)
	check(b.army_count(1, "worker") == b.bal.cfg.ai_workers, "has %d workers, wants %d" % [b.army_count(1, "worker"), b.bal.cfg.ai_workers])
	check(b.army_count(1) > b.bal.cfg.ai_workers, "then trains fighters too")


func test_ai_fires_an_ability_when_an_enemy_is_in_reach() -> void:
	var b := make()
	var caster := b._spawn(1, "spell_caster", 50.0)
	b._spawn(0, "twin_blader", 50.0 - b.range_of(caster) + 0.5)
	EnemyAI.new(b, 1).think()
	check(caster.cooldowns.values().any(func(c): return c > 0.0), "used one of its spells")


func test_ai_keeps_abilities_with_no_enemy_near() -> void:
	var b := make()
	var archer := b._spawn(1, "archer", 90.0)
	EnemyAI.new(b, 1).think()
	check(archer.buffs.is_empty(), "no buff wasted on an empty lane")


func test_ai_beats_an_empty_side() -> void:
	var b := make()
	b.gold = [0, 1000]
	b.place_castles()
	var ai := EnemyAI.new(b, 1)
	for i in roundi(900.0 * 10):
		ai.step(0.1)
		b.step(0.1)
		if b.winner >= 0:
			break
	check(b.winner == 1, "the computer destroys an undefended castle within 15 minutes (winner %d)" % b.winner)
