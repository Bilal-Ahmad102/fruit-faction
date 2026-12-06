class_name Balance
extends RefCounted
## Every gameplay number, loaded from data/*.csv and checked on start (build plan 5.1).
## A bad value stops the game with file, line, column and reason. Nothing is guessed.

const FILES := ["units", "abilities", "structures", "config", "levels"]

const ROLES := ["worker", "melee", "ranged", "healer", "bomber", "caster"]
const KINDS := ["buff", "projectile", "passive_heal", "passive_explode", "clone", "area_poison", "area_damage", "mind_control", "build"]

# column -> [type, min, max]. Types: id, str, int, float, enum, refs, fracs (| list of 0..1, ascending)
const SCHEMA := {
	"units": {
		"id": ["id"], "name": ["str"], "model": ["str"], "model_height": ["float", 0.3, 20.0], "model_yaw": ["float", -360.0, 360.0],
		"health": ["int", 1, 10000], "damage": ["int", 0, 1000], "move_speed": ["float", 0.0, 50.0],
		"attack_range": ["float", 0.0, 100.0], "attack_interval": ["float", 0.1, 60.0],
		"hit_times": ["fracs"], "cost": ["int", 0, 100000],
		"train_time": ["float", 0.0, 600.0], "death_time": ["float", 0.0, 10.0], "role": ["enum", ROLES],
		"abilities": ["refs", "abilities"], "anim_move": ["str"], "anim_attack": ["str"], "anim_ability": ["str"],
		"placeholders": ["str"], "notes": ["str"],
	},
	"abilities": {
		"id": ["id"], "name": ["str"], "kind": ["enum", KINDS], "cooldown": ["float", 0.0, 600.0],
		"range": ["float", 0.0, 100.0], "damage": ["int", 0, 1000], "amount": ["float", 0.0, 1000.0],
		"duration": ["float", 0.0, 600.0], "uses_unit_damage": ["int", 0, 1], "structure": ["refs", "structures"],
		"placeholders": ["str"], "notes": ["str"],
	},
	"structures": {
		"id": ["id"], "name": ["str"], "cost": ["int", 0, 100000], "health": ["int", 1, 10000], "damage": ["int", 0, 1000],
		"range": ["float", 0.0, 100.0], "build_time": ["float", 0.0, 600.0], "max_per_side": ["int", 0, 1000],
		"placeholders": ["str"], "notes": ["str"],
	},
	"levels": {
		"id": ["id"], "ai_think_interval": CONFIG["ai_think_interval"], "ai_workers": CONFIG["ai_workers"],
		"ai_max_queue": CONFIG["ai_max_queue"], "ai_towers": CONFIG["ai_towers"], "ai_upgrade_gold": CONFIG["ai_upgrade_gold"],
		"ai_gold_per_dig_bonus": CONFIG["gold_per_dig"],  # extra gold the computer's workers get per dig
		"placeholders": ["str"], "notes": ["str"],
	},
}

# config.csv keys -> [type, min, max]
const CONFIG := {
	"lane_length": ["float", 10.0, 1000.0], "mine_offset": ["float", 0.0, 500.0], "spawn_offset": ["float", 0.0, 50.0],
	"starting_gold": ["int", 0, 1000000], "digs_per_trip": ["int", 1, 100], "gold_per_dig": ["int", 0, 10000],
	"gold_per_dig_per_upgrade": ["int", 0, 10000], "dig_time": ["float", 0.05, 60.0],
	"upgrade_start_cost": ["int", 0, 1000000], "upgrade_cost_step": ["int", 0, 1000000], "upgrade_max_level": ["int", 0, 100],
	"upgrade_damage_per_level": ["int", 0, 1000], "ability_bonus_pct": ["float", 0.0, 1000.0],
	"army_limit": ["int", 1, 1000], "per_type_limit": ["int", 1, 1000], "projectile_speed": ["float", 1.0, 500.0],
	"tower_lead": ["float", 0.1, 1.0], "wall_gap": ["float", 0.0, 10.0], "lane_spread": ["float", 0.0, 20.0],
	"healer_gap": ["float", 0.0, 50.0],
	"ai_think_interval": ["float", 0.05, 60.0], "ai_workers": ["int", 0, 100], "ai_max_queue": ["int", 1, 100],
	"ai_towers": ["int", 0, 100], "ai_upgrade_gold": ["int", 0, 1000000],
	"team_color_you": ["hex"], "team_color_enemy": ["hex"],
}

var units := {}
var abilities := {}
var structures := {}
var cfg := {}
var levels := {}  ## "1", "2", ... -> that level's ai_* settings for the computer
var errors: PackedStringArray = []
var placeholders: PackedStringArray = []  # "file:row:column" of every working value
var fingerprint := ""


static func load_dir(dir: String) -> Balance:
	var texts := {}
	for f in FILES:
		texts[f] = FileAccess.get_file_as_string("%s/%s.csv" % [dir, f])
		if texts[f] == "":
			var bal := Balance.new()
			bal.errors.append("%s.csv: file missing or empty (%s)" % [f, error_string(FileAccess.get_open_error())])
			return bal
	return parse(texts)


## texts: file name -> CSV text. Split out so tests can feed fixtures.
static func parse(texts: Dictionary) -> Balance:
	var bal := Balance.new()
	bal.fingerprint = "".join(FILES.map(func(f): return texts.get(f, ""))).md5_text().substr(0, 8)
	for f in FILES:
		var rows := bal._rows(f, texts.get(f, ""))
		if f == "config":
			bal._read_config(rows)
		else:
			bal.set(f, bal._read_table(f, rows))
	if bal.errors.is_empty():
		bal._check_refs()
		bal._check_levels()
	return bal


