class_name Battle
extends RefCounted
## The fight, with no visuals: lane, sides, gold, buying, upgrades, combat, abilities.
## Implements build plan sections 5.2 (lane), 5.3 (sides), 5.4 (units) and the M3/M4 parts in section 4.
## Every number comes from Balance. Refused actions return a reason string; "" means done.

signal unit_added(u: Unit)
signal unit_removed(u: Unit)
signal attacked(u: Unit)
signal ability_used(u: Unit, ability_id: String)
signal projectile_added(p: Dictionary)
signal projectile_removed(p: Dictionary)
signal effect(kind: String, pos: float, radius: float)
signal side_lost(side: int)  ## that side's castle fell; the battle is over
signal damaged(u: Unit, amount: float)  ## a living unit, wall, tower or castle lost health
signal gold_delivered(u: Unit, amount: int)  ## a worker emptied its bag at its castle (presentation only)
signal healed(healer: Unit, target: Unit, amount: float)  ## a healer restored health this step

var bal: Balance
var units: Array[Unit] = []
var projectiles: Array[Dictionary] = []
var gold := [0, 0]
var queues := [[], []]      ## per side, FIFO of {type, left}; Workers train beside it, every other type one at a time
var dig_bonus := [0, 0]     ## per side, extra gold per dig (a harder computer level)
var levels := [{}, {}]      ## per side, unit type -> upgrade level
var castles := [null, null]  ## per side, its castle Unit once place_castles() ran
var winner := -1             ## side that won, or -1 while the fight goes on
var _next_id := 1


func _init(balance: Balance) -> void:
	bal = balance
	gold = [bal.cfg.starting_gold, bal.cfg.starting_gold]


# --- Lane (5.2) -------------------------------------------------------------

func base_pos(side: int) -> float:
	return 0.0 if side == 0 else bal.cfg.lane_length

func dir(side: int) -> float:
	return 1.0 if side == 0 else -1.0

func mine_pos(side: int) -> float:
	return base_pos(side) + dir(side) * bal.cfg.mine_offset

## Everyone alive within dist of pos, centre to centre, nearest first, ties by id.
func in_range(pos: float, dist: float, enemies_of := -1, allies_of := -1) -> Array[Unit]:
	var out: Array[Unit] = []
	out.assign(units.filter(func(u: Unit):
		return u.alive and absf(u.pos - pos) <= dist + 0.0001 \
			and (enemies_of < 0 or u.side != enemies_of) and (allies_of < 0 or u.side == allies_of)))
	out.sort_custom(func(a: Unit, b: Unit):
		var da := absf(a.pos - pos)
		var db := absf(b.pos - pos)
		return da < db or (da == db and a.id < b.id))
	return out

func nearest_enemy(u: Unit, dist: float) -> Unit:
	var found := in_range(u.pos, dist, u.side)
	return found[0] if found else null


# --- Sides (5.3) --------------------------------------------------------------

func change_side(u: Unit, side: int) -> void:
	if u.side == side:
		return
	u.side = side
	u.turned = u.side != u.original_side
	if not u.is_structure:  # on its next step it turns and walks the other way
		u.state = "to_mine" if bal.units[u.type].role == "worker" else "march"


# --- Stats ------------------------------------------------------------------

func level(u: Unit) -> int:
	return levels[u.side].get(u.type, 0)

func row(u: Unit) -> Dictionary:
	return bal.structures[u.type] if u.is_structure else bal.units[u.type]

## Flat bonuses first, then percent once, rounded once (5.4).
func damage_of(u: Unit, ability_bonus := false) -> int:
	if u.is_structure:
		return bal.structures[u.type].damage
	var flat: float = bal.units[u.type].damage + level(u) * bal.cfg.upgrade_damage_per_level
	for b in u.buffs:
		flat += bal.abilities[b].damage
	return roundi(flat * (1.0 + (bal.cfg.ability_bonus_pct / 100.0 if ability_bonus else 0.0)))

func range_of(u: Unit) -> float:
	var r: float = row(u).attack_range if not u.is_structure else row(u).range
	for b in u.buffs:
		r += bal.abilities[b].range
	return r

