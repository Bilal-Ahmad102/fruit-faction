class_name Profile
extends RefCounted
## The player's name, avatar, match stats and local leaderboard, kept in one JSON file.
## A missing or damaged file gives an empty profile; every value read from disk is checked.

const NAME_MAX := 16        ## characters; the name box has the same limit
const BOARD_SIZE := 10      ## fastest wins kept
const AVATARS: Array[String] = ["worker", "archer", "twin_blader", "healer", "bomber", "cloner", "spell_caster"]  ## units.csv ids
const DEFAULT_PATH := "user://profile.json"

var path: String
var player_name := ""
var avatar := AVATARS[0]
var won := 0
var lost := 0
var fastest_win := 0.0      ## seconds; 0 = no win yet
var highest_level := 0      ## 0 = none beaten
var trained := 0
var defeated := 0
var wins: Array[Dictionary] = []  ## {name, level, time, date}, fastest first


## Reads the profile at `from`. An unreadable file is moved aside (.bad) so the next save can't destroy it.
static func load_file(from := DEFAULT_PATH) -> Profile:
	var p := Profile.new()
	p.path = from
	if not FileAccess.file_exists(from):
		return p
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(from)) != OK or not json.data is Dictionary:
		push_warning("Profile file is damaged; starting with empty stats: " + from)
		DirAccess.rename_absolute(from, from + ".bad")
		return p
	var d: Dictionary = json.data
	p.player_name = _text(d.get("name"), NAME_MAX)
	if d.get("avatar") is String and d.avatar in AVATARS:
		p.avatar = d.avatar
	p.won = int(_number(d.get("won")))
	p.lost = int(_number(d.get("lost")))
	p.fastest_win = _number(d.get("fastest_win"))
	p.highest_level = int(_number(d.get("highest_level")))
	p.trained = int(_number(d.get("trained")))
	p.defeated = int(_number(d.get("defeated")))
	var list: Variant = d.get("wins")
	if list is Array:
		for e in list:
			if e is Dictionary and _number(e.get("time")) > 0.0:
				p.wins.append({name = _text(e.get("name"), NAME_MAX), level = int(_number(e.get("level"))),
					time = _number(e.get("time")), date = _text(e.get("date"), 10)})
	p._sort_wins()
	return p


static func _number(v: Variant) -> float:
	return clampf(v, 0.0, 1e9) if v is float or v is int else 0.0


static func _text(v: Variant, limit: int) -> String:
	return v.left(limit) if v is String else ""


## Writes the file. Goes through a temporary file so a crash mid-write keeps the old one.
func save() -> void:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		push_warning("Could not save the profile: %s" % error_string(FileAccess.get_open_error()))
		return
	var stored := f.store_string(JSON.stringify({name = player_name, avatar = avatar, won = won, lost = lost,
		fastest_win = fastest_win, highest_level = highest_level, trained = trained, defeated = defeated, wins = wins}))
	f.close()
	if not stored or DirAccess.rename_absolute(path + ".tmp", path) != OK:
		push_warning("Could not save the profile to " + path)


## Adds one finished match to the stats (and the leaderboard if won). Does not save.
func record_match(is_win: bool, level: int, seconds: float, units_trained: int, enemies_defeated: int, date: String) -> void:
	trained += units_trained
	defeated += enemies_defeated
	if not is_win:
		lost += 1
		return
	won += 1
	highest_level = maxi(highest_level, level)
	if fastest_win <= 0.0 or seconds < fastest_win:
		fastest_win = seconds
	wins.append({name = player_name, level = level, time = seconds, date = date})
	_sort_wins()


func _sort_wins() -> void:
	wins.sort_custom(func(a: Dictionary, b: Dictionary): return a.time < b.time)
	if wins.size() > BOARD_SIZE:
		wins.resize(BOARD_SIZE)


## Seconds as m:ss.t for the profile and leaderboard.
static func time_text(seconds: float) -> String:
	var tenths := roundi(seconds * 10.0)
	return "%d:%02d.%d" % [tenths / 600, tenths / 10 % 60, tenths % 10]