func _rows(file: String, text: String) -> Array:
	var first_line := text.get_slice("\n", 0)
	if first_line.count(";") > first_line.count(","):
		errors.append("%s.csv: saved with semicolons. Save as \"CSV UTF-8 (comma delimited)\"." % file)
		return []
	var rows := []
	var f := FileAccess.create_temp(FileAccess.WRITE_READ, "csv")
	f.store_string(text)
	f.seek(0)
	while not f.eof_reached():
		var line := f.get_csv_line()
		if line.size() > 1 or (line.size() == 1 and line[0].strip_edges() != ""):
			rows.append(line)
	return rows


func _read_table(file: String, rows: Array) -> Dictionary:
	var out := {}
	if rows.is_empty():
		errors.append("%s.csv: no header row" % file)
		return out
	var schema: Dictionary = SCHEMA[file]
	var header: PackedStringArray = rows[0]
	for col in header:
		if not schema.has(col.strip_edges()):
			errors.append("%s.csv line 1: unknown column \"%s\" (misspelled?)" % [file, col])
	for col in schema:
		if not col in header:
			errors.append("%s.csv line 1: missing column \"%s\"" % [file, col])
	if not errors.is_empty():
		return out
	for i in range(1, rows.size()):
		var row := {}
		var cells: PackedStringArray = rows[i]
		if cells.size() != header.size():
			errors.append("%s.csv line %d: %d cells, header has %d" % [file, i + 1, cells.size(), header.size()])
			continue
		for c in header.size():
			row[header[c]] = _value(file, i + 1, header[c], cells[c].strip_edges(), schema[header[c]])
		if out.has(row.id):
			errors.append("%s.csv line %d: duplicate id \"%s\"" % [file, i + 1, row.id])
		out[row.id] = row
		for p in str(row.placeholders).split("|", false):
			if p != "-":
				placeholders.append("%s:%s:%s" % [file, row.id, p])
	return out


func _read_config(rows: Array) -> void:
	if rows.is_empty() or Array(rows[0]) != ["key", "value", "placeholder", "note"]:
		errors.append("config.csv line 1: header must be key,value,placeholder,note")
		return
	for i in range(1, rows.size()):
		var cells: PackedStringArray = rows[i]
		var key := cells[0].strip_edges()
		if not CONFIG.has(key):
			errors.append("config.csv line %d: unknown key \"%s\"" % [i + 1, key])
			continue
		cfg[key] = _value("config", i + 1, key, cells[1].strip_edges() if cells.size() > 1 else "", CONFIG[key])
		if cells.size() > 2 and cells[2].strip_edges() == "1":
			placeholders.append("config:%s" % key)
	for key in CONFIG:
		if not cfg.has(key):
			errors.append("config.csv: missing key \"%s\"" % key)


func _value(file: String, line: int, col: String, s: String, rule: Array) -> Variant:
	var where := "%s.csv line %d, column %s" % [file, line, col]
	if s == "":
		errors.append("%s: empty cell. Use - for none" % where)
		return null
	if s.to_upper() == "#N/A":
		errors.append("%s: Excel #N/A. Use a lowercase n/a or - instead" % where)
		return null
	match rule[0]:
		"id", "str":
			return s
		"hex":
			if s.length() != 6 or not s.is_valid_hex_number():
				errors.append("%s: \"%s\" must be a hex colour like 40D9D9 (6 digits, no #)" % [where, s])
				return "FFFFFF"
			return s
		"refs":
			return Array(s.split("|", false)).filter(func(x): return x != "-")
		"fracs":
			var out := []
			for part in s.split("|", false):
				if not part.is_valid_float() or part.to_float() < 0.0 or part.to_float() > 1.0 or (out and part.to_float() < out[-1]):
					errors.append("%s: \"%s\" must be fractions from 0 to 1 in order, like 0.32|0.68" % [where, s])
					return [0.0]
				out.append(part.to_float())
			return out
		"enum":
			if not s in rule[1]:
				errors.append("%s: \"%s\" is not one of %s" % [where, s, ", ".join(rule[1])])
			return s
		"int", "float":
			var ok := s.is_valid_int() if rule[0] == "int" else s.is_valid_float()
			if not ok:
				errors.append("%s: \"%s\" is not a%s number" % [where, s, " whole" if rule[0] == "int" else ""])
				return null
			var v: float = s.to_float()
			if v < rule[1] or v > rule[2]:
				errors.append("%s: %s is outside %s..%s" % [where, s, rule[1], rule[2]])
			return int(v) if rule[0] == "int" else v
	return s


func _check_refs() -> void:
	for id in units:
		for a in units[id].abilities:
			if not abilities.has(a):
				errors.append("units.csv, %s: ability \"%s\" does not exist in abilities.csv" % [id, a])
	for id in abilities:
		for s in abilities[id].structure:
			if not structures.has(s):
				errors.append("abilities.csv, %s: structure \"%s\" does not exist in structures.csv" % [id, s])


func _check_levels() -> void:
	var ids := levels.keys()
	if ids.is_empty() or ids != range(1, ids.size() + 1).map(func(i): return str(i)):
		errors.append("levels.csv: ids must be 1, 2, 3 ... in order, got \"%s\"" % ", ".join(ids))