func arrows_of(u: Unit) -> int:
	var n := 1
	for b in u.buffs:
		n = maxi(n, int(bal.abilities[b].amount))
	return n


# --- Buying and spawning (5.4) ----------------------------------------------

func army_count(side: int, type := "") -> int:
	var n: int = queues[side].filter(func(q): return type == "" or q.type == type).size()
	return n + units.filter(func(u: Unit):
		return not u.is_structure and u.side == side and (type == "" or u.type == type)).size()

func _room(side: int, type: String, count := 1) -> String:
	if army_count(side) + count > bal.cfg.army_limit:
		return "Army is full (%d)" % bal.cfg.army_limit
	if army_count(side, type) + count > bal.cfg.per_type_limit:
		return "Max %d %s" % [bal.cfg.per_type_limit, bal.units[type].name]
	return ""

func buy(side: int, type: String) -> String:
	if winner >= 0:
		return "The match is over"
	var why := _room(side, type)
	if why != "":
		return why
	if gold[side] < bal.units[type].cost:
		return "Not enough gold"
	gold[side] -= bal.units[type].cost
	queues[side].append({type = type, left = float(bal.units[type].train_time)})
	return ""

## Test buttons and clones: no price, no training, but the army limit still applies.
func spawn_free(side: int, type: String, at := -1.0) -> String:
	var why := _room(side, type)
	if why == "":
		_spawn(side, type, at)
	return why

func _spawn(side: int, type: String, at := -1.0) -> Unit:
	var u := Unit.new()
	u.id = _next_id
	_next_id += 1
	u.type = type
	u.side = side
	u.original_side = side
	u.pos = at if at >= 0.0 else base_pos(side) + dir(side) * bal.cfg.spawn_offset
	u.max_hp = bal.units[type].health
	u.hp = u.max_hp
	u.state = "to_mine" if bal.units[type].role == "worker" else "march"
	units.append(u)
	unit_added.emit(u)
	return u

func _add_structure(side: int, type: String, at: float) -> Unit:
	var u := Unit.new()
	u.id = _next_id
	_next_id += 1
	u.type = type
	u.is_structure = true
	u.side = side
	u.original_side = side
	u.pos = at
	u.max_hp = bal.structures[type].health
	u.hp = u.max_hp
	u.state = "stand"
	units.append(u)
	unit_added.emit(u)
	return u

## Workers each count down on their own; the other types share the line, only the first of them trains.
func _train(dt: float) -> void:
	for side in 2:
		var q: Array = queues[side]
		for i in range(q.size() - 1, -1, -1):
			if bal.units[q[i].type].role == "worker":
				q[i].left -= dt
				if q[i].left <= 0.0:
					_spawn(side, q.pop_at(i).type)
		var carry := dt
		while carry > 0.0:
			var i := q.find_custom(func(e): return bal.units[e.type].role != "worker")
			if i < 0:
				break
			q[i].left -= carry
			if q[i].left > 0.0:
				break
			carry = -q[i].left  # leftover time goes to the next in line, so timing stays exact after a hitch
			_spawn(side, q.pop_at(i).type)


## Test tool: the add-gold button.
func add_gold(side: int, amount: int) -> void:
	gold[side] += amount


## Puts each side's castle on its base. With no enemy in range, fighters march to it and attack it;
## destroying it wins. Arenas call this; tests that don't need castles leave it out.
func place_castles() -> void:
	for side in 2:
		castles[side] = _add_structure(side, "castle", base_pos(side))


# --- Upgrades ----------------------------------------------------------------

func upgrade_cost(side: int, type: String) -> int:
	return bal.cfg.upgrade_start_cost + bal.cfg.upgrade_cost_step * levels[side].get(type, 0)

func upgrade(side: int, type: String) -> String:
	if levels[side].get(type, 0) >= bal.cfg.upgrade_max_level:
		return "Max level"
	var cost := upgrade_cost(side, type)
	if gold[side] < cost:
		return "Not enough gold"
	gold[side] -= cost
	levels[side][type] = levels[side].get(type, 0) + 1
	return ""


