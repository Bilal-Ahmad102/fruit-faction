class_name EnemyAI
extends RefCounted
## The computer opponent for one side. Keeps ai_workers mining, then trains a random mix of fighters
## (picked among those it can pay now, so it never stalls saving for the dearest), fires abilities when an
## enemy is in reach, builds towers and buys upgrades when rich. Works only through Battle's public actions,
## like a player; numbers are the ai_* settings
## of the level (data/levels.csv), or of config.csv when none are given.

var battle: Battle
var side: int
var _cfg: Dictionary  ## where the ai_* numbers come from
var _think_left: float  ## starts at one think interval: nothing is bought the moment a round begins
var _next_type := ""  ## the fighter it is saving up for (always one it could afford when picked)
var _rng := RandomNumberGenerator.new()


## settings: the ai_* numbers to play with, e.g. a levels.csv row. Empty: config.csv's. The rules stay Battle's.
func _init(b: Battle, plays_side: int, rng_seed := 1, settings := {}) -> void:
	battle = b
	_cfg = b.bal.cfg if settings.is_empty() else settings
	side = plays_side
	_think_left = _cfg.ai_think_interval
	_rng.seed = rng_seed


## Call every physics step, after or before Battle.step.
func step(dt: float) -> void:
	_think_left -= dt
	if _think_left > 0.0:
		return
	_think_left = _cfg.ai_think_interval
	think()


## One decision round. Refused actions are simply skipped.
func think() -> void:
	if battle.winner >= 0:
		return
	var cfg: Dictionary = battle.bal.cfg
	_use_abilities()
	if battle.army_count(side, "worker") < _cfg.ai_workers:
		battle.buy(side, "worker")  # Workers have their own queue: the fighter cap never blocks them
		return
	if battle.queues[side].filter(func(q): return battle.bal.units[q.type].role != "worker").size() >= _cfg.ai_max_queue:
		return
	if _next_type == "":
		var fighters: Array = battle.bal.units.keys().filter(
				func(t): return battle.bal.units[t].role != "worker" and battle.bal.units[t].cost <= battle.gold[side])
		if fighters.is_empty():
			return  # too poor for any fighter: wait for gold
		_next_type = fighters[_rng.randi() % fighters.size()]
	if battle.buy(side, _next_type) == "" or battle.army_count(side, _next_type) >= cfg.per_type_limit:
		_next_type = ""
	elif battle.gold[side] >= _cfg.ai_upgrade_gold:
		var most := _most_common_type()
		if most != "":
			battle.upgrade(side, most)


func _use_abilities() -> void:
	for u in battle.units.duplicate():
		if not u.alive or u.is_structure or u.side != side:
			continue
		for id in battle.bal.units[u.type].abilities:
			var a: Dictionary = battle.bal.abilities[id]
			if a.kind.begins_with("passive") or u.cooldowns.get(id, 0.0) > 0.0:
				continue
			if a.kind == "build":
				if a.structure[0] == "tower" and _towers() < _cfg.ai_towers and u.state == "dig" \
						and battle.gold[side] >= battle.bal.structures.tower.cost + battle.bal.units[_cheapest()].cost:
					battle.use_ability(u, id)
				continue
			var enemies := battle.in_range(u.pos, battle.range_of(u), side)
			if enemies.is_empty():
				continue  # buffs and clones are wasted with nobody to fight
			battle.use_ability(u, id, enemies.filter(func(e: Unit): return not e.is_structure))


func _towers() -> int:
	return battle.units.filter(func(x: Unit): return x.side == side and (x.type == "tower" or x.build_type == "tower")).size()


func _cheapest() -> String:
	var best := ""
	for t in battle.bal.units:
		if best == "" or battle.bal.units[t].cost < battle.bal.units[best].cost:
			best = t
	return best


func _most_common_type() -> String:
	var best := ""
	for t in battle.bal.units:
		if battle.levels[side].get(t, 0) < battle.bal.cfg.upgrade_max_level and \
				(best == "" or battle.army_count(side, t) > battle.army_count(side, best)):
			best = t
	return best
