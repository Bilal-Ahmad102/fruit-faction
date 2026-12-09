class_name AudioManager
extends Node
## Plays the game's sounds and music from Battle's signals (story 014, brief feature 23, plan design/polish/02-sound.md).
## Sound files are res://Assets/audio/<name>.wav, made by tools/make_sounds.py. No sound code lives in the battle rules.

@export var max_copies := 3            ## the same sound can play at most this many times at once
@export var min_gap := 0.05            ## seconds between two starts of the same sound
@export var heal_gap := 1.0            ## the heal chime is rare: one per this many seconds, one copy
@export var pitch_range := 0.1         ## each play is pitched within 1 +- this
@export var default_master := 0.8      ## starting volumes (0-1), used only when the bus is first created
@export var default_music := 0.5
@export var default_sfx := 0.9
@export var jingle_delay := 0.9        ## the win / lose jingle comes after the castle crumbles (seconds)

static var _unlocked := false  ## true after the first click or tap; static so a scene reload keeps it

var _cache := {}       ## name -> AudioStream
var _active := {}      ## name -> copies playing now
var _last := {}        ## name -> time (ms) of its last start
var _music := AudioStreamPlayer.new()
var _wanted_music := ""  ## the loop that should play, "" for none


func _ready() -> void:
	for pair in [[&"Music", default_music], [&"SFX", default_sfx]]:
		if AudioServer.get_bus_index(pair[0]) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, pair[0])
			AudioServer.set_bus_send(i, &"Master")
			AudioServer.set_bus_volume_db(i, linear_to_db(pair[1]))
	if not _unlocked:  # first run only: later scene reloads keep the owner's slider settings
		AudioServer.set_bus_volume_db(0, linear_to_db(default_master))
	_music.bus = &"Music"
	add_child(_music)


## The first click, tap or key unlocks sound (browsers allow audio only after one) and starts the wanted music.
func _input(event: InputEvent) -> void:
	if not _unlocked and (event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey) and event.is_pressed():
		_unlocked = true
		set_music(_wanted_music)


## Connects every Battle signal to its sound.
func connect_battle(b: Battle) -> void:
	b.unit_added.connect(func(u: Unit): if u.type != "castle" and not u.is_structure: play("train"))
	b.unit_removed.connect(func(u: Unit): if not u.is_structure and u.hp <= 0.0 and u.type != "bomber": play("splat"))
	b.attacked.connect(func(u: Unit):
		if u.type == "bomber":
			play("fuse")
		elif not u.is_structure and u.type not in ["archer", "spell_caster"]:  # ranged fruits are heard through projectile_added and ability_used
			play("hit"))
	b.projectile_added.connect(func(p: Dictionary): if p.kind != "banana": play("arrow"))
	b.ability_used.connect(func(_u: Unit, id: String): play("ab_" + id))  # passive abilities never emit this
	b.effect.connect(func(kind: String, _pos: float, _radius: float): if kind == "explode": play("boom"))
	b.damaged.connect(func(u: Unit, _amount: float): if u.type == "castle": play("castle_hit"))
	b.healed.connect(func(_h: Unit, _t: Unit, _a: float): play("heal"))
	b.gold_delivered.connect(func(u: Unit, _amount: int): if u.side == 0: play("coin"))  # only your own workers: enemy clinks are noise
	b.side_lost.connect(func(side: int):
		play("castle_fall")
		get_tree().create_timer(jingle_delay, true, false, true).timeout.connect(func(): play("win" if side == 1 else "lose")))


## Plays Assets/audio/<name>.wav once, unless it is throttled (too many copies, or too soon after the last) or sound is still locked.
func play(sound: String) -> void:
	if not _unlocked:
		return
	var now := Time.get_ticks_msec()
	var gap := heal_gap if sound == "heal" else min_gap
	if now - _last.get(sound, -100000) < gap * 1000.0 or _active.get(sound, 0) >= (1 if sound == "heal" else max_copies):
		return
	if not _cache.has(sound):
		_cache[sound] = load("res://Assets/audio/%s.wav" % sound)
	if _cache[sound] == null:
		return
	_last[sound] = now
	_active[sound] = _active.get(sound, 0) + 1
	var p := AudioStreamPlayer.new()
	p.stream = _cache[sound]
	p.bus = &"SFX"
	p.pitch_scale = randf_range(1.0 - pitch_range, 1.0 + pitch_range)
	p.finished.connect(func():
		_active[sound] -= 1
		p.queue_free())
	add_child(p)
	p.play()


## Switches the music loop: "menu", "battle" or "" for silence. Remembered until sound unlocks.
func set_music(loop: String) -> void:
	_wanted_music = loop
	_music.stop()
	if loop == "" or not _unlocked:
		return
	var s: AudioStreamWAV = load("res://Assets/audio/music_%s.wav" % loop)  # loops: set in its .import (PCM, forward)
	_music.stream = s
	_music.play()


## Sets a bus ("Master", "Music" or "SFX") to a 0-1 volume.
func set_volume(bus: StringName, linear: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(linear))


## Mutes or unmutes everything.
func set_muted(on: bool) -> void:
	AudioServer.set_bus_mute(0, on)