# --- Health ------------------------------------------------------------------

func hurt(u: Unit, amount: float) -> void:
	if not u.alive or amount <= 0.0:
		return
	u.hp -= amount
	damaged.emit(u, amount)
	if u.hp <= 0.0:
		u.hp = 0.0
		u.alive = false
		u.state = "dead"
		u.dying = 0.5 if u.is_structure else float(bal.units[u.type].death_time)
		if u.build_paid > 0:  # an unfinished build is refunded: every coin stays honest
			gold[u.side] += u.build_paid
			u.build_paid = 0
		if u in castles and winner < 0:
			winner = 1 - u.side
			side_lost.emit(u.side)


# --- Abilities -----------------------------------------------------------------

func use_ability(u: Unit, id: String, targets: Array = []) -> String:
	if not u.alive or u.is_structure or not id in bal.units[u.type].abilities:
		return "Can't use that"
	var a: Dictionary = bal.abilities[id]
	if a.kind.begins_with("passive"):
		return "Works automatically"
	if u.cooldowns.get(id, 0.0) > 0.0:
		return "Ready in %ds" % ceili(u.cooldowns[id])
	var why := ""
	match a.kind:
		"buff":
			u.buffs[id] = float(a.duration)
		"projectile":
			var t := nearest_enemy(u, a.range)
			if t == null:
				return "No enemy in range"
			_fire(u, t, damage_of(u, a.uses_unit_damage == 1), "banana")
		"area_damage", "area_poison":
			var t := nearest_enemy(u, range_of(u))
			if t == null:
				return "No enemy in range"
			for v in in_range(t.pos, a.range, u.side):
				if a.kind == "area_damage":
					hurt(v, a.damage)
				elif not v.is_structure:
					v.poison_dps = a.amount
			effect.emit(id, t.pos, a.range)
		"mind_control":
			var picked := targets.filter(func(t: Unit):
				return t.alive and not t.is_structure and t.side != u.side and absf(t.pos - u.pos) <= range_of(u))
			if picked.is_empty():
				return "Pick an enemy unit in range"
			for t in picked.slice(0, int(a.amount)):
				change_side(t, u.side)
				effect.emit(id, t.pos, 0.0)
		"clone":
			if u.is_clone:
				return "Clones can't clone"
			if u.has_cloned:
				return "Already cloned"
			why = _room(u.side, u.type, int(a.amount))
			if why != "":
				return why
			u.has_cloned = true
			for i in int(a.amount):
				var c := _spawn(u.side, u.type, clampf(u.pos - dir(u.side) * (i + 1) * 0.8, 0.0, bal.cfg.lane_length))
				c.is_clone = true
			effect.emit(id, u.pos, 1.0)
		"build":
			var s: String = a.structure[0]
			var st: Dictionary = bal.structures[s]
			if u.state == "build":
				return "Already building"
			if units.filter(func(x: Unit): return x.is_structure and x.side == u.side and x.type == s).size() \
					+ units.filter(func(x: Unit): return x.alive and x.side == u.side and x.build_type == s).size() >= st.max_per_side:
				return "Max %d %s" % [st.max_per_side, st.name]
			if gold[u.side] < st.cost:
				return "Not enough gold"
			gold[u.side] -= st.cost
			u.build_paid = st.cost
			u.build_type = s
			u.state = "build"
			u.work_timer = st.build_time
	u.cooldowns[id] = float(a.cooldown)
	ability_used.emit(u, id)
	return ""


# --- Simulation ----------------------------------------------------------------

## Advance the fight by dt seconds. Call from a fixed-step loop.
func step(dt: float) -> void:
	if winner >= 0:  # a castle fell: the fight is over
		return
	_train(dt)
	for u in units.duplicate():
		if u.alive:
			_tick(u, dt)
	_move_projectiles(dt)
	for u in units.duplicate():
		if not u.alive:
			u.dying -= dt
			if u.dying <= 0.0:
				units.erase(u)
				unit_removed.emit(u)


func _tick(u: Unit, dt: float) -> void:
	for d in [u.cooldowns, u.buffs]:
		for k in d.keys():
			d[k] -= dt
			if d[k] <= 0.0:
				if d == u.buffs:
					d.erase(k)
				else:
					d[k] = 0.0
	if u.poison_dps > 0.0:
		hurt(u, u.poison_dps * dt)
		if not u.alive:
			return
	if u.is_structure:
		if u.type == "tower":
			_tick_tower(u, dt)
		return
	var r: Dictionary = bal.units[u.type]
	for a in r.abilities:
		if bal.abilities[a].kind == "passive_heal":
			for v in in_range(u.pos, bal.abilities[a].range, -1, u.side):
				if not v.is_structure:
					var gained := minf(v.max_hp - v.hp, bal.abilities[a].amount * dt)
					if gained > 0.0:
						v.hp += gained
						healed.emit(u, v, gained)
					v.poison_dps = 0.0
	match r.role:
		"worker": _tick_worker(u, dt)
		"bomber": _tick_bomber(u, dt)
		_: _tick_fighter(u, r, dt)


func _move(u: Unit, dt: float, goal := INF) -> bool:
	## Walks toward goal (default: the enemy end). Enemy walls stop walking, not shots. True when arrived.
	var d := dir(u.side)
	var target := goal if goal != INF else base_pos(1 - u.side)
	var step_len := minf(absf(target - u.pos), float(bal.units[u.type].move_speed) * dt)
	var next := u.pos + signf(target - u.pos) * step_len
	for w in units:
		if w.alive and w.is_structure and w.type == "wall" and w.side != u.side:
			var stop: float = w.pos - signf(target - u.pos) * bal.cfg.wall_gap
			if signf(target - u.pos) == d and (u.pos - stop) * d <= 0.0 and (next - stop) * d > 0.0:
				next = stop
	u.pos = clampf(next, 0.0, bal.cfg.lane_length)
	return absf(u.pos - target) < 0.01


func _tick_fighter(u: Unit, r: Dictionary, dt: float) -> void:
	u.attack_timer = maxf(0.0, u.attack_timer - dt)
	if u.swing_t >= 0.0:  # a started swing finishes before the unit moves or picks a new target
		_swing(u, r, dt)
		return
	var t := nearest_enemy(u, range_of(u))
	if r.role == "healer":
		_tick_healer(u, t, dt)
		return
	if t == null:
		u.state = "march"
		_move(u, dt)
		return
	u.state = "attack"
	if u.attack_timer > 0.0:
		return
	u.attack_timer = r.attack_interval
	u.swing_t = 0.0
	u.swing_target = t
	u.swing_hits = 0
	attacked.emit(u)
	_swing(u, r, 0.0)


## Healers never lead: they stop when an enemy is near, otherwise stay healer_gap behind the frontmost
## fighter on their side (stepping back if the front falls back), or wait at home with no fighters.
func _tick_healer(u: Unit, enemy_near: Unit, dt: float) -> void:
	if enemy_near != null:
		u.state = "hold"
		return
	var d := dir(u.side)
	var goal: float = base_pos(u.side) + d * bal.cfg.spawn_offset
	for v in units:
		if v.alive and v.side == u.side and not v.is_structure and not bal.units[v.type].role in ["worker", "healer"]:
			goal = maxf(goal * d, (v.pos - d * bal.cfg.healer_gap) * d) * d
	if absf(goal - u.pos) < 0.05:
		u.state = "wait"
		return
	u.state = "march"
	_move(u, dt, goal)


## Lands each blow of the swing at its hit_times fraction of the attack interval; the attack's damage
## is split evenly across the blows, so damage per second does not change.
func _swing(u: Unit, r: Dictionary, dt: float) -> void:
	u.swing_t += dt
	var times: Array = r.hit_times
	while u.swing_hits < times.size() and u.swing_t >= times[u.swing_hits] * r.attack_interval:
		u.swing_hits += 1
		var t := u.swing_target
		if not (t.alive and t.side != u.side and absf(t.pos - u.pos) <= range_of(u) + 0.0001):
			t = nearest_enemy(u, range_of(u))  # the blow lands on whoever is in reach now, or misses
		if t == null:
			continue
		var dmg := damage_of(u) / float(times.size())
		if r.role in ["ranged", "caster"]:
			for i in arrows_of(u):
				_fire(u, t, dmg, "arrow" if r.role == "ranged" else "spell")
		else:
			hurt(t, dmg)
	if u.swing_hits >= times.size():
		u.swing_t = -1.0


## Player order: the bomber runs to this spot, and pops there if no enemy meets it first.
func send_bomber(u: Unit, spot: float) -> String:
	if not u.alive or u.is_structure or u.type != "bomber" or u.state == "explode":
		return "Only a Suicide Bomber can be sent"
	u.order_pos = spot
	return ""


func _tick_bomber(u: Unit, dt: float) -> void:
	var a: Dictionary = bal.abilities[bal.units[u.type].abilities[0]] if bal.units[u.type].abilities else {}
	if u.state != "explode":
		if nearest_enemy(u, bal.units[u.type].attack_range) == null:
			u.state = "march"
			if u.order_pos < 0.0:
				_move(u, dt)
				return
			if not _move(u, dt, u.order_pos):
				return
			# arrived at the sent spot: the fuse starts here
		u.state = "explode"
		u.work_timer = a.get("duration", 0.0)
		attacked.emit(u)
	u.work_timer -= dt
	if u.work_timer <= 0.0:
		var radius: float = a.get("range", bal.units[u.type].attack_range)
		for v in in_range(u.pos, radius, u.side):
			hurt(v, damage_of(u))
		effect.emit("explode", u.pos, radius)
		hurt(u, u.hp)


func _tick_worker(u: Unit, dt: float) -> void:
	match u.state:
		"build":
			u.work_timer -= dt
			if u.work_timer <= 0.0:
				_add_structure(u.side, u.build_type, u.pos)
				u.build_type = ""
				u.build_paid = 0
				u.state = "to_mine"
		"to_mine":
			if _move(u, dt, mine_pos(u.side)):
				u.state = "dig"
				u.work_timer = bal.cfg.dig_time
		"dig":
			u.work_timer -= dt
			if u.work_timer <= 0.0:
				u.bag += bal.cfg.gold_per_dig + level(u) * bal.cfg.gold_per_dig_per_upgrade + dig_bonus[u.side]
				u.digs += 1
				u.work_timer = bal.cfg.dig_time
				if u.digs >= bal.cfg.digs_per_trip:
					u.state = "to_base"
		"to_base":
			if _move(u, dt, base_pos(u.side)):
				gold[u.side] += u.bag  # a turned worker's bag goes to its new side
				gold_delivered.emit(u, u.bag)
				u.bag = 0
				u.digs = 0
				u.state = "to_mine"
		_:
			u.state = "to_mine"


func _tick_tower(u: Unit, dt: float) -> void:
	u.attack_timer -= dt
	if u.attack_timer > 0.0:
		return
	var t := nearest_enemy(u, range_of(u))
	if t == null:
		return
	_fire(u, t, damage_of(u), "arrow")
	# Brandon: the next arrow leaves just before the last one lands.
	u.attack_timer = absf(t.pos - u.pos) / bal.cfg.projectile_speed * bal.cfg.tower_lead


func _fire(from: Unit, target: Unit, dmg: float, kind: String) -> void:
	_next_id += 1
	var p := {id = _next_id, side = from.side, shooter = from, target = target, pos = from.pos, damage = dmg, kind = kind, from_structure = from.is_structure}
	projectiles.append(p)
	projectile_added.emit(p)


func _move_projectiles(dt: float) -> void:
	for p in projectiles.duplicate():
		var t: Unit = p.target
		var gap: float = t.pos - p.pos
		var travel: float = bal.cfg.projectile_speed * dt
		if absf(gap) > travel:
			p.pos += signf(gap) * travel
			continue
		# A unit turned mid-flight is passed by; the shot keeps the side it was fired for.
		if t.alive and t.side != p.side:
			hurt(t, p.damage)
		projectiles.erase(p)
		projectile_removed.emit(p)
